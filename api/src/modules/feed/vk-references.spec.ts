import { restore, remember } from './vk-references';
import { dynamicVkTrack, resetDynamicVkForTests } from './vk-on-demand';
import type { PrismaService } from '../../infrastructure/prisma/prisma.service';
describe('VK durable references', () => {
  const env = process.env;
  afterEach(() => {
    process.env = env;
    resetDynamicVkForTests();
    jest.useRealTimers();
  });
  it('recovers a verified selection after restart, respecting expiry', async () => {
    jest.useFakeTimers();
    const expiresAtMs = Date.now() + 7200000;
    process.env = {
      KYRON_VK_ON_DEMAND: 'true',
      KYRON_MUSIC_PREVIEW: 'true',
      KYRON_VK_SUBLICENSE_ID: 'example',
      KYRON_VK_SUBLICENSE_EXPIRES_AT_MS: String(expiresAtMs),
    };
    const hit = {
      id: 12345678,
      documentId: '123',
      title: 'test',
      artist: 'test',
      licenseId: 'example',
      expiresAtMs,
      worldwideInteractive: true as const,
      credit: 'test',
    };
    const receipt = {
      hit,
      dynamic: true,
      ready: { bytes: 100, sha256: 'a'.repeat(64) },
    };
    const db = {
      $queryRaw: jest.fn().mockResolvedValue([{ receipt }]),
      $executeRaw: jest.fn().mockResolvedValue(0),
    } as unknown as PrismaService;
    await restore(db, 'test');
    jest.advanceTimersByTime(3600000);
    expect(dynamicVkTrack('12345678')?.ready).toEqual(receipt.ready);
    await expect(remember(db, 'test', receipt)).rejects.toThrow();
    jest.advanceTimersByTime(3600000);
    expect(dynamicVkTrack('12345678')).toBeUndefined();
  });
});
