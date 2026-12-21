import type { ExecutionContext } from '@nestjs/common';
import { VkWorkerController, VkWorkerGuard } from './vk-worker.controller';
import { vkProvider } from './vk-music';
import { checkMusic } from './music';

describe('automatic music preparation', () => {
  const env = process.env;
  const worker = new VkWorkerController();
  const poll = (authorization: string | undefined, report: unknown) => {
    const ctx = {
      switchToHttp: () => ({
        getRequest: () => ({ headers: { authorization } }),
      }),
    } as unknown as ExecutionContext;
    new VkWorkerGuard().canActivate(ctx);
    return worker.poll(report);
  };
  const token = 'z'.repeat(40);
  const auth = 'Bearer ' + token;
  const grant = {
    title: 'One',
    artist: 'Example',
    credit: 'Example',
    licenseId: 'test',
    worldwideInteractive: true,
    expiresAtMs: Date.now() + 3600000,
    id: 54321,
    documentId: '456',
  };
  beforeEach(() => {
    process.env = {
      ...env,
      KYRON_VK_WORKER_TOKEN: token,
      KYRON_VK_HOST: 'abcdefghijklmnopqrst.supabase.co',
      KYRON_VK_STORAGE_KEY: 'fixture',
      KYRON_VK_MUSIC: 'true',
      KYRON_MUSIC_PREVIEW: 'true',
      KYRON_MUSIC_CATALOGUE: 'false',
      KYRON_DISABLED_TRACKS: '',
      KYRON_VK_CATALOGUE: JSON.stringify([
        grant,
        { ...grant, title: 'Two', id: 54322, documentId: '457' },
      ]),
    };
  });
  afterEach(() => {
    process.env = env;
  });
  it('authenticates the worker and hides unfinished clips', async () => {
    expect(() => poll(undefined, {})).toThrow();
    expect(() => poll('Bearer ' + 'y'.repeat(40), {})).toThrow();
    expect(await vkProvider.search('two')).toEqual([]);
    expect(poll(auth, {}).job?.id).toBe(54322);
    expect(poll(auth, {}).job?.id).toBe(54321);
    expect(poll(auth, {}).job).toBeNull();
    const report = {
      id: 54322,
      documentId: '457',
      sha256: 'b'.repeat(64),
      bytes: 720620,
    };
    poll(auth, { ...report, documentId: '456' });
    expect(() => checkMusic('v6:54322:0:0')).toThrow();
    poll(auth, report);
    await checkMusic('v6:54322:0:0');
    expect(await vkProvider.search('two')).toHaveLength(1);
    process.env.KYRON_DISABLED_TRACKS = 'vk:54322';
    expect(await vkProvider.search('two')).toEqual([]);
    expect(() => checkMusic('v6:54322:0:0')).toThrow();
  });
});
