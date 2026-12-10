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
 *
 * CI runs every db spec against one shared Postgres, and the feed specs
 * running alongside really enqueue their own posts and comments -- so a bare
 * `claim()` here can hand back a stranger's row. Every read of the queue
 * therefore drains through `claimOurs`, which finishes foreign rows and
 * keeps going until the subject under test comes out.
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

  async function claimOurs(targetId: string) {
    for (let i = 0; i < 50; i++) {
      const job = await queue.claim();
      if (!job) return null;
      if (job.targetId === targetId) return job;
      // A feed spec running alongside enqueued real rows; let them go.
      await queue.finish(job.id);
    }
    throw new Error('the queue never handed out the subject under test');
  }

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

    const claimed = await claimOurs(one.targetId);
    expect(claimed).toMatchObject({
      target: one.target,
      targetId: one.targetId,
      status: 'RUNNING',
      attempts: 1,
    });

    // Claimed by this worker: the row stays RUNNING until it is finished,
    // so nobody takes it again before the stale window passes.
    const row = await prisma.mediaScanJob.findUniqueOrThrow({
      where: { id: claimed!.id },
    });
    expect(row.status).toBe('RUNNING');

    await queue.finish(claimed!.id);
    await expect(
      prisma.mediaScanJob.findUnique({ where: { id: claimed!.id } }),
    ).resolves.toMatchObject({ status: 'DONE' });
  });

  it('the same subject re-queued is the same row, owed a fresh look', async () => {
    const one = subject();
    await queue.enqueue(one);

    const first = await claimOurs(one.targetId);
    expect(first).not.toBeNull();

    // The edit re-queues the same row: pending again, attempts back to zero.
    await queue.enqueue(one);
    const row = await prisma.mediaScanJob.findUniqueOrThrow({
      where: { id: first!.id },
    });
    expect(row.status).toBe('PENDING');
    expect(row.attempts).toBe(0);
    expect(row.claimedAt).toBeNull();

    // Nothing left of this test's own work for the next one.
    const drained = await claimOurs(one.targetId);
    await queue.finish(drained!.id);
  });

  it('a failed claim is retried while attempts remain, then given up on', async () => {
    const one = subject();
    await queue.enqueue(one);

    const job = await claimOurs(one.targetId);
    await queue.fail(job!, 'the classifier answered 503');
    await expect(
      prisma.mediaScanJob.findUniqueOrThrow({ where: { id: job!.id } }),
    ).resolves.toMatchObject({
      status: 'PENDING',
      lastError: 'the classifier answered 503',
    });

    // The last attempt: failing it now gives up, with the content untouched.
    const last = await claimOurs(one.targetId);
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

    const first = await claimOurs(one.targetId);
    expect(first).not.toBeNull();

    // Nobody will ever finish it: the process died mid-scan. After the
    // stale window the row is work again.
    await prisma.mediaScanJob.update({
      where: { id: first!.id },
      data: {
        claimedAt: new Date(Date.now() - MediaScanQueue.staleAfterMs - 1000),
      },
    });
    const again = await claimOurs(one.targetId);
    expect(again?.id).toBe(first!.id);
    await queue.finish(again!.id);
  });
});
