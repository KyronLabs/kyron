import { randomUUID } from 'node:crypto';

import { PrismaClient, ReportTarget } from '@prisma/client';

import type { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { MediaScanQueue } from './media-scan-queue.service';

/**
 * The scan queue's claim against a real Postgres: one statement, so claiming
 * cannot race, and the SQL it is made of is exactly what a double would
 * smooth over. Skipped unless MODERATION_TEST_DATABASE_URL names a migrated
 * database. Run it before changing anything here:
 *
 *   MODERATION_TEST_DATABASE_URL=postgresql://... npx jest media-scan.db
 */
const url = process.env.MODERATION_TEST_DATABASE_URL;
const run = url ? describe : describe.skip;

run('the scan queue, against a real database', () => {
  let prisma: PrismaClient;
  let queue: MediaScanQueue;

  const subject = () => ({
    target: ReportTarget.POST,
    targetId: randomUUID(),
    userId: randomUUID(),
  });

  beforeAll(() => {
    prisma = new PrismaClient({ datasources: { db: { url } } });
    queue = new MediaScanQueue(prisma as PrismaService);
  });

  afterAll(async () => {
    await prisma?.$disconnect();
  });

  it('a queued subject is claimed once, finished once', async () => {
    const one = subject();
    await queue.enqueue(one);

    const claimed = await queue.claim();
    expect(claimed).toMatchObject({
      target: one.target,
      targetId: one.targetId,
      status: 'RUNNING',
      attempts: 1,
    });

    // Claimed by this worker: nobody else takes it while it runs.
    await expect(queue.claim()).resolves.toBeNull();

    await queue.finish(claimed!.id);
    await expect(
      prisma.mediaScanJob.findUnique({ where: { id: claimed!.id } }),
    ).resolves.toMatchObject({ status: 'DONE' });
  });

  it('the same subject re-queued is the same row, owed a fresh look', async () => {
    const one = subject();
    await queue.enqueue(one);

    const first = await queue.claim();
    expect(first).not.toBeNull();

    // The edit re-queues the same row: pending again, attempts back to zero.
    await queue.enqueue(one);
    const row = await prisma.mediaScanJob.findUniqueOrThrow({
      where: { id: first!.id },
    });
    expect(row.status).toBe('PENDING');
    expect(row.attempts).toBe(0);
    expect(row.claimedAt).toBeNull();

    // Nothing left waiting for the tests after this one.
    const drained = await queue.claim();
    await queue.finish(drained!.id);
  });

  it('a failed claim is retried while attempts remain, then given up on', async () => {
    const one = subject();
    await queue.enqueue(one);

    const job = await queue.claim();
    await queue.fail(job!, 'the classifier answered 503');
    await expect(
      prisma.mediaScanJob.findUniqueOrThrow({ where: { id: job!.id } }),
    ).resolves.toMatchObject({
      status: 'PENDING',
      lastError: 'the classifier answered 503',
    });

    // The last attempt: failing it now gives up, with the content untouched.
    const last = await queue.claim();
    await prisma.mediaScanJob.update({
      where: { id: last!.id },
      data: { attempts: MediaScanQueue.maxAttempts },
    });
    await queue.fail(
      { ...last!, attempts: MediaScanQueue.maxAttempts },
      'down',
    );
    await expect(
      prisma.mediaScanJob.findUniqueOrThrow({ where: { id: last!.id } }),
    ).resolves.toMatchObject({ status: 'FAILED' });
  });

  it('a claim whose worker died is handed out again after the wait', async () => {
    const one = subject();
    await queue.enqueue(one);

    const first = await queue.claim();
    expect(first).not.toBeNull();

    // Nobody will ever finish it: the process died mid-scan. After the
    // stale window the row is work again.
    await prisma.mediaScanJob.update({
      where: { id: first!.id },
      data: {
        claimedAt: new Date(Date.now() - MediaScanQueue.staleAfterMs - 1000),
      },
    });
    const again = await queue.claim();
    expect(again?.id).toBe(first!.id);
    await queue.finish(again!.id);
  });
});
