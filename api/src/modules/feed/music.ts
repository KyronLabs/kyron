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

export function checkMusic(value?: string) {
  if (value == null) return;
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
