import { Discovery } from './vk-discovery';
describe('VK metadata discovery', () => {
  const env = process.env;
  beforeEach(() => {
    process.env = { KYRON_VK_MUSIC: 'true', KYRON_MUSIC_PREVIEW: 'true' };
  });
  afterEach(() => {
    process.env = env;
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
});
