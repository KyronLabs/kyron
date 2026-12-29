import { preparePreview, previewTrack } from './vk-preview';
import { vinylStorage } from './vk-storage';
import { checkMusic } from './music';
import { vkProvider } from './vk-music';
import { readFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
jest.mock('./vk-storage', () => ({
  previewKey: () => 'fixture',
  vinylStorage: jest.fn(),
}));
describe('private preview recording', () => {
  const env = process.env;
  afterEach(() => {
    process.env = env;
    jest.restoreAllMocks();
  });
  it('requires verified bytes, permits a 30 second offset and respects takedowns', async () => {
    const host = 'pefbjatktmznwajqehtm.supabase.co';
    process.env = {
      KYRON_VK_MUSIC: 'true',
      KYRON_VK_HOST: host,
      KYRON_VINYL_TEST: 'true',
      KYRON_MUSIC_PREVIEW: 'true',
    };
    const bytes = readFileSync('music/100.mp3');
    const name = createHash('sha256').update(bytes).digest('hex') + '.mp3';
    const signedUrl =
      'https://' +
      host +
      '/storage/v1/object/sign/kyron-vinyl/9999/' +
      name +
      '?token=fixture';
    (vinylStorage as jest.Mock).mockReturnValue({
      from: () => ({
        list: () => Promise.resolve({ data: [{ name }] }),
        createSignedUrl: () => Promise.resolve({ data: { signedUrl } }),
      }),
    });
    jest
      .spyOn(global, 'fetch')
      .mockResolvedValueOnce(new Response('bad'))
      .mockResolvedValueOnce(new Response(new Uint8Array(bytes)));
    await expect(preparePreview()).rejects.toThrow();
    expect(previewTrack()).toBeUndefined();
    await preparePreview();
    expect(await vkProvider.search('vinyl test')).toHaveLength(1);
    const lines = previewTrack()?.lrc.split('\n');
    expect(lines).toHaveLength(15);
    expect(lines?.[7]).toContain('<00:30.00>roll');
    expect(lines?.[14]).toContain('<00:59.00>laughing');
    await checkMusic('v6:9999:0:1');
    await checkMusic('v6:9999:30:1');
    await checkMusic('v6:9999:30:0');
    expect(() => checkMusic('v6:9999:31:0')).toThrow();
    process.env.KYRON_DISABLED_TRACKS = '100';
    expect(() => checkMusic('v6:9999:0:0')).toThrow();
  });
});
