import { Discovery } from './vk-discovery';
import { resetDynamicVkForTests } from './vk-on-demand';
describe('VK metadata discovery', () => {
  const env = process.env;
  beforeEach(() => {
    process.env = { KYRON_VK_MUSIC: 'true', KYRON_MUSIC_PREVIEW: 'true' };
  });
  afterEach(() => {
    process.env = env;
    resetDynamicVkForTests();
    jest.useRealTimers();
  });
  it('works without inventory, strips private identifiers and deduplicates searches', async () => {
    const d = new Discovery();
    const pending = d.take();
    const a = d.search('a', '  Artist ');
    const b = d.search('b', 'artist');
    const { query } = await pending;
    expect(query?.term).toBe('Artist');
    expect(d.report({ id: 'invalid', hits: [] }).accepted).toBe(false);
    const row = {
      documentId: '1234',
      title: 'Track',
      artist: 'Artist',
      url: 'secret',
    };
    d.report({ id: query?.id, hits: [row, row, null] });
    const expected = [{ title: 'Track', artist: 'Artist' }];
    expect(await a).toEqual(expected);
    expect(await b).toEqual(expected);
    expect(await d.search('c', 'artist')).toEqual(expected);
    await expect(d.search('c', 'artist')).rejects.toThrow();
  });
  it('expires requests when the worker is offline', async () => {
    jest.useFakeTimers();
    const d = new Discovery();
    const check = expect(d.search('user', 'track')).rejects.toThrow();
    jest.advanceTimersByTime(11000);
    await check;
  });
  it('never dispatches in production', async () => {
    process.env.KYRON_MUSIC_CATALOGUE = 'true';
    await expect(new Discovery().search('user', 'track')).rejects.toThrow();
  });

  it('keeps pending search results unselectable', async () => {
    process.env.KYRON_VK_ON_DEMAND = 'true';
    process.env.KYRON_VK_SUBLICENSE_ID = 'vk-test-sublicense';
    process.env.KYRON_VK_SUBLICENSE_EXPIRES_AT_MS = String(
      Date.now() + 3600000,
    );
    const d = new Discovery();
    const result = d.search('user', 'artist');
    const { query } = await d.take();
    d.report({
      id: query?.id,
      hits: [{ documentId: '987654321', title: 'Track', artist: 'Artist' }],
    });
    const rows = await result;
    // Pending hits expose only the stable VK id (never the documentId) so the
    // picker can request preparation; they carry no playable fields.
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({
      title: 'Track',
      artist: 'Artist',
      provider: 'vk',
      pending: true,
    });
    expect(typeof rows[0].id).toBe('number');
    expect(rows[0]).not.toHaveProperty('documentId');
    expect(rows[0]).not.toHaveProperty('url');
  });
});
