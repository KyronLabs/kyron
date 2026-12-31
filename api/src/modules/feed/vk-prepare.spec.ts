import { Discovery } from './vk-discovery';
import { requestVkPrepare } from './vk-music';
import { checkMusic } from './music';
import { resetDynamicVkForTests } from './vk-on-demand';

describe('VK prepare-request flow', () => {
  const env = process.env;
  beforeEach(() => {
    process.env = {
      ...env,
      KYRON_VK_MUSIC: 'true',
      KYRON_VK_HOST: 'abcdefghijklmnopqrst.supabase.co',
      KYRON_VK_STORAGE_KEY: 'fixture',
      KYRON_VK_CATALOGUE: '[]',
      KYRON_MUSIC_PREVIEW: 'true',
      KYRON_MUSIC_CATALOGUE: 'false',
      KYRON_VK_ON_DEMAND: 'true',
      KYRON_VK_SUBLICENSE_ID: 'vk-test-sublicense',
      KYRON_VK_SUBLICENSE_EXPIRES_AT_MS: String(Date.now() + 3600000),
      KYRON_DISABLED_TRACKS: '',
      KYRON_SYNCED_LYRICS: '',
    };
    resetDynamicVkForTests();
  });
  afterEach(() => {
    process.env = env;
    resetDynamicVkForTests();
  });

  it('exposes a stable id for pending hits and prioritizes preparation', async () => {
    const d = new Discovery();
    const pendingSearch = d.search('user', 'artist');
    const { query } = await d.take();
    d.report({
      id: query?.id,
      hits: [{ documentId: '987654321', title: 'Track', artist: 'Artist' }],
    });
    const page = await pendingSearch;
    expect(page.items[0]).toMatchObject({ provider: 'vk', pending: true });
    const id = String(page.items[0].id);

    // Not ready yet: prepare reports pending, posting/playback stay gated.
    expect(requestVkPrepare(id)).toEqual({ state: 'pending' });
    expect(() => checkMusic(`v6:${id}:0:0`)).toThrow();

    // Unknown ids are never prioritized.
    expect(requestVkPrepare('99999999')).toEqual({ state: 'unknown' });
  });
});
