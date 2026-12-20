import { spawn } from 'node:child_process';
import {
  mkdir,
  mkdtemp,
  readFile,
  rename,
  rm,
  stat,
  writeFile,
} from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { linkDispatcher, resolveIfPublic } from '../links/link-safety';

export interface CommonsTrack {
  id: number;
  title: string;
  artist: string;
  credit: string;
  waveform: string;
  lrc: string;
  limit: number;
  commons?: boolean;
}

interface CommonsSource {
  id: number;
  title: string;
  artist: string;
  credit: string;
  limit: number;
  url: string;
}

interface CommonsPage {
  pageid?: number;
  title?: string;
  imageinfo?: {
    url?: string;
    duration?: number;
    extmetadata?: Record<string, { value?: unknown }>;
  }[];
}

interface CommonsResponse {
  query?: { pages?: Record<string, CommonsPage> };
}

export interface FfmpegResult {
  code: number;
  stderr: string;
}

export type FfmpegRunner = (args: string[]) => Promise<FfmpegResult>;

const API = 'https://commons.wikimedia.org/w/api.php';
const PCM_BYTES = 2_880_000;
const MAX_SOURCE_BYTES = 32 * 1024 * 1024;
const SOURCE_TTL = 60_000;
const sources = new Map<number, { source: CommonsSource; expires: number }>();
const pendingPcm = new Map<number, Promise<string>>();

function codePoint(value: string, radix: number): string {
  const code = Number.parseInt(value, radix);
  return Number.isInteger(code) && code >= 0 && code <= 0x10ffff
    ? String.fromCodePoint(code)
    : '';
}

function plain(value: unknown): string {
  if (typeof value !== 'string') return '';
  const entities: Record<string, string> = {
    amp: '&',
    lt: '<',
    gt: '>',
    quot: '"',
    apos: "'",
    nbsp: ' ',
  };
  return value
    .replace(/<[^>]*>/g, ' ')
    .replace(
      /&(#x[0-9a-f]+|#\d+|amp|lt|gt|quot|apos|nbsp);/gi,
      (_match: string, entity: string) => {
        const key = entity.toLowerCase();
        if (key.startsWith('#x')) return codePoint(key.slice(2), 16);
        if (key.startsWith('#')) return codePoint(key.slice(1), 10);
        return entities[key] ?? '';
      },
    )
    .replace(/\s+/g, ' ')
    .trim();
}

function disabled(id: number): boolean {
  return (process.env.KYRON_DISABLED_TRACKS ?? '')
    .split(',')
    .includes(String(id));
}

function cacheDirectory(): string {
  return (
    process.env.KYRON_COMMONS_MUSIC_CACHE ??
    join(tmpdir(), 'kyron-commons-music')
  );
}

function metadata(page: CommonsPage, name: string): string {
  return plain(page.imageinfo?.[0]?.extmetadata?.[name]?.value);
}

function parsePage(page: CommonsPage): CommonsSource | null {
  const info = page.imageinfo?.[0];
  const id = page.pageid;
  if (
    !info?.url ||
    !Number.isSafeInteger(id) ||
    (id ?? 0) < 100 ||
    (id ?? 0) > 9_999_999_999 ||
    typeof info.duration !== 'number' ||
    !Number.isFinite(info.duration) ||
    info.duration < 30
  ) {
    return null;
  }

  let url: URL;
  try {
    url = new URL(info.url);
  } catch {
    return null;
  }
  if (
    url.protocol !== 'https:' ||
    url.hostname !== 'upload.wikimedia.org' ||
    !/\.(ogg|oga|mp3|wav|flac|opus|m4a|aac|wma)$/i.test(url.pathname)
  ) {
    return null;
  }
  url.search = '';
  url.hash = '';

  const license = metadata(page, 'LicenseShortName');
  const normalizedLicense = license.toLowerCase();
  const categories = metadata(page, 'Categories').toLowerCase();
  if (
    (normalizedLicense !== 'cc0' && normalizedLicense !== 'public domain') ||
    categories.includes('license review needed')
  ) {
    return null;
  }

  const title = plain(page.title)
    .replace(/^File:/i, '')
    .replace(/\.(ogg|oga|mp3|wav|flac|opus|m4a|aac|wma)$/i, '')
    .replace(/_/g, ' ');
  if (!title) return null;

  const artist =
    metadata(page, 'Artist') ||
    metadata(page, 'Credit') ||
    'Wikimedia Commons contributor';
  const description = `https://commons.wikimedia.org/?curid=${id}`;
  const licenseUrl =
    normalizedLicense === 'cc0'
      ? 'https://creativecommons.org/publicdomain/zero/1.0/'
      : 'https://creativecommons.org/publicdomain/mark/1.0/';

  return {
    id: id as number,
    title,
    artist,
    credit: `${artist} · ${description}\n${license} · ${licenseUrl}\n30-second excerpt · interactive scratching`,
    limit: Math.max(0, Math.min(30, Math.floor(info.duration) - 30)),
    url: url.toString(),
  };
}

async function readCapped(response: Response, limit: number): Promise<string> {
  const reader = response.body?.getReader() as
    | ReadableStreamDefaultReader<Uint8Array>
    | undefined;
  if (!reader) throw new Error('Empty response.');
  const decoder = new TextDecoder();
  let text = '';
  let size = 0;
  try {
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      if (!value) continue;
      size += value.byteLength;
      if (size > limit) throw new Error('Response is too large.');
      text += decoder.decode(value, { stream: true });
    }
  } finally {
    await reader.cancel().catch(() => undefined);
  }
  return text;
}

