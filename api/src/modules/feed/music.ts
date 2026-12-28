import { vkTracks } from './vk-music';
import { licensedLyrics } from './lyrics-provider';
import { duruTrack } from './duru-music';
import { recordings } from './recordings';
import { commonsMusic } from './commons-music';
import { BadRequestException } from '@nestjs/common';
import { dynamicVkTrack } from './vk-on-demand';

export const musicCatalog = [
  { id: 0, title: 'Last bus to Osu', artist: 'Kyron', lyrics: true },
  { id: 1, title: 'Sea glass', artist: 'Kyron', lyrics: false },
  { id: 2, title: 'Carefree', artist: 'Kevin MacLeod', lyrics: false },
  {
    id: 3,
    title: 'Monkeys Spinning Monkeys',
    artist: 'Kevin MacLeod',
    lyrics: false,
  },
  { id: 4, title: 'Auld Lang Syne', artist: 'Bautsch', lyrics: true },
];

// IDs are immutable. Only include recordings with worldwide clip and remix rights.
export function availableMusic() {
  const publicMode = process.env.KYRON_MUSIC_CATALOGUE === 'true';
  const preview = process.env.KYRON_MUSIC_PREVIEW === 'true';
  if (publicMode === preview) return [];
  const removed = (process.env.KYRON_DISABLED_TRACKS ?? '').split(',');
  return musicCatalog.filter(
    (song) => (preview || song.id === 4) && !removed.includes(String(song.id)),
  );
}

export function remoteMusicEnabled() {
  const live = process.env.KYRON_MUSIC_CATALOGUE === 'true';
  const preview = process.env.KYRON_MUSIC_PREVIEW === 'true';
  return live !== preview;
}

export function remoteMusic() {
  if (!remoteMusicEnabled()) return [];
  const removed = (process.env.KYRON_DISABLED_TRACKS ?? '').split(',');
  return recordings
    .filter((song) => !removed.includes(String(song.id)))
    .map((song) => {
      const lrc = licensedLyrics.resolve('v3:' + song.id);
      return { ...song, lrc, lyrics: Boolean(lrc) };
    });
}

async function checkCommonsMusic(value: string) {
  if (!remoteMusicEnabled()) {
    throw new BadRequestException('Invalid music attachment.');
  }
  const parts = /^v4:([1-9][0-9]{2,9}):([0-9]|[12][0-9]|30)$/.exec(value);
  const track = parts ? await commonsMusic(parts[1]) : null;
  if (!parts || !track || Number(parts[2]) > track.limit) {
    throw new BadRequestException('Invalid music attachment.');
  }
}

export function checkMusic(value?: string): void | Promise<void> {
  if (value == null) return;
  if (value.startsWith('v6:')) {
    const m = /^v6:([1-9][0-9]{3,7}):([0-9]|[12][0-9]|30):([01])$/.exec(value);
    const track =
      m && remoteMusicEnabled()
        ? vkTracks().find((t) => String(t.id) === m[1])
        : undefined;
    const dynamic = m && !track ? dynamicVkTrack(m[1]) : undefined;
    if (!m || (!track && !dynamic) || (m[3] === '1' && !track?.lrc))
      throw new BadRequestException('Invalid music attachment.');
    return;
  }
  if (value.startsWith('v5:')) {
    const match = /^v5:(11[5-9]|12[0-4]):([0-9]|[12][0-9]|30)$/.exec(value);
    if (!remoteMusicEnabled() || !match || !duruTrack(match[1]))
      throw new BadRequestException('Invalid music attachment.');
    return;
  }
  if (value.startsWith('v4:')) return checkCommonsMusic(value);
  if (value.startsWith('v3:')) {
    const parts = /^v3:([1-9][0-9]{2,7}):([0-9]|[12][0-9]|30):([01])$/.exec(
      value,
    );
    const song = remoteMusic().find((item) => String(item.id) === parts?.[1]);
    if (!parts || !song || (parts[3] === '1' && !song.lrc)) {
      throw new BadRequestException('Invalid music attachment.');
    }
    return;
  }
  const match = /^v([12]):([0-4]):([0-9]|[1-9][0-9]{1,2}):([01])$/.exec(value);
  const track = availableMusic().find((item) => String(item.id) === match?.[2]);
  if (
    !match ||
    !track ||
    (track.id < 2 ? '1' : '2') !== match[1] ||
    Number(match[3]) > [15, 15, 175, 95, 12][track.id] ||
    (!track.lyrics && match[4] === '1')
  ) {
    throw new BadRequestException('Invalid music attachment.');
  }
}
