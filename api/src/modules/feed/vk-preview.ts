import { createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { recordings } from './recordings';
import { previewKey, vinylStorage } from './vk-storage';
import type { HostedTrack } from './music-provider';

// Reserved Play Test reference. Never match this recording to a bot result.
export const previewId = 9999;
const digest =
  'd42123de009d8c65007f9ab9d4ce976570e91cdc8697454e9ddce8a6c07576e8';
let verified = false;

function enabled() {
  return (
    process.env.KYRON_VINYL_TEST === 'true' &&
    !!previewKey() &&
    process.env.KYRON_VK_MUSIC === 'true' &&
    !(process.env.KYRON_DISABLED_TRACKS ?? '')
      .split(',')
      .some((k) => ['2', '100', '9999', 'vk:9999'].includes(k.trim()))
  );
}
export function previewTrack(): HostedTrack | undefined {
  if (!verified || !enabled()) return;
  const original = recordings.find((t) => t.id === 100);
  if (!original) return;
  return {
    id: previewId,
    title: original.title + ' · Vinyl test',
    artist: original.artist,
    credit: original.credit,
    waveform: original.waveform,
    provider: 'vk',
    url: '',
    limit: 30,
    sha256: digest,
    bytes: 600764,
    lrc: '',
  };
}

export async function preparePreview() {
  verified = false;
  if (!enabled()) return;
  const path = previewId + '/' + digest + '.mp3';
  const bucket = vinylStorage().from('kyron-vinyl');
  const found = await bucket.list(String(previewId), {
    search: digest + '.mp3',
  });
  if (found.error) throw new Error('Storage lookup failed');
  if (!found.data.some((f) => f.name === digest + '.mp3')) {
    const audio = await readFile('/app/music/preview.mp3');
    if (createHash('sha256').update(audio).digest('hex') !== digest)
      throw new Error('Unexpected source');
    const put = await bucket.upload(path, audio, {
      contentType: 'audio/mpeg',
      upsert: false,
    });
    if (put.error) throw new Error('Storage write failed');
  }
  const signed = await bucket.createSignedUrl(path, 90);
  if (!signed.data) throw new Error('Signing failed');
  const url = new URL(signed.data.signedUrl);
  if (
    url.origin !== 'https://' + process.env.KYRON_VK_HOST ||
    url.pathname !== '/storage/v1/object/sign/kyron-vinyl/' + path ||
    !url.searchParams.get('token')
  )
    throw new Error('Unexpected delivery URL');
  const response = await fetch(url, {
    redirect: 'error',
    signal: AbortSignal.timeout(10000),
  });
  if (!response.ok) throw new Error('Delivery failed');
  const bytes = Buffer.from(await response.arrayBuffer());
  if (
    bytes.length !== 600764 ||
    createHash('sha256').update(bytes).digest('hex') !== digest
  )
    throw new Error('Integrity failed');
  verified = true;
}