async function fetchJson(
  url: URL,
  fetcher: typeof fetch,
): Promise<CommonsResponse> {
  await resolveIfPublic(url.hostname);
  const response = await fetcher(url, {
    headers: {
      accept: 'application/json',
      'user-agent': 'KyronMusic/1.0 (https://github.com/KyronLabs)',
    },
    signal: AbortSignal.timeout(8000),
    dispatcher: linkDispatcher,
  } as RequestInit & { dispatcher: unknown });
  if (!response.ok) {
    response.body?.cancel().catch(() => undefined);
    throw new Error(`Commons answered ${response.status}.`);
  }
  return JSON.parse(await readCapped(response, 2_000_000)) as CommonsResponse;
}

async function present(source: CommonsSource): Promise<CommonsTrack> {
  let waveform = '';
  try {
    waveform = await readFile(
      join(cacheDirectory(), `${source.id}.waveform`),
      'utf8',
    );
  } catch {
    waveform = '';
  }
  if (!/^[0-9a-f]{100}$/.test(waveform)) waveform = '';
  return {
    id: source.id,
    title: source.title,
    artist: source.artist,
    credit: source.credit,
    waveform,
    lrc: '',
    limit: source.limit,
    commons: true,
  };
}

function cache(source: CommonsSource): void {
  sources.set(source.id, {
    source,
    expires: Date.now() + SOURCE_TTL,
  });
}

async function sourceById(
  id: string,
  fetcher: typeof fetch,
): Promise<CommonsSource | null> {
  if (!/^[1-9][0-9]{2,9}$/.test(id) || disabled(Number(id))) return null;
  const numericId = Number(id);
  const cached = sources.get(numericId);
  if (cached && cached.expires > Date.now()) return cached.source;

  const url = new URL(API);
  url.searchParams.set('action', 'query');
  url.searchParams.set('format', 'json');
  url.searchParams.set('pageids', id);
  url.searchParams.set('prop', 'imageinfo');
  url.searchParams.set('iiprop', 'url|size|extmetadata');
  const data = await fetchJson(url, fetcher);
  const page = Object.values(data.query?.pages ?? {}).find(
    (item) => item.pageid === numericId,
  );
  const source = page ? parsePage(page) : null;
  if (!source || source.id !== numericId) return null;
  cache(source);
  return source;
}

export async function searchCommonsMusic(
  query: string,
  fetcher: typeof fetch = fetch,
): Promise<CommonsTrack[]> {
  const term = query.trim().replace(/\s+/g, ' ').slice(0, 80) || 'music';
  const url = new URL(API);
  url.searchParams.set('action', 'query');
  url.searchParams.set('format', 'json');
  url.searchParams.set('generator', 'search');
  url.searchParams.set(
    'gsrsearch',
    `filetype:audio music${term === 'music' ? '' : ` ${term}`}`,
  );
  url.searchParams.set('gsrnamespace', '6');
  url.searchParams.set('gsrlimit', '20');
  url.searchParams.set('prop', 'imageinfo');
  url.searchParams.set('iiprop', 'url|size|extmetadata');
  const data = await fetchJson(url, fetcher);
  const tracks: CommonsTrack[] = [];
  for (const page of Object.values(data.query?.pages ?? {})) {
    const source = parsePage(page);
    if (!source || disabled(source.id)) continue;
    cache(source);
    tracks.push(await present(source));
  }
  return tracks.slice(0, 12);
}

export async function commonsMusic(
  id: string,
  fetcher: typeof fetch = fetch,
): Promise<CommonsTrack | null> {
  try {
    const source = await sourceById(id, fetcher);
    return source ? await present(source) : null;
  } catch {
    return null;
  }
}

