import { previewId, previewTrack } from './vk-preview';
import { createClient } from '@supabase/supabase-js';
import { previewKey } from './vk-storage';
import { licensedLyrics } from './lyrics-provider';
import type { HostedTrack, MusicProvider } from './music-provider';
import {
  dynamicVkJob,
  dynamicVkPending,
  dynamicVkTrack,
  dynamicVkTracks,
  markDynamicVkReady,
  dynamicVkPrepareState,
} from './vk-on-demand';

function config() {
  const host = process.env.KYRON_VK_HOST;
  const key = process.env.KYRON_VK_STORAGE_KEY || previewKey();
  if (
    process.env.KYRON_VK_MUSIC !== 'true' ||
    !host ||
    !/^[a-z0-9]{20}\.supabase\.co$/.test(host) ||
    !key
  )
    return null;
  return { host, key };
}

type Job = {
  id: number;
  title: string;
  artist: string;
  credit: string;
  documentId: string;
  licenseId: string;
  expiresAtMs: number;
  worldwideInteractive: true;
};
const ready = new Map<
  number,
  { documentId: string; sha256: string; bytes: number }
>();
const retry = new Map<number, number>();
let priority: number | undefined;

export function vkTracks(
  pending?: Job[],
  allowed?: Map<string, number>,
): HostedTrack[] {
  if (!config()) return [];
  const disabled = (process.env.KYRON_DISABLED_TRACKS ?? '')
    .split(',')
    .map((x) => x.trim());
  try {
    const rows: unknown = JSON.parse(
      process.env.KYRON_VK_CATALOGUE?.trim() || '[]',
    );
    if (!Array.isArray(rows) || rows.length > 250) return [];
    const tracks: HostedTrack[] = [];
    const seen = new Set<number>();
    const sample = previewTrack();
    if (sample) tracks.push(sample);
    for (const item of rows as unknown[]) {
      if (!item || typeof item !== 'object') continue;
      let { sha256, bytes } = item as Record<string, unknown>;
      const {
        id,
        title,
        artist,
        credit,
        expiresAtMs,
        licenseId,
        worldwideInteractive,
        documentId,
      } = item as Record<string, unknown>;
      if (
        typeof id !== 'number' ||
        !Number.isInteger(id) ||
        id < 1000 ||
        id === previewId ||
        id > 99999999 ||
        typeof documentId !== 'string' ||
        !/^\d{1,20}$/.test(documentId) ||
        typeof licenseId !== 'string' ||
        !licenseId.trim() ||
        worldwideInteractive !== true ||
        typeof expiresAtMs !== 'number' ||
        !Number.isSafeInteger(expiresAtMs) ||
        expiresAtMs <= Date.now() + 120000 ||
        (sha256 !== undefined &&
          (typeof sha256 !== 'string' ||
            !/^[a-f0-9]{64}$/.test(sha256) ||
            typeof bytes !== 'number' ||
            !Number.isInteger(bytes) ||
            bytes < 1 ||
            bytes > 8388608)) ||
        typeof title !== 'string' ||
        !title.trim() ||
        title.length > 150 ||
        typeof artist !== 'string' ||
        !artist.trim() ||
        artist.length > 150 ||
        typeof credit !== 'string' ||
        !credit.trim() ||
        credit.length > 500
      )
        continue;
      if (seen.has(id)) {
        if (pending) pending.length = 0;
        return [];
      }
      seen.add(id);
      if (disabled.includes(String(id)) || disabled.includes('vk:' + id))
        continue;
      if (sha256 === undefined) {
        const cached = ready.get(id);
        if (!cached || cached.documentId !== documentId) {
          pending?.push({
            id,
            title,
            artist,
            credit,
            documentId,
            licenseId,
            expiresAtMs,
            worldwideInteractive: true,
          });
          continue;
        }
        sha256 = cached.sha256;
        bytes = cached.bytes;
      }
      if (typeof bytes !== 'number' || typeof sha256 !== 'string') continue;
      allowed?.set(documentId, id);
      tracks.push({
        sha256,
        bytes,
        id,
        title,
        artist,
        credit,
        limit: 30,
        provider: 'vk',
        url: '',
        waveform: '',
        lrc: licensedLyrics.resolve('v6:' + id),
      });
    }
    for (const item of dynamicVkTracks()) {
      if (
        disabled.includes(String(item.id)) ||
        disabled.includes('vk:' + item.id)
      )
        continue;
      allowed?.set(item.documentId, item.id);
      tracks.push({
        sha256: item.sha256,
        bytes: item.bytes,
        id: item.id,
        title: item.title,
        artist: item.artist,
        credit: item.credit,
        limit: 30,
        provider: 'vk',
        url: '',
        waveform: '',
        lrc: licensedLyrics.resolve('v6:' + item.id),
      });
    }
    for (const item of dynamicVkPending()) {
      if (
        !disabled.includes(String(item.id)) &&
        !disabled.includes('vk:' + item.id)
      )
        pending?.push(item);
    }
    return tracks;
  } catch {
    return [];
  }
}

