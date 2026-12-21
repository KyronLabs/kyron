import { createClient } from '@supabase/supabase-js';
import { licensedLyrics } from './lyrics-provider';
import type { HostedTrack, MusicProvider } from './music-provider';

function config() {
  const host = process.env.KYRON_VK_HOST;
  const key = process.env.KYRON_VK_STORAGE_KEY;
  if (
    process.env.KYRON_VK_MUSIC !== 'true' ||
    !host ||
    !/^[a-z0-9]{20}\.supabase\.co$/.test(host) ||
    !key
  )
    return null;
  return { host, key };
}

export function vkTracks(): HostedTrack[] {
  if (!config()) return [];
  const disabled = (process.env.KYRON_DISABLED_TRACKS ?? '')
    .split(',')
    .map((x) => x.trim());
  try {
    const rows: unknown = JSON.parse(process.env.KYRON_VK_CATALOGUE ?? '[]');
    if (!Array.isArray(rows) || rows.length > 250) return [];
    const tracks: HostedTrack[] = [];
    const seen = new Set<number>();
    for (const item of rows as unknown[]) {
      if (!item || typeof item !== 'object') continue;
      const {
        id,
        title,
        artist,
        credit,
        sha256,
        bytes,
        expiresAtMs,
        licenseId,
        worldwideInteractive,
        documentId,
      } = item as Record<string, unknown>;
      if (
        typeof id !== 'number' ||
        !Number.isInteger(id) ||
        id < 1000 ||
        id > 99999999 ||
        typeof documentId !== 'string' ||
        !/^\d{1,20}$/.test(documentId) ||
        typeof licenseId !== 'string' ||
        !licenseId.trim() ||
        worldwideInteractive !== true ||
        typeof expiresAtMs !== 'number' ||
        !Number.isSafeInteger(expiresAtMs) ||
        expiresAtMs <= Date.now() + 120000 ||
        typeof sha256 !== 'string' ||
        !/^[a-f0-9]{64}$/.test(sha256) ||
        typeof bytes !== 'number' ||
        !Number.isInteger(bytes) ||
        bytes < 1 ||
        bytes > 8388608 ||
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
      if (seen.has(id)) return [];
      seen.add(id);
      if (disabled.includes(String(id)) || disabled.includes('vk:' + id))
        continue;
      tracks.push({
        id,
        title,
        artist,
        credit,
        sha256,
        bytes,
        limit: 30,
        provider: 'vk',
        url: '',
        waveform: '',
        lrc: licensedLyrics.resolve('v6:' + id),
      });
    }
    return tracks;
  } catch {
    return [];
  }
}

export const vkProvider: MusicProvider = {
  search(term) {
    const q = term.trim().toLowerCase();
    return Promise.resolve(
      vkTracks()
        .filter((t) => (t.title + ' ' + t.artist).toLowerCase().includes(q))
        .slice(0, 25),
    );
  },
  async resolve(id) {
    const settings = config();
    const t = vkTracks().find((x) => String(x.id) === id);
    if (!t || !settings) return null;
    const client = createClient('https://' + settings.host, settings.key, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data, error } = await client.storage
      .from('kyron-vinyl')
      .createSignedUrl(id + '/' + t.sha256 + '.mp3', 90);
    if (error || !data?.signedUrl)
      throw new Error('Audio authorization failed');
    return { ...t, url: data.signedUrl };
  },
};
