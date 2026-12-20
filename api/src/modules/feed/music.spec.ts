import { availableMusic, checkMusic, remoteMusic } from './music';

describe('music catalogue', () => {
  const env = process.env;
  beforeEach(() => {
    process.env = {
      ...env,
      KYRON_MUSIC_PREVIEW: 'true',
      KYRON_DISABLED_TRACKS: '',
      KYRON_MUSIC_CATALOGUE: 'false',
    };
  });
  afterEach(() => {
    process.env = env;
  });

  it('validates clip boundaries, version and lyrics', () => {
    expect(() => checkMusic('v2:4:12:1')).not.toThrow();
    for (const clip of ['v1:0:15:1', 'v1:1:0:0', 'v2:2:175:0', 'v2:3:95:0']) {
      expect(() => checkMusic(clip)).not.toThrow();
    }
    for (const clip of [
      'v1:2:0:0',
      'v2:0:0:1',
      'v2:2:176:0',
      'v2:3:96:0',
      'v2:2:0:1',
      'v1:1:16:0',
      'v1:1:00:0',
      'v2:4:13:0',
      '',
    ]) {
      expect(() => checkMusic(clip)).toThrow();
    }
  });

  it('isolates public recordings and fails closed on conflicting flags', () => {
    process.env.KYRON_MUSIC_CATALOGUE = 'true';
    expect(availableMusic()).toEqual([]);
    delete process.env.KYRON_MUSIC_PREVIEW;
    expect(availableMusic().map((song) => song.id)).toEqual([4]);
    expect(() => checkMusic('v1:0:0:1')).toThrow();
    expect(() => checkMusic('v2:4:12:1')).not.toThrow();
    process.env.KYRON_DISABLED_TRACKS = '4';
    expect(() => checkMusic('v2:4:0:1')).toThrow();
  });

  it('serves the instrumental clips without lyrics and honors removal', () => {
    process.env.KYRON_MUSIC_PREVIEW = 'false';
    process.env.KYRON_MUSIC_CATALOGUE = 'true';
    const tracks = remoteMusic();
    expect(new Set(tracks.map((t) => t.id)).size).toBe(tracks.length);
    for (let id = 115; id <= 124; id++) {
      const song = tracks.find((t) => t.id === id);
      expect(song?.waveform).toMatch(/^[a-f0-9]{100}$/);
      expect(song?.credit).toContain('CC0 1.0');
      expect(song?.lyrics).toBe(false);
      expect(() => checkMusic(`v3:${id}:30:0`)).not.toThrow();
      expect(() => checkMusic(`v3:${id}:0:1`)).toThrow();
    }
    process.env.KYRON_DISABLED_TRACKS = '115,124';
    expect(remoteMusic().some((t) => t.id === 115 || t.id === 124)).toBe(false);
    expect(() => checkMusic('v3:115:0:0')).toThrow();
  });

  it('checks server tracks at publication and honors removal', () => {
    expect(() => checkMusic('v3:100:30:0')).not.toThrow();
    expect(() => checkMusic('v3:100:31:0')).toThrow();
    expect(() => checkMusic('v3:100:0:1')).toThrow();
    expect(() => checkMusic('v3:999999:0:0')).toThrow();
    process.env.KYRON_DISABLED_TRACKS = '100';
    expect(() => checkMusic('v3:100:0:0')).toThrow();
  });

  it('enforces removal and the deployment flag', () => {
    process.env.KYRON_DISABLED_TRACKS = '2,3,4';
    expect(availableMusic().map((song) => song.id)).toEqual([0, 1]);
    expect(() => checkMusic('v2:2:0:0')).toThrow();
    delete process.env.KYRON_MUSIC_PREVIEW;
    expect(availableMusic()).toEqual([]);
    expect(() => checkMusic('v1:0:0:0')).toThrow();
    expect(() => checkMusic()).not.toThrow();
  });
});