// One single-process API and one worker. The worker replays persistent receipts after restart.
export function pollVk(report: unknown, dispatch = true) {
  const pending: Job[] = [];
  vkTracks(pending);
  if (report && typeof report === 'object') {
    const r = report as Record<string, unknown>;
    const dynamicJob =
      typeof r.id === 'number' && typeof r.documentId === 'string'
        ? dynamicVkJob(r.id, r.documentId)
        : undefined;
    const index = pending.findIndex(
      (j) => j.id === r.id && j.documentId === r.documentId,
    );
    if (
      !dynamicJob &&
      index >= 0 &&
      typeof r.sha256 === 'string' &&
      /^[a-f0-9]{64}$/.test(r.sha256) &&
      typeof r.bytes === 'number' &&
      Number.isInteger(r.bytes) &&
      r.bytes > 0 &&
      r.bytes <= 8388608
    ) {
      const [j] = pending.splice(index, 1);
      ready.set(j.id, {
        documentId: j.documentId,
        sha256: r.sha256,
        bytes: r.bytes,
      });
      retry.delete(j.id);
    } else if (
      typeof r.id === 'number' &&
      typeof r.documentId === 'string' &&
      typeof r.sha256 === 'string' &&
      /^[a-f0-9]{64}$/.test(r.sha256) &&
      typeof r.bytes === 'number' &&
      Number.isInteger(r.bytes) &&
      r.bytes > 0 &&
      r.bytes <= 8388608 &&
      markDynamicVkReady(r.id, r.documentId, {
        sha256: r.sha256,
        bytes: r.bytes,
      })
    ) {
      retry.delete(r.id);
    }
  }
  if (!dispatch) return { job: null };
  const due = pending.filter((j) => (retry.get(j.id) ?? 0) <= Date.now());
  const job = due.find((j) => j.id === priority) ?? due[0];
  if (job) {
    retry.set(job.id, Date.now() + 300000);
    if (priority === job.id) priority = undefined;
  }
  return { job: job ?? null };
}

export const vkProvider: MusicProvider = {
  search(term) {
    const q = term.trim().toLowerCase();
    const pending: Job[] = [];
    const tracks = vkTracks(pending);
    if (q.length >= 2) {
      const match = pending.find((t) =>
        (t.title + ' ' + t.artist).toLowerCase().includes(q),
      );
      if (match) priority = match.id;
    }
    return Promise.resolve(
      tracks
        .filter((t) => (t.title + ' ' + t.artist).toLowerCase().includes(q))
        .slice(0, 25),
    );
  },
  async resolve(id) {
    const settings = config();
    const t =
      vkTracks().find((x) => String(x.id) === id) ??
      (() => {
        const item = dynamicVkTrack(id);
        if (!item?.ready) return undefined;
        return {
          sha256: item.ready.sha256,
          bytes: item.ready.bytes,
          id: item.hit.id,
          title: item.hit.title,
          artist: item.hit.artist,
          credit: item.hit.credit,
          limit: 30,
          provider: 'vk',
          url: '',
          waveform: '',
          lrc: licensedLyrics.resolve('v6:' + item.hit.id),
        } satisfies HostedTrack;
      })();
    if (!t || !settings) return null;
    const client = createClient('https://' + settings.host, settings.key, {
      auth: { persistSession: false, autoRefreshToken: false },
      global: {
        fetch: (input, init) => fetch(input, { ...init, redirect: 'error' }),
      },
    });
    const { data, error } = await client.storage
      .from('kyron-vinyl')
      .createSignedUrl(id + '/' + t.sha256 + '.mp3', 90);
    if (error || !data?.signedUrl)
      throw new Error('Audio authorization failed');
    return { ...t, url: data.signedUrl };
  },
};

export function restoreReceipt(
  id: number,
  documentId: string,
  sha256: string,
  bytes: number,
) {
  ready.set(id, { documentId, sha256, bytes });
}

// Authenticated prepare-request: the user has tapped a search-only hit, so
// prepare that exact document next. Readiness is still proven by the worker
// upload + API digest verification; this only reorders the queue. Static
// catalogue rows already queued via `priority` on search keep working.
export function requestVkPrepare(id: string) {
  const state = dynamicVkPrepareState(id);
  if (state === 'ready') return { state: 'ready' as const };
  if (state === 'pending') {
    const numeric = Number(id);
    if (Number.isInteger(numeric)) priority = numeric;
    return { state: 'pending' as const };
  }
  // Static catalogue: known only once prepared (search returns ready rows).
  // Prioritize by numeric id so pollVk serves it first when it is pending.
  const numeric = Number(id);
  if (Number.isInteger(numeric) && vkTracks().some((t) => t.id === numeric))
    return { state: 'ready' as const };
  return { state: 'unknown' as const };
}
