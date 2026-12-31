import { FeedController } from './feed.controller';
import { discovery } from './vk-discovery';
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
    const expected = {
      page: 1,
      nextCursor: null,
      items: [{ title: 'Track', artist: 'Artist', status: 'unavailable' }],
    };
    expect(await a).toMatchObject(expected);
    expect(await b).toMatchObject(expected);
    const first = await d.search('c', 'artist');
    expect(first).toMatchObject(expected);
    expect(first.listId).toMatch(/^[0-9a-f-]{36}$/);
    await expect(d.search('c', 'artist')).rejects.toThrow();
  });

  it('retains list identity and order across opaque Telegram pages', async () => {
    jest.useFakeTimers().setSystemTime(new Date('2026-01-01T00:00:00Z'));
    const d = new Discovery();
    const firstRequest = d.search('reader', 'artist');
    const { query: firstQuery } = await d.take();
    d.report({
      id: firstQuery?.id,
      hits: [
        { documentId: '1001', title: 'First', artist: 'Artist' },
        { documentId: '1002', title: 'Second', artist: 'Artist' },
      ],
      nextOffset: 'telegram:opaque/page-two',
    });
    const first = await firstRequest;
    expect(first.items.map((row) => row.title)).toEqual(['First', 'Second']);
    expect(first.nextCursor).toMatch(/^[0-9a-f-]{36}$/);

    const secondRequest = d.search('reader', 'artist', first.nextCursor);
    const { query: secondQuery } = await d.take();
    expect(secondQuery).toMatchObject({
      term: 'artist',
      offset: 'telegram:opaque/page-two',
      listId: first.listId,
      page: 2,
    });
    d.report({
      id: secondQuery?.id,
      hits: [
        { documentId: '1002', title: 'Duplicate', artist: 'Artist' },
        { documentId: '1003', title: 'Third', artist: 'Artist' },
      ],
      nextOffset: 'telegram:opaque/page-three',
    });
    const second = await secondRequest;
    expect(second).toMatchObject({
      listId: first.listId,
      page: 2,
      items: [{ title: 'Third', artist: 'Artist', status: 'unavailable' }],
    });
    expect(second.nextCursor).toMatch(/^[0-9a-f-]{36}$/);
    await expect(
      d.search('reader', 'different', second.nextCursor),
    ).rejects.toThrow();

    const thirdRequest = d.search('reader', 'artist', second.nextCursor);
    const { query: thirdQuery } = await d.take();
    expect(thirdQuery?.offset).toBe('telegram:opaque/page-three');
    d.report({
      id: thirdQuery?.id,
      hits: [{ documentId: '1004', title: 'Fourth', artist: 'Artist' }],
      // A broken upstream cursor must terminate pagination instead of looping.
      nextOffset: 'telegram:opaque/page-three',
    });
    const third = await thirdRequest;
    expect(third).toMatchObject({
      listId: first.listId,
      page: 3,
      nextCursor: null,
      items: [{ title: 'Fourth', artist: 'Artist', status: 'unavailable' }],
    });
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
    const response = await result;
    // Pending hits expose only the stable VK id (never the documentId) so the
    // picker can request preparation; they carry no playable fields.
    expect(response.items).toHaveLength(1);
    expect(response.items[0]).toMatchObject({
      title: 'Track',
      artist: 'Artist',
      provider: 'vk',
      pending: true,
    });
    expect(typeof response.items[0].id).toBe('number');
    expect(response.items[0]).not.toHaveProperty('documentId');
    expect(response.items[0]).not.toHaveProperty('url');
  });
});

it('keeps legacy discovery arrays and opts new clients into pages', async () => {
  const controller = new FeedController({} as never);
  const req = { user: { id: 'viewer' } } as never;
  const page = { items: [], page: 1, listId: 'test', nextCursor: null };
  const search = jest.spyOn(discovery, 'search').mockResolvedValue(page);
  try {
    expect(await controller.discoverVk(req, 'test')).toEqual([]);
    expect(await controller.discoverVk(req, 'test', undefined, true)).toEqual(
      page,
    );
  } finally {
    search.mockRestore();
  }
});
