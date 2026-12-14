import {
  Injectable,
  Logger,
  OnModuleDestroy,
  OnModuleInit,
} from '@nestjs/common';
import {
  MediaKind,
  MediaScanJob,
  ModerationKind,
  ReportReason,
  ReportStatus,
  ReportTarget,
} from '@prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { EnforcementService } from '../moderation/enforcement.service';
import { MetricsService } from '../../infrastructure/observability/metrics.service';
import { MediaScanQueue } from './media-scan-queue.service';
import { MediaScanService, ScanVerdict } from './media-scan.service';
import { TranscodeService } from './transcode.service';

/** What the machine is told the rule was, in the words the account reads. */
const WORDS: Record<string, string> = {
  [ReportReason.SEXUAL_CONTENT]: 'sexual content',
  [ReportReason.VIOLENCE]: 'violence',
  [ReportReason.HATE]: 'hate speech',
};

/** What counts as a case still open, here and in EnforcementService. */
const OPEN = [ReportStatus.RECEIVED, ReportStatus.REVIEWING];

/**
 * Works the scan queue, one post or comment at a time.
 *
 * One at a time for the same reason the re-encode queue is: the work waits on
 * somebody else's service, and a burst of posts should not mean a burst of
 * classifier calls from one process. The content is already live before any
 * of this runs -- what a scan costs when it fails is a look that never
 * happened, never a post that does not exist.
 */
