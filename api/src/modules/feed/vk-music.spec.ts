import { vkProvider } from './vk-music';
import { checkMusic } from './music';
const mockSign = jest.fn();
jest.mock('@supabase/supabase-js', () => ({
  createClient: () => ({
    storage: { from: () => ({ createSignedUrl: mockSign }) },
  }),
}));
describe('VK licensed clips', () => {
  const env = process.env;
  const row = {
    id: 1001,
    title: 'Night',
    artist: 'Test',
    credit: 'Credit',
    documentId: '987',
    licenseId: 'test',
    expiresAtMs: Date.now() + 3600000,
    worldwideInteractive: true,
    sha256: 'a'.repeat(64),
    bytes: 720000,
  };
  beforeEach(() => {
    mockSign.mockReset();
    process.env = {
      ...env,
      KYRON_VK_MUSIC: 'true',
      KYRON_VK_HOST: 'abcdefghijklmnopqrst.supabase.co',
      KYRON_VK_STORAGE_KEY: 'fixture',
      KYRON_VK_CATALOGUE: JSON.stringify([row]),
      KYRON_MUSIC_PREVIEW: 'true',
      KYRON_MUSIC_CATALOGUE: 'false',
      KYRON_DISABLED_TRACKS: '',
      KYRON_SYNCED_LYRICS: '',
    };
  });
  afterEach(() => {
    process.env = env;
  });
  it('resolves only approved references and signs only on resolution', async () => {
    expect(await vkProvider.search('night')).toHaveLength(1);
    await checkMusic('v6:1001:30:0');
    expect(mockSign).not.toHaveBeenCalled();
    mockSign.mockResolvedValue({ data: { signedUrl: 'signed' } });
    expect((await vkProvider.resolve('1001'))?.url).toBe('signed');
    expect(mockSign).toHaveBeenCalledWith('1001/' + row.sha256 + '.mp3', 90);
    for (const v of ['v6:1001:0:1', 'v6:1001:31:0', 'v6:1002:0:0', 'v6:1001:1'])
      expect(() => checkMusic(v)).toThrow();
    process.env.KYRON_DISABLED_TRACKS = 'vk:1001';
    expect(await vkProvider.resolve('1001')).toBeNull();
    expect(() => checkMusic('v6:1001:0:0')).toThrow();
  });
  it('rejects expired, duplicate, missing or unauthorized entries', async () => {
    for (const rows of [
      [{ ...row, expiresAtMs: 1 }],
      [row, row],
      [],
      [{ ...row, worldwideInteractive: false }],
      [{ ...row, sha256: 'bad' }],
    ]) {
      process.env.KYRON_VK_CATALOGUE = JSON.stringify(rows);
      expect(await vkProvider.search('')).toEqual([]);
      expect(await vkProvider.resolve('1001')).toBeNull();
    }
    expect(mockSign).not.toHaveBeenCalled();
  });
});
