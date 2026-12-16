/**
 * Measures what the upload request waits for, before and after the poster
 * moved to the queue.
 *
 * The request once waited for probe + poster (`prepare()` in the old
 * TranscodeService); it now waits for the probe alone, and the poster is cut
 * on the re-encode queue behind a URL the client already holds. This renders
 * the same synthetic clip the numbers in docs/MEDIA_JOBS.md were taken with
 * and times both halves, so a machine can restate the document's numbers for
 * itself.
 *
 * Not a jest spec because CI has no ffmpeg. Run it by hand on a machine that
 * has ffmpeg and ffprobe:
 *
 *   npx ts-node scripts/measure-media-request.ts
 *
 * It writes a temporary clip and deletes it; nothing else is touched.
 */
import { mkdtemp, readFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { SpawnRunner, TranscodeService } from '../src/modules/media/transcode.service';

const WIDTH = 3840;
const HEIGHT = 2160;
const SECONDS = 10;
const RUNS = 3;

const median = (xs: number[]): number =>
  [...xs].sort((a, b) => a - b)[Math.floor(xs.length / 2)];

async function main(): Promise<void> {
  const runner = new SpawnRunner();
  const transcode = new TranscodeService();
  await transcode.onModuleInit();

  if (!transcode.isAvailable) {
    console.log(
      'ffmpeg is not on this machine, so there is nothing to measure. ' +
        'Install ffmpeg and ffprobe and run this again.',
    );
    return;
  }

  const dir = await mkdtemp(join(tmpdir(), 'kyron-measure-'));
  try {
    const clip = join(dir, 'clip.mp4');
    console.log(
      `rendering a ${SECONDS}s ${WIDTH}x${HEIGHT} synthetic clip...`,
    );
    const gen = await runner.run('ffmpeg', [
      '-y',
      '-f',
      'lavfi',
      '-i',
      `testsrc=size=${WIDTH}x${HEIGHT}:rate=30:duration=${SECONDS}`,
      '-c:v',
      'libx264',
      '-preset',
      'veryfast',
      '-pix_fmt',
      'yuv420p',
      clip,
    ]);
    if (gen.code !== 0) {
      throw new Error(`ffmpeg could not render the clip: ${gen.stderr}`);
    }

    const bytes = await readFile(clip);
    const mb = (bytes.length / (1024 * 1024)).toFixed(1);
    console.log(`clip rendered: ${mb} MB. Timing ${RUNS} runs of each.\n`);

    const probeMs: number[] = [];
    const posterMs: number[] = [];
    for (let i = 0; i < RUNS; i += 1) {
      let started = Date.now();
      const shape = await transcode.probe(bytes);
      probeMs.push(Date.now() - started);

      started = Date.now();
      const poster = await transcode.cutPoster(bytes);
      posterMs.push(Date.now() - started);

      if (!shape || !poster) {
        throw new Error(
          'ffmpeg ran but produced no shape or no poster; ' +
            'these numbers would be meaningless.',
        );
      }
    }

    const wait = median(probeMs);
    const usedTo = median(probeMs) + median(posterMs);
    console.log('                            median of ' + RUNS);
    console.log(
      `  probe() -- the request waits for this now:      ${String(wait).padStart(6)} ms`,
    );
    console.log(
      `  probe() + poster -- what it used to wait for:   ${String(usedTo).padStart(6)} ms`,
    );
    console.log(
      '\nA real phone clip encodes slower than this synthetic one, ' +
        'which makes the gap wider, not narrower.',
    );
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
}

main().catch((error) => {
  console.error(String(error));
  process.exitCode = 1;
});