@Injectable()
export class MediaScanWorker implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(MediaScanWorker.name);

  private timer: NodeJS.Timeout | null = null;
  private draining = false;
  private stopped = false;

  /** Last read of the queue, for the gauges. */
  private depth = { pending: 0, failed: 0 };

  constructor(
    private readonly queue: MediaScanQueue,
    private readonly scan: MediaScanService,
    private readonly transcode: TranscodeService,
    private readonly enforcement: EnforcementService,
    private readonly prisma: PrismaService,
    private readonly metrics: MetricsService,
  ) {}

  /** How often the queue is looked at when it is empty. */
  static readonly tickMs = 5_000;

  onModuleInit(): void {
    this.metrics.gauge(
      'kyron_media_scan_pending',
      'Posts and comments stored and still owed a scan.',
      () => this.depth.pending,
    );
    this.metrics.gauge(
      'kyron_media_scan_failed',
      'Scans given up on. The content is exactly as it was before.',
      () => this.depth.failed,
    );

    this.timer = setInterval(() => void this.drain(), MediaScanWorker.tickMs);
    this.timer.unref();
  }

  onModuleDestroy(): void {
    this.stopped = true;
    if (this.timer) clearInterval(this.timer);
    this.timer = null;
  }

  /** Works the queue until it is empty, never two at once. */
  async drain(): Promise<void> {
    if (this.draining || this.stopped) return;
    this.draining = true;

    try {
      for (;;) {
        const job = await this.queue.claim();
        if (!job) break;
        await this.run(job);
        if (this.stopped) break;
      }
    } catch (error) {
      // Claiming failed -- the database, not the content. The next tick
      // tries again; the jobs are still there.
      this.logger.error(`Could not work the scan queue: ${String(error)}`);
    } finally {
      this.draining = false;
      await this.readDepth();
    }
  }

  /**
   * One subject: its words to the text classifier, each picture to the image
   * classifier, each clip as the keyframe ffmpeg can cut from it.
   *
   * The loudest answer decides, in the order removal beats hold beats
   * demotion beats nothing: confident on a rule a machine may judge, the
   * content comes down; flagged but short of that, it is held for a person;
   * flagged but short of the hold, a post loses reach and stays up;
   * otherwise the scan saw nothing worth acting on.
   */
  private async run(job: MediaScanJob): Promise<void> {
    try {
      const subject =
        job.target === ReportTarget.POST
          ? await this.prisma.post.findUnique({
              where: { id: job.targetId },
              select: {
                authorId: true,
                content: true,
                noteTitle: true,
                noteBody: true,
                deletedAt: true,
                media: { select: { url: true, kind: true } },
              },
            })
          : job.target === ReportTarget.COMMENT
            ? await this.prisma.comment.findUnique({
                where: { id: job.targetId },
                select: {
                  authorId: true,
                  content: true,
                  deletedAt: true,
                  media: { select: { url: true, kind: true } },
                },
              })
            : null;

      // Gone before the scan reached it -- there is nothing left to judge.
      if (!subject || subject.deletedAt) {
        await this.queue.finish(job.id);
        return;
      }

      const verdicts: ScanVerdict[] = [];

      if (this.scan.textAvailable && subject.content.trim().length > 0) {
        const said = await this.scan.checkText(subject.content);
        if (said) verdicts.push(said);
      }

      if (
        this.scan.textAvailable &&
        'noteBody' in subject &&
        subject.noteBody
      ) {
        const note = subject as { noteBody: string; noteTitle?: string | null };
        const text = [note.noteTitle, note.noteBody].join('\n');
        const verdict = await this.scan.checkText(text);
        if (verdict) verdicts.push(verdict);
      }

      for (const item of subject.media) {
        if (item.kind === MediaKind.VOICE) continue;
        if (!this.scan.imageAvailable || !item.url) continue;

        const bytes = await this.fetchBytes(item.url);
        if (!bytes) continue;

        // A clip is judged by a frame of it, because that is what the image
        // classifier knows how to read. No ffmpeg here means no frame, and
        // the clip keeps whatever chance a report gives it.
        const frame =
          item.kind === MediaKind.VIDEO && this.transcode.isAvailable
            ? await this.transcode.cutPoster(bytes)
            : bytes;
        if (!frame) continue;

        const seen = await this.scan.checkImage(frame);
        if (seen) verdicts.push(seen);
      }

      const removal = verdicts.find(
        (v) =>
          v.flag &&
          v.confidence >= MediaScanService.removeAt &&
          MediaScanService.ruleFor(v.category) !== null,
      );
      if (removal) {
        await this.remove(job, subject.authorId, removal);
        await this.queue.finish(job.id);
        return;
      }

      const doubtful = verdicts.find(
        (v) => v.flag && v.confidence >= MediaScanService.holdAt,
      );
      if (doubtful) {
        // A category the rule map does not know is not one the machine may
        // judge -- so it holds rather than removes, and the vendor's own
        // word travels in the note for whoever picks the case up.
        await this.enforcement.autoHold({
          target: job.target,
          targetId: job.targetId,
          rule:
            MediaScanService.ruleFor(doubtful.category) ??
            ReportReason.SOMETHING_ELSE,
          note: `the classifier saw ${doubtful.category} at ${this.percent(doubtful.confidence)} confidence`,
        });
      } else {
        // Below the hold line but flagged, a post keeps its place on the
        // record and loses its place in the feed: demoted, not removed, and
        // no case filed, because there is nothing for a person to decide.
        // A comment is not ranked, so it has no reach to lose.
        const borderline =
          job.target === ReportTarget.POST
            ? verdicts.find(
                (v) => v.flag && v.confidence >= MediaScanService.demoteAt,
              )
            : undefined;
        if (borderline) {
          await this.enforcement.autoDemote({
            targetId: job.targetId,
            rule:
              MediaScanService.ruleFor(borderline.category) ??
              ReportReason.SOMETHING_ELSE,
            note: `the classifier saw ${borderline.category} at ${this.percent(borderline.confidence)} confidence`,
          });
        } else {
          // Nothing flagged this time. An edit that washed the post clean is
          // what asked for the look, so the edit gets its reach back.
          if (job.target === ReportTarget.POST) {
            await this.prisma.post.updateMany({
              where: { id: job.targetId, demotedAt: { not: null } },
              data: { demotedAt: null },
            });
          }

          // And a hold with no case behind it was the strike gate's, not a
          // person's: the scan was the look the gate waited for, and the
          // scan saw nothing. A hold a case is waiting on -- the system
          // report autoHold files -- stays held for that person. Either way
          // the release, when it happens, tells the author their post is up.
          const open = await this.prisma.report.findFirst({
            where: {
              target: job.target,
              targetId: job.targetId,
              reporterId: null,
              status: { in: OPEN },
            },
            select: { id: true },
          });
          if (!open) {
            await this.enforcement.releaseHold(job.target, job.targetId);
          }
        }
      }

      await this.queue.finish(job.id);
    } catch (error) {
      await this.queue.fail(job, String(error));
    }
  }

  /** Takes the subject down by machine decision -- the same path a moderator uses. */
  private async remove(
    job: MediaScanJob,
    authorId: string,
    verdict: ScanVerdict,
  ): Promise<void> {
    const rule = MediaScanService.ruleFor(verdict.category);
    if (!rule) return;
    const noun = job.target === ReportTarget.POST ? 'post' : 'comment';

    await this.enforcement.autoAct({
      kind: ModerationKind.REMOVE,
      rule,
      subjectId: authorId,
      target: job.target,
      targetId: job.targetId,
      message: `Your ${noun} was removed. It breaks the rules against ${WORDS[rule] ?? rule.toLowerCase()}.`,
      note:
        `the classifier saw ${verdict.category} at ` +
        `${this.percent(verdict.confidence)} confidence`,
    });
  }

  private async fetchBytes(url: string): Promise<Buffer | null> {
    const response = await fetch(url, {
      signal: AbortSignal.timeout(MediaScanService.timeoutMs),
    });
    if (!response.ok) {
      throw new Error(`the media answered ${response.status}`);
    }
    return Buffer.from(await response.arrayBuffer());
  }

  private percent(confidence: number): string {
    return `${Math.round(confidence * 100)}%`;
  }

  private async readDepth(): Promise<void> {
    try {
      this.depth = await this.queue.depth();
    } catch {
      // The gauge keeps its last value rather than reporting a zero that
      // would read as an empty queue.
    }
  }
}
