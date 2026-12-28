import { prepareVinyl } from './vk-storage';
import { createClient } from '@supabase/supabase-js';
jest.mock('@supabase/supabase-js', () => ({ createClient: jest.fn() }));
describe('play test vinyl storage', () => {
  const env = process.env;
  const bucket = { id: 'kyron-vinyl', public: false };
  const storage = {
    listBuckets: jest.fn(),
    createBucket: jest.fn(),
    getBucket: jest.fn(),
  };
  beforeEach(() => {
    jest.resetAllMocks();
    const host = 'pefbjatktmznwajqehtm.supabase.co';
    process.env = {
      KYRON_MUSIC_PREVIEW: 'true',
      SUPABASE_URL: 'https://' + host,
      KYRON_VK_HOST: host,
      SUPABASE_SERVICE_ROLE_KEY: 'mock',
    };
    (createClient as jest.Mock).mockReturnValue({ storage });
    storage.listBuckets.mockResolvedValue({ data: [] });
    storage.getBucket.mockResolvedValue({ data: bucket });
  });
  afterEach(() => {
    process.env = env;
  });
  it('creates restricted private storage and checks it', async () => {
    await prepareVinyl();
    expect(storage.createBucket).toHaveBeenCalledWith(bucket.id, {
      public: false,
      fileSizeLimit: 8388608,
      allowedMimeTypes: ['audio/mpeg'],
    });
    expect(storage.getBucket).toHaveBeenCalledWith(bucket.id);
  });
  it('rejects a public bucket without modifying it', async () => {
    storage.listBuckets.mockResolvedValue({ data: [bucket] });
    storage.getBucket.mockResolvedValue({ data: { ...bucket, public: true } });
    await expect(prepareVinyl()).rejects.toThrow();
    expect(storage.createBucket).not.toHaveBeenCalled();
  });
  it('never sends credentials to a different project', async () => {
    process.env.KYRON_VK_HOST = 'other.supabase.co';
    await expect(prepareVinyl()).rejects.toThrow();
    expect(createClient).not.toHaveBeenCalled();
  });
});
