import { recordings } from './recordings';
import { BadRequestException } from '@nestjs/common';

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

export function remoteMusic() {
  const live = process.env.KYRON_MUSIC_CATALOGUE === 'true';
  const preview = process.env.KYRON_MUSIC_PREVIEW === 'true';
  if (live === preview) return [];
  const removed = (process.env.KYRON_DISABLED_TRACKS ?? '').split(',');
  return recordings.filter((song) => !removed.includes(String(song.id)));
}

export function checkMusic(value?: string) {
  if (value == null) return;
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
