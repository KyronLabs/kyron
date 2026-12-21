import { duruProvider } from './duru-music';
import { checkMusic } from './music';

describe('DURU-AI hosted clips', () => {
  const original = process.env;
  beforeEach(() => {
    process.env = {
      ...original,
      KYRON_MUSIC_PREVIEW: 'true',
      KYRON_MUSIC_CATALOGUE: 'false',
      KYRON_DURU_MUSIC: 'true',
      KYRON_DISABLED_TRACKS: '',
    };
  });
  afterEach(() => {
    process.env = original;
  });
  it('resolves pinned recordings without storing audio or lyrics', async () => {
    const tracks = await duruProvider.search('');
    expect(new Set(tracks.map((t) => t.sha256)).size).toBe(10);
    expect(await duruProvider.search('ARCADE')).toHaveLength(1);
    for (const t of tracks) {
      expect(t.bytes).toBeLessThanOrEqual(8388608);
      expect(t.sha256).toMatch(/^[a-f0-9]{64}$/);
      expect(
        t.url.startsWith(
          'https://raw.githubusercontent.com/uncle-sheepsky/duru-ai-cc0-bgm/',
        ),
      ).toBe(true);
      expect(t.lrc).toBe('');
      expect(await duruProvider.resolve(String(t.id))).toEqual(t);
      await checkMusic('v5:' + t.id + ':30');
    }
  });
  it('rejects unknown IDs, invalid selections and revoked tracks', async () => {
    for (const v of [
      'v5:114:0',
      'v5:125:0',
      'v5:115:31',
      'v5:115:0:1',
      'v3:115:0:0',
    ])
      expect(() => checkMusic(v)).toThrow();
    process.env.KYRON_DISABLED_TRACKS = 'duru:115, 116';
    expect(await duruProvider.resolve('115')).toBeNull();
    expect(await duruProvider.search('')).toHaveLength(8);
    expect(() => checkMusic('v5:116:0')).toThrow();
    process.env.KYRON_DURU_MUSIC = 'false';
    expect(await duruProvider.search('')).toEqual([]);
    expect(() => checkMusic('v5:124:0')).toThrow();
  });
});

describe('synchronized display rights', () => {
  it('requires an unexpired recording-specific grant with ordered timestamps', async () => {
    const env = process.env;
    try {
      process.env = {
        ...env,
        KYRON_MUSIC_PREVIEW: 'true',
        KYRON_MUSIC_CATALOGUE: 'false',
        KYRON_DISABLED_TRACKS: '',
      };
      const grant = {
        synchronizedDisplay: true,
        licenseId: 'test',
        expiresAtMs: Date.now() + 60000,
        lrc: '[00:00.00]One\n[00:02.00]Two',
      };
      process.env.KYRON_SYNCED_LYRICS = JSON.stringify({ 'v3:100': grant });
      await checkMusic('v3:100:0:1');
      expect(() => checkMusic('v3:101:0:1')).toThrow();
      for (const change of [
        { expiresAtMs: 0 },
        { synchronizedDisplay: false },
        { lrc: '[00:05.00]Two\n[00:02.00]One' },
      ]) {
        process.env.KYRON_SYNCED_LYRICS = JSON.stringify({
          'v3:100': { ...grant, ...change },
        });
        expect(() => checkMusic('v3:100:0:1')).toThrow();
        await checkMusic('v3:100:0:0');
      }
    } finally {
      process.env = env;
    }
  });
});
