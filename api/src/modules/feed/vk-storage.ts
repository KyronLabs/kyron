import { createClient } from '@supabase/supabase-js';

import { randomUUID } from 'node:crypto';
import { execFileSync } from 'node:child_process';

const KYRON_SUPABASE_ORIGIN = 'https://pefbjatktmznwajqehtm.supabase.co';
const KYRON_SUPABASE_HOST = 'pefbjatktmznwajqehtm.supabase.co';

function configuredOrigin() {
  const value = process.env.SUPABASE_URL?.trim();
  if (!value) return undefined;
  try {
    const url = new URL(value);
    if (
      url.protocol !== 'https:' ||
      url.pathname !== '/' ||
      url.search ||
      url.hash ||
      url.username ||
      url.password ||
      url.host !== KYRON_SUPABASE_HOST
    )
      return undefined;
    return url.origin;
  } catch {
    return undefined;
  }
}

export function previewKey() {
  const env = process.env;
  if (
    env.KYRON_MUSIC_PREVIEW !== 'true' ||
    env.KYRON_MUSIC_CATALOGUE === 'true' ||
    configuredOrigin() !== KYRON_SUPABASE_ORIGIN ||
    env.KYRON_VK_HOST !== KYRON_SUPABASE_HOST ||
    !env.SUPABASE_SERVICE_ROLE_KEY
  )
    return undefined;
  return env.SUPABASE_SERVICE_ROLE_KEY;
}
export function vinylStorage() {
  const key = previewKey();
  if (!key) throw new Error('Unexpected preview project');
  const { storage } = createClient(KYRON_SUPABASE_ORIGIN, key, {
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
  return storage;
}
export async function prepareVinyl() {
  const storage = vinylStorage();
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

export async function probeVinyl() {
  const bucket = vinylStorage().from('kyron-vinyl');
  const path = 'checks/' + randomUUID() + '.mp3';
  const audio = execFileSync(
    'ffmpeg',
    [
      '-nostdin',
      '-v',
      'error',
      '-f',
      'lavfi',
      '-i',
      'anullsrc=r=24000:cl=mono',
      '-t',
      '1',
      '-f',
      'mp3',
      'pipe:1',
    ],
    { timeout: 5000 },
  );
  const upload = await bucket.createSignedUploadUrl(path);
  if (!upload.data) throw new Error('upload signing');
  const options = {
    redirect: 'error' as const,
    signal: AbortSignal.timeout(15000),
  };
  let cleanupFailed = false;
  try {
    const put = await fetch(upload.data.signedUrl, {
      ...options,
      method: 'PUT',
      body: new Uint8Array(audio),
      headers: { 'Content-Type': 'audio/mpeg', 'x-upsert': 'false' },
    });
    if (!put.ok) throw new Error('upload ' + put.status);
    const read = await bucket.createSignedUrl(path, 90);
    if (!read.data) throw new Error('read signing');
    const res = await fetch(read.data.signedUrl, options);
    if (!res.ok || !audio.equals(Buffer.from(await res.arrayBuffer())))
      throw new Error('download mismatch');
  } finally {
    const removed = await bucket.remove([path]);
    cleanupFailed = Boolean(removed.error);
  }
  if (cleanupFailed) throw new Error('cleanup');
}
