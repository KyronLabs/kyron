import { Injectable, Logger } from '@nestjs/common';
import {
  MediaJobStatus,
  MediaScanJob,
  Prisma,
  ReportTarget,
} from '@prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';

/**
 * The posts and comments the scan stage still owes a look.
 *
 * The re-encode queue's reasons are this queue's: the work waits on somebody
 * else's service, so it is a table claimed with `FOR UPDATE SKIP LOCKED` and
 * retried a bounded number of times, not a promise in memory. One row per
 * subject -- a post edited inside its window re-queues the same row, and the
 * newest look is the one that counts.
 */
@Injectable()
export class MediaScanQueue {
  private readonly logger = new Logger(MediaScanQueue.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * How many times a scan is picked up before it is given up on.
   *
   * The same number as the re-encode queue, for the same reason: the
   * failures worth retrying are the transient ones, and a subject whose
   * vendor refuses it every time would otherwise be retried forever.
   */
  static readonly maxAttempts = 3;

  /** How long a claim is trusted before the job is considered abandoned. */
  static readonly staleAfterMs = 10 * 60_000;

  /**
   * Records that a stored post or comment is owed a look.
   *
   * Never throws into the caller: the words are already posted and the
   * pictures already stored, and failing the request now would tell somebody
   * their post did not happen when it did.
   */
  async enqueue(job: {
    target: ReportTarget;
    targetId: string;
    userId: string;
  }): Promise<void> {
    try {
      await this.prisma.mediaScanJob.upsert({
        where: {
          target_targetId: { target: job.target, targetId: job.targetId },
        },
        create: job,
        update: {
          status: MediaJobStatus.PENDING,
          attempts: 0,
          lastError: null,
          claimedAt: null,
        },
      });
    } catch (error) {
      this.logger.error(
        `A ${job.target.toLowerCase()} went up but could not be queued for ` +
          `scanning: ${String(error)}`,
      );
    }
  }

  /**
   * Takes the oldest job nobody else holds, or null when there is none.
   *
   * One statement, so claiming cannot race -- the same claim the re-encode
   * queue makes, over this table.
   */
  async claim(): Promise<MediaScanJob | null> {
    const staleSeconds = Math.round(MediaScanQueue.staleAfterMs / 1000);

    const claimed = await this.prisma.$queryRaw<MediaScanJob[]>(Prisma.sql`
      UPDATE "MediaScanJob"
      SET status = 'RUNNING',
          "claimedAt" = now(),
          attempts = attempts + 1,
          "updatedAt" = now()
      WHERE id = (
        SELECT id FROM "MediaScanJob"
        WHERE status = 'PENDING'
           OR (
             status = 'RUNNING'
             AND "claimedAt" < now() - make_interval(secs => ${staleSeconds})
           )
        ORDER BY "createdAt"
        LIMIT 1
        FOR UPDATE SKIP LOCKED
      )
      RETURNING *
    `);

    return claimed[0] ?? null;
  }

  /** It was looked at, and nothing in it needed acting on. */
  async finish(id: string): Promise<void> {
    await this.prisma.mediaScanJob.update({
      where: { id },
      data: { status: MediaJobStatus.DONE, lastError: null },
    });
  }

  /**
   * The attempt failed. Back to PENDING while attempts remain, FAILED after.
   *
   * A FAILED scan is not a hidden violation -- the content stays exactly as
   * it was, and the reports and the hash list still catch what this missed.
   * What is lost is the machine's second opinion, and this row is what says
   * so out loud.
   */
  async fail(job: MediaScanJob, error: string): Promise<void> {
    const spent = job.attempts >= MediaScanQueue.maxAttempts;
    await this.prisma.mediaScanJob.update({
      where: { id: job.id },
      data: {
        status: spent ? MediaJobStatus.FAILED : MediaJobStatus.PENDING,
        claimedAt: null,
        lastError: error.slice(0, 500),
      },
    });

    if (spent) {
      this.logger.error(
        `Gave up scanning ${job.target} ${job.targetId} after ` +
          `${job.attempts} attempts: ${error}`,
      );
    } else {
      this.logger.warn(
        `Scan of ${job.target} ${job.targetId} failed, will retry: ${error}`,
      );
    }
  }

  /** How many scans are waiting, and how many were given up on. */
  async depth(): Promise<{ pending: number; failed: number }> {
    const [pending, failed] = await Promise.all([
      this.prisma.mediaScanJob.count({
        where: {
          status: { in: [MediaJobStatus.PENDING, MediaJobStatus.RUNNING] },
        },
      }),
      this.prisma.mediaScanJob.count({
        where: { status: MediaJobStatus.FAILED },
      }),
    ]);
    return { pending, failed };
  }
}
