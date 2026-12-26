import { createClient } from '@supabase/supabase-js';

export async function prepareVinyl() {
  const origin = 'https://pefbjatktmznwajqehtm.supabase.co';
  const env = process.env;
  if (
    env.KYRON_MUSIC_PREVIEW !== 'true' ||
    env.KYRON_MUSIC_CATALOGUE === 'true' ||
    env.SUPABASE_URL !== origin ||
    'https://' + env.KYRON_VK_HOST !== origin ||
    !env.SUPABASE_SERVICE_ROLE_KEY
  )
    throw new Error('Unexpected preview project');
  const { storage } = createClient(origin, env.SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false, autoRefreshToken: false },
    global: {
      fetch: (input, init) =>
        fetch(input, {
          ...init,
          redirect: 'error',
          signal: AbortSignal.timeout(5000),
        }),
    },
  });
  const name = 'kyron-vinyl';
  const list = await storage.listBuckets();
  if (list.error) throw list.error;
  if (!list.data.some((b) => b.id === name)) {
    await storage.createBucket(name, {
      public: false,
      fileSizeLimit: 8388608,
      allowedMimeTypes: ['audio/mpeg'],
    });
  }
  const { data, error } = await storage.getBucket(name);
  if (error || data?.public !== false || data.id !== name)
    throw new Error('Expected a private bucket');
}
