import type { HostedTrack, MusicProvider } from './music-provider';

const revision = '21f08fd3e3e63454e6993666ae48a45ab7db60cc';
const repo = 'uncle-sheepsky/duru-ai-cc0-bgm';
const catalogue = [
  {
    id: 115,
    title: 'Music from Code',
    file: 'duru-ai-ep2-music.mp3',
    hash: '46221c92b657736567a58aa359ef42cc69a430d767406793772424cad6d60f4c',
    size: 4802394,
  },
  {
    id: 116,
    title: 'Arcade Vibe',
    file: 'duru-arcade-vibe.mp3',
    hash: '0972b796997616edeb780d1f84efca4847330d237092181aa84d1f3a5be9e850',
    size: 2506753,
  },
  {
    id: 117,
    title: 'Channel Surf',
    file: 'duru-rondo.mp3',
    hash: 'bbf0f55e202c2ed3ce95f25d33fb1580e98545b75e657f7ab85c769ac83b8f41',
    size: 2575716,
  },
  {
    id: 118,
    title: 'Lo-Fi Radio Room',
    file: 'duru-roomscene-lofi.mp3',
    hash: '9b883265d8dbca53bedb3e2dcf07f26af19997a79828d1cc1713426af255a45e',
    size: 4162916,
  },
  {
    id: 119,
    title: 'Rhythm Game',
    file: 'hyak-ep1-rhythm.mp3',
    hash: '843ddc7ba6f90c0121334f4749b565b8f3f2dac0bec4ec8df10dabd62006b6d1',
    size: 6402132,
  },
  {
    id: 120,
    title: 'Suika',
    file: 'hyak-ep3-suika.mp3',
    hash: 'fb684210e4dbe26b80928d07c02a6948699eb669397c760b68a7618c5165aadd',
    size: 6402132,
  },
  {
    id: 121,
    title: 'Black Hole',
    file: 'hyak-ep4-blackhole.mp3',
    hash: 'ac50a39d42691f6c4f8433ac5496ea2ce5ea406570faa067ef578b39dda68743',
    size: 6338394,
  },
  {
    id: 122,
    title: '2048',
    file: 'hyak-ep5-2048.mp3',
    hash: 'f390687d18894e43c7171b99025f6b41b4bb04b578b5fbae8b5f3f4f61c44f27',
    size: 6402132,
  },
  {
    id: 123,
    title: 'Galaxy Collision',
    file: 'hyak-ep6-galaxy.mp3',
    hash: 'e7f5a16ea93b6bae64658b01f05a8705b1083ad83df22029e20619d94de21fe0',
    size: 6402132,
  },
  {
    id: 124,
    title: 'Bullet-Hell Dodge',
    file: 'hyak-ep7-danmaku.mp3',
    hash: '1f814abaf5ab48f22fdcd2898bd6fb72a2330c89ba9120027117f402ff066482',
    size: 6402132,
  },
];

export function duruTrack(id: string): HostedTrack | null {
  if (process.env.KYRON_DURU_MUSIC !== 'true') return null;
  const track = catalogue.find((t) => String(t.id) === id);
  if (
    !track ||
    (process.env.KYRON_DISABLED_TRACKS ?? '')
      .split(',')
      .some((x) => [id, 'duru:' + id].includes(x.trim()))
  )
    return null;
  const path = revision + '/mp3/' + track.file;
  return {
    id: track.id,
    title: track.title,
    artist: 'DURU-AI',
    provider: 'duru',
    waveform: '',
    limit: 30,
    lrc: '',
    credit: 'DURU-AI · CC0 1.0 · https://github.com/' + repo + '/blob/' + path,
    bytes: track.size,
    sha256: track.hash,
    url: 'https://raw.githubusercontent.com/' + repo + '/' + path,
  };
}

export const duruProvider: MusicProvider = {
  resolve(id) {
    return Promise.resolve(duruTrack(id));
  },
  search(term) {
    const query = term.trim().toLowerCase();
    return Promise.resolve(
      catalogue.flatMap(({ id }) => {
        const t = duruTrack(String(id));
        return t && (t.title + ' ' + t.artist).toLowerCase().includes(query)
          ? [t]
          : [];
      }),
    );
  },
};
