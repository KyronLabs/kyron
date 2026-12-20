import type { HostedTrack, MusicProvider } from './music-provider';
import { linkDispatcher, resolveIfPublic } from '../links/link-safety';

interface CommonsPage {
  pageid?: number;
  title?: string;
  imageinfo?: {
    url?: string;
    duration?: number;
    size?: number;
    mime?: string;
    sha1?: string;
    extmetadata?: Record<string, { value?: unknown }>;
  }[];
}

interface CommonsResponse {
  error?: unknown;
  query?: { pages?: Record<string, CommonsPage> };
}

const API = 'https://commons.wikimedia.org/w/api.php';
// Review both the recording and the work. Never silently switch versions.
const approved = new Map<number, string>([
  [175246889, '4e5c9d19d3059c0bf5056ba7aec57ee7a23f1454'],
]);
function allowed(id: number, sha1: string) {
  const pin = approved.get(id);
  if (pin) return pin === sha1;
  return (
    process.env.KYRON_MUSIC_PREVIEW === 'true' &&
    process.env.KYRON_MUSIC_CATALOGUE !== 'true'
  );
}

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

function metadata(page: CommonsPage, name: string): string {
  return plain(page.imageinfo?.[0]?.extmetadata?.[name]?.value);
}

function parsePage(page: CommonsPage): HostedTrack | null {
  const info = page.imageinfo?.[0];
  const id = page.pageid;
  if (
    !info?.url ||
    typeof info.sha1 !== 'string' ||
    !/^[0-9a-f]{40}$/.test(info.sha1) ||
    typeof info.size !== 'number' ||
    !Number.isSafeInteger(info.size) ||
    info.size < 1 ||
    info.size > 8 * 1024 * 1024 ||
    ![
      'application/ogg',
      'audio/ogg',
      'audio/mpeg',
      'audio/mp3',
      'audio/flac',
      'audio/x-flac',
    ].includes(info.mime ?? '') ||
    !allowed(id ?? 0, info.sha1) ||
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
    url.host !== 'upload.wikimedia.org' ||
    url.username ||
    url.password ||
    !url.pathname.startsWith('/wikipedia/commons/') ||
    !/\.(ogg|oga|mp3|flac)$/i.test(url.pathname)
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
    /licen[cs]e review needed|copyright violations|deletion requests|no permission|disputed/.test(
      categories,
    ) ||
    (normalizedLicense === 'public domain' && !approved.has(id ?? 0))
  ) {
    return null;
  }

  const title = plain(page.title)
    .replace(/^File:/i, '')
    .replace(/\.(ogg|oga|mp3|flac)$/i, '')
    .replace(/_/g, ' ');
  if (!title || /^stem \d+ from /i.test(title)) return null;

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
    provider: 'commons',
    sha1: info.sha1,
    bytes: info.size,
    waveform: '',
    lrc: '',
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
  return text + decoder.decode();
}

async function fetchJson(
  url: URL,
  fetcher: typeof fetch,
): Promise<CommonsResponse> {
  await resolveIfPublic(url.hostname);
  const response = await fetcher(url, {
    redirect: 'error',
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
  const data = JSON.parse(
    await readCapped(response, 2_000_000),
  ) as CommonsResponse;
  if (data.error) throw new Error('Commons API unavailable.');
  return data;
}

async function sourceById(
  id: string,
  fetcher: typeof fetch,
): Promise<HostedTrack | null> {
  if (!/^[1-9][0-9]{2,9}$/.test(id) || disabled(Number(id))) return null;
  const numericId = Number(id);
  const url = new URL(API);
  url.searchParams.set('action', 'query');
  url.searchParams.set('format', 'json');
  url.searchParams.set('pageids', id);
  url.searchParams.set('prop', 'imageinfo');
  url.searchParams.set('iiprop', 'url|size|sha1|mime|extmetadata');
  const data = await fetchJson(url, fetcher);
  const page = Object.values(data.query?.pages ?? {}).find(
    (item) => item.pageid === numericId,
  );
  const source = page ? parsePage(page) : null;
  if (!source || source.id !== numericId) return null;

  return source;
}

// Coalesce identical searches. Only metadata is retained. Never cache playback
// or publication checks, and apply the removal list after every cache hit.
const searches = new Map<
  string,
  { until: number; job: Promise<CommonsResponse> }
>();
function discoverPages(url: URL, fetcher: typeof fetch) {
  if (fetcher !== fetch) return fetchJson(url, fetcher);
  const key = url.href;
  const hit = searches.get(key);
  if (hit && hit.until > Date.now()) return hit.job;
  if (searches.size >= 12)
    searches.delete(searches.keys().next().value as string);
  const job = fetchJson(url, fetcher).catch((error: unknown) => {
    if (searches.get(key)?.job === job) searches.delete(key);
    throw error;
  });
  searches.set(key, { until: Date.now() + 900000, job });
  return job;
}

export async function searchCommonsMusic(
  query: string,
  fetcher: typeof fetch = fetch,
): Promise<HostedTrack[]> {
  const term = query.trim().replace(/\s+/g, ' ').slice(0, 80) || 'music';
  const url = new URL(API);
  url.searchParams.set('action', 'query');
  url.searchParams.set('format', 'json');
  url.searchParams.set('prop', 'imageinfo');
  url.searchParams.set('iiprop', 'url|size|sha1|mime|extmetadata');
  const requests: Promise<CommonsResponse>[] = [];
  if (
    process.env.KYRON_MUSIC_PREVIEW === 'true' &&
    process.env.KYRON_MUSIC_CATALOGUE !== 'true'
  ) {
    const sample = new URL(url);
    sample.searchParams.set('generator', 'search');
    sample.searchParams.set(
      'gsrsearch',
      'filetype:audio music incategory:CC-Zero',
    );
    sample.searchParams.set('gsrnamespace', '6');
    sample.searchParams.set('gsrlimit', '40');
    requests.push(discoverPages(sample, fetcher));
  }
  url.searchParams.set('pageids', [...approved.keys()].join('|'));
  requests.unshift(discoverPages(url, fetcher));
  const results = await Promise.allSettled(requests);
  const pages = new Map<number, CommonsPage>();
  for (const result of results) {
    if (result.status === 'rejected') continue;
    for (const page of Object.values(result.value.query?.pages ?? {})) {
      if (page.pageid && !pages.has(page.pageid)) pages.set(page.pageid, page);
    }
  }
  const tracks: HostedTrack[] = [];
  for (const page of pages.values()) {
    const source = parsePage(page);
    if (!source || disabled(source.id)) continue;

    tracks.push(source);
  }
  const matches = tracks
    .filter(
      (t) =>
        term === 'music' ||
        (t.title + ' ' + t.artist).toLowerCase().includes(term.toLowerCase()),
    )
    .slice(0, 12);
  if (!matches.length && results.some((r) => r.status === 'rejected'))
    throw new Error('Commons API unavailable.');
  return matches;
}

export async function commonsMusic(
  id: string,
  fetcher: typeof fetch = fetch,
): Promise<HostedTrack | null> {
  try {
    const source = await sourceById(id, fetcher);
    return source;
  } catch {
    return null;
  }
}

export const commonsProvider: MusicProvider = {
  search: searchCommonsMusic,
  resolve: commonsMusic,
};
