import { createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { recordings } from './recordings';
import { previewKey, vinylStorage } from './vk-storage';
import type { HostedTrack } from './music-provider';

// Original Play Test timing exercise for an instrumental, not a transcription.
const demoVerse = `[00:00.00]<00:00.00>Rain <00:01.00>on <00:02.00>the <00:03.00>roof
[00:04.00]<00:04.00>Coins <00:05.00>in <00:06.00>my <00:07.00>shoe
[00:08.00]<00:08.00>Last <00:09.00>bus <00:10.00>to <00:11.00>Osu
[00:12.00]<00:12.00>Room <00:13.00>here <00:14.00>for <00:15.00>two
[00:16.00]<00:16.00>You <00:17.00>draw <00:18.00>a <00:19.00>sun
[00:20.00]<00:20.00>High <00:21.00>on <00:22.00>the <00:23.00>glass
[00:24.00]<00:24.00>Streetlights <00:25.00>blink <00:26.00>twice
[00:28.00]<00:28.00>As <00:29.00>we <00:30.00>roll <00:31.00>past
[00:32.00]<00:32.00>One <00:33.00>more <00:34.00>stop
[00:36.00]<00:36.00>One <00:37.00>more <00:38.00>turn
[00:40.00]<00:40.00>Daylight <00:41.00>spills <00:42.00>in
[00:44.00]<00:44.00>The <00:45.00>rooftops <00:46.00>burn
[00:48.00]<00:48.00>You <00:49.00>catch <00:50.00>my <00:51.00>eye
[00:52.00]<00:52.00>I <00:53.00>miss <00:54.00>my <00:55.00>street
[00:56.00]<00:56.00>We <00:57.00>walk <00:58.00>back <00:59.00>laughing`;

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
    credit: original.credit + '\nOriginal timed verse · Kyron Play Test',
    waveform: original.waveform,
    provider: 'vk',
    url: '',
    limit: 30,
    sha256: digest,
    bytes: 600764,
    lrc: demoVerse,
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