async function download(
  source: string,
  path: string,
  fetcher: typeof fetch,
): Promise<void> {
  let url = new URL(source);
  for (let hop = 0; hop < 4; hop++) {
    if (url.protocol !== 'https:' || url.hostname !== 'upload.wikimedia.org') {
      throw new Error('Unexpected audio host.');
    }
    await resolveIfPublic(url.hostname);
    const response = await fetcher(url, {
      redirect: 'manual',
      headers: {
        'user-agent': 'KyronMusic/1.0 (https://github.com/KyronLabs)',
      },
      signal: AbortSignal.timeout(20000),
      dispatcher: linkDispatcher,
    } as RequestInit & { dispatcher: unknown });
    const location = response.headers.get('location');
    if ([301, 302, 303, 307, 308].includes(response.status) && location) {
      response.body?.cancel().catch(() => undefined);
      url = new URL(location, url);
      continue;
    }
    if (!response.ok) {
      response.body?.cancel().catch(() => undefined);
      throw new Error(`Audio answered ${response.status}.`);
    }
    const length = Number(response.headers.get('content-length'));
    if (length > MAX_SOURCE_BYTES) {
      response.body?.cancel().catch(() => undefined);
      throw new Error('Audio is too large.');
    }
    const reader = response.body?.getReader() as
      | ReadableStreamDefaultReader<Uint8Array>
      | undefined;
    if (!reader) throw new Error('Empty audio response.');
    const chunks: Buffer[] = [];
    let size = 0;
    try {
      for (;;) {
        const { done, value } = await reader.read();
        if (done) break;
        if (!value) continue;
        size += value.byteLength;
        if (size > MAX_SOURCE_BYTES) throw new Error('Audio is too large.');
        chunks.push(Buffer.from(value));
      }
    } finally {
      await reader.cancel().catch(() => undefined);
    }
    await writeFile(path, Buffer.concat(chunks, size));
    return;
  }
  throw new Error('Too many audio redirects.');
}

async function runFfmpeg(args: string[]): Promise<FfmpegResult> {
  return new Promise((resolve) => {
    const child = spawn('ffmpeg', args, {
      stdio: ['ignore', 'ignore', 'pipe'],
      env: { PATH: process.env.PATH ?? '/usr/local/bin:/usr/bin:/bin' },
    });
    let stderr = '';
    child.stderr.on('data', (chunk: Buffer) => {
      if (stderr.length < 4000) stderr += chunk.toString();
    });
    child.on('error', () => resolve({ code: -1, stderr }));
    child.on('close', (code) => resolve({ code: code ?? -1, stderr }));
  });
}

function waveform(pcm: Buffer): string {
  const samples = pcm.length / 2;
  const bars: string[] = [];
  for (let bar = 0; bar < 100; bar++) {
    const start = Math.floor((bar * samples) / 100);
    const end = Math.max(start + 1, Math.floor(((bar + 1) * samples) / 100));
    let peak = 0;
    for (let sample = start; sample < end; sample += 16) {
      peak = Math.max(peak, Math.abs(pcm.readInt16LE(sample * 2)));
    }
    bars.push(Math.min(15, Math.round((peak / 32768) * 15)).toString(16));
  }
  return bars.join('');
}

async function cachedPcm(id: number): Promise<string | null> {
  const path = join(cacheDirectory(), `${id}.pcm`);
  try {
    return (await stat(path)).size === PCM_BYTES ? path : null;
  } catch {
    return null;
  }
}

async function createPcm(
  source: CommonsSource,
  fetcher: typeof fetch,
  runner: FfmpegRunner,
): Promise<string> {
  const directory = await mkdtemp(join(tmpdir(), 'kyron-commons-'));
  try {
    const input = join(directory, 'source');
    const output = join(directory, 'out.pcm');
    await download(source.url, input, fetcher);
    const result = await runner([
      '-nostdin',
      '-v',
      'error',
      '-i',
      input,
      '-af',
      'apad',
      '-t',
      '60',
      '-ar',
      '24000',
      '-ac',
      '1',
      '-f',
      's16le',
      output,
    ]);
    if (result.code !== 0) throw new Error(result.stderr || 'ffmpeg failed.');
    const pcm = await readFile(output);
    if (pcm.length !== PCM_BYTES) throw new Error('Invalid PCM length.');

    const cacheDir = cacheDirectory();
    await mkdir(cacheDir, { recursive: true });
    const path = join(cacheDir, `${source.id}.pcm`);
    const temporary = join(
      cacheDir,
      `.${source.id}.${process.pid}.${Date.now()}.tmp`,
    );
    try {
      await writeFile(temporary, pcm);
      await rename(temporary, path);
    } finally {
      await rm(temporary, { force: true });
    }
    await writeFile(`${path}.waveform`, waveform(pcm), 'utf8');
    return path;
  } finally {
    await rm(directory, { recursive: true, force: true });
  }
}

async function pcmFor(
  source: CommonsSource,
  fetcher: typeof fetch,
  runner: FfmpegRunner,
): Promise<string> {
  const cached = await cachedPcm(source.id);
  if (cached) return cached;
  const pending = pendingPcm.get(source.id);
  if (pending) return pending;
  const task = createPcm(source, fetcher, runner).finally(() => {
    pendingPcm.delete(source.id);
  });
  pendingPcm.set(source.id, task);
  return task;
}

export async function commonsPcm(
  id: string,
  fetcher: typeof fetch = fetch,
  runner: FfmpegRunner = runFfmpeg,
): Promise<string | null> {
  const source = await sourceById(id, fetcher);
  return source ? pcmFor(source, fetcher, runner) : null;
}
