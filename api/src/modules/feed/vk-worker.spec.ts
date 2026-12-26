import * as storage from './vk-storage';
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
    jest.restoreAllMocks();
    process.env = env;
  });
  it('authenticates the worker and hides unfinished clips', async () => {
    expect(() => poll(undefined, {})).toThrow();
    expect(() => poll('Bearer ' + 'y'.repeat(40), {})).toThrow();
    expect(await vkProvider.search('two')).toEqual([]);
    expect((await poll(auth, {})).job?.id).toBe(54322);
    expect((await poll(auth, {})).job?.id).toBe(54321);
    expect((await poll(auth, {})).job).toBeNull();
    const report = {
      id: 54322,
      documentId: '457',
      sha256: 'b'.repeat(64),
      bytes: 720620,
    };
    await poll(auth, { ...report, documentId: '456' });
    expect(() => checkMusic('v6:54322:0:0')).toThrow();
    await poll(auth, report);
    await checkMusic('v6:54322:0:0');
    expect(await vkProvider.search('two')).toHaveLength(1);
    process.env.KYRON_DISABLED_TRACKS = 'vk:54322';
    expect(await vkProvider.search('two')).toEqual([]);
    expect(() => checkMusic('v6:54322:0:0')).toThrow();
  });

  it('limits upload grants to pending clips and verifies stored bytes before publication', async () => {
    process.env.KYRON_VK_SETUP = 'true';
    process.env.KYRON_VK_CATALOGUE = JSON.stringify([{ ...grant, id: 54323 }]);
    const row = {
      id: 54323,
      host: process.env.KYRON_VK_HOST,
      documentId: '456',
      sha256: 'a'.repeat(64),
      bytes: 3,
    };
    const createSignedUploadUrl = jest
      .fn()
      .mockResolvedValue({ data: { signedUrl: 'test' } });
    const download = jest.fn().mockResolvedValue({ data: new Blob(['abc']) });
    jest.spyOn(storage, 'prepareVinyl').mockResolvedValue();
    jest.spyOn(storage, 'vinylStorage').mockReturnValue({
      from: () => ({ createSignedUploadUrl, download }),
    } as unknown as ReturnType<typeof storage.vinylStorage>);
    await expect(
      worker.upload({ ...row, documentId: '000' }),
    ).rejects.toThrow();
    await expect(worker.upload({ ...row, sha256: '../' })).rejects.toThrow();
    expect(createSignedUploadUrl).not.toHaveBeenCalled();
    await expect(worker.upload(row)).resolves.toEqual({ url: 'test' });
    expect(createSignedUploadUrl).toHaveBeenCalledWith(
      '54323/' + row.sha256 + '.mp3',
    );
    await expect(worker.poll(row)).rejects.toThrow();
    expect(await vkProvider.search('one')).toHaveLength(0);
    await worker.poll({
      ...row,
      sha256:
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    });
    expect(await vkProvider.search('one')).toHaveLength(1);
    await expect(worker.upload(row)).rejects.toThrow();
  });
});
