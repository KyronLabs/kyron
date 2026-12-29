import { createHash } from 'node:crypto';
import * as storage from './vk-storage';
import * as references from './vk-references';
import {
  VkEmbeddedWorker,
  resetEmbeddedWorkerForTests,
  vkEmbeddedWorkerConfigured,
} from './vk-embedded-worker';
import { vkProvider } from './vk-music';

describe('embedded VK delivery worker (in-process supervision)', () => {
  const env = process.env;
  const audio = Buffer.from('abc');
  const sha256 = createHash('sha256').update(audio).digest('hex');
  let worker: VkEmbeddedWorker;

  const fakeDb = {} as never;

  beforeEach(() => {
    resetEmbeddedWorkerForTests();
    worker = new VkEmbeddedWorker(fakeDb);
    process.env = {
      ...env,
      KYRON_VK_HOST: 'abcdefghijklmnopqrst.supabase.co',
      KYRON_VK_STORAGE_KEY: 'fixture',
      KYRON_VK_MUSIC: 'true',
      KYRON_MUSIC_PREVIEW: 'true',
      KYRON_MUSIC_CATALOGUE: 'false',
      KYRON_VK_SETUP: 'true',
      TG_SEARCH_SESSION: 'fixture-session',
      TG_API_ID: '12345',
      TG_API_HASH: 'fixture-hash',
      TG_SEARCH_BOT_ID: '999',
      KYRON_VK_CATALOGUE: JSON.stringify([
        {
          title: 'One',
          artist: 'Example',
          credit: 'Example',
          licenseId: 'test',
          worldwideInteractive: true,
          expiresAtMs: Date.now() + 3600000,
          id: 54331,
          documentId: '456',
        },
      ]),
    };
  });

  afterEach(() => {
    jest.restoreAllMocks();
    process.env = env;
  });

  it('is configured only when every gate is present', () => {
    expect(vkEmbeddedWorkerConfigured()).toBe(true);
    delete process.env.TG_SEARCH_SESSION;
    expect(vkEmbeddedWorkerConfigured()).toBe(false);
  });

  it('stays off when the kill switch is set', () => {
    process.env.KYRON_VK_EMBEDDED_WORKER = 'false';
    expect(vkEmbeddedWorkerConfigured()).toBe(false);
  });

  it('verifies the uploaded object before marking a clip ready', async () => {
    const createSignedUploadUrl = jest
      .fn()
      .mockResolvedValue({ data: { signedUrl: 'https://storage.test/up' } });
    const download = jest.fn().mockResolvedValue({ data: new Blob([audio]) });
    jest.spyOn(storage, 'prepareVinyl').mockResolvedValue();
    jest.spyOn(storage, 'vinylStorage').mockReturnValue({
      from: () => ({ createSignedUploadUrl, download }),
    } as unknown as ReturnType<typeof storage.vinylStorage>);
    const remember = jest
      .spyOn(references, 'remember')
      .mockResolvedValue(undefined as never);
    const fetchSpy = jest
      .spyOn(globalThis, 'fetch')
      .mockResolvedValue(new Response('ok', { status: 200 }));

    const job = {
      id: 54331,
      title: 'One',
      artist: 'Example',
      credit: 'Example',
      documentId: '456',
      licenseId: 'test',
      expiresAtMs: Date.now() + 3600000,
      worldwideInteractive: true as const,
    };
    const prepared = (
      worker as unknown as {
        verifyAndPublish: (
          j: typeof job,
          r: Record<string, unknown>,
        ) => Promise<void>;
      }
    ).verifyAndPublish(job, {
      sha256,
      bytes: audio.length,
      audioB64: audio.toString('base64'),
    });
    await expect(prepared).resolves.toBeUndefined();
    expect(createSignedUploadUrl).toHaveBeenCalledWith(
      '54331/' + sha256 + '.mp3',
    );
    expect(fetchSpy).toHaveBeenCalled();
    expect(remember).toHaveBeenCalled();
    expect(await vkProvider.search('one')).toHaveLength(1);
  });

  it('rejects a clip whose digest does not match the child report', async () => {
    jest.spyOn(storage, 'prepareVinyl').mockResolvedValue();
    const job = {
      id: 54331,
      title: 'One',
      artist: 'Example',
      credit: 'Example',
      documentId: '456',
      licenseId: 'test',
      expiresAtMs: Date.now() + 3600000,
      worldwideInteractive: true as const,
    };
    await expect(
      (
        worker as unknown as {
          verifyAndPublish: (
            j: typeof job,
            r: Record<string, unknown>,
          ) => Promise<void>;
        }
      ).verifyAndPublish(job, {
        sha256: 'a'.repeat(64),
        bytes: audio.length,
        audioB64: audio.toString('base64'),
      }),
    ).rejects.toThrow();
  });
});
