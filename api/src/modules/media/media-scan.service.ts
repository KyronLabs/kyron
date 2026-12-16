import { Injectable, Logger } from '@nestjs/common';
import { ReportReason } from '@prisma/client';

/**
 * What a classifier answers about one thing.
 */
export interface ScanVerdict {
  /** Whether the classifier flagged it at all. */
  flag: boolean;
  /** How sure, 0 to 1. The thresholds below turn this into an action. */
  confidence: number;
  /** What it thinks it is, in the vendor's own word: "sexual", "violence". */
  category: string;
}

/**
 * The machine's second look at what is stored: what the hash list cannot
 * know, because it is not on anybody's list yet.
 *
 * Two vendors, the same plain contract as the hash list: the bytes (or the
 * words) go up as a POST, and a JSON `{ flag, confidence, category }` comes
 * back. Confident enough, on a rule a machine may judge, the content comes
 * down; flagged but short of that, it is held for a person; flagged but
 * short of the hold, a post loses reach and stays up; below that, nothing
 * happens to it at all. See docs/MODERATION_AUTOMATION.md, Phases 2 and 3.
 *
 * Nothing here is configured by default: with no address in the environment
 * the stage is a queue that always answers "nothing found", and the boot log
 * says so. A classifier that is down holds nobody up -- the job is retried a
 * bounded number of times, and after that the content stays up, logged.
 */
@Injectable()
export class MediaScanService {
  private readonly logger = new Logger(MediaScanService.name);

  /** The image classifier, from the environment. */
  private readonly imageUrl: string | undefined;
  private readonly imageKey: string | undefined;

  /** The text classifier, from the environment. */
  private readonly textUrl: string | undefined;
  private readonly textKey: string | undefined;

  /** From this much confidence, a machine-judgeable rule acts. */
  static readonly removeAt = Number(process.env.MEDIA_SCAN_REMOVE_AT || 0.95);

  /** From this much confidence, held for a person. Below it, nothing. */
  static readonly holdAt = Number(process.env.MEDIA_SCAN_HOLD_AT || 0.6);

  /**
   * From this much confidence, but still under [holdAt], the post stays up
   * and loses reach. Below it, nothing. Only a post is demoted: a comment
   * is not ranked, so there is no reach to lose.
   */
  static readonly demoteAt = Number(process.env.MEDIA_SCAN_DEMOTE_AT || 0.3);

  /** How long a classifier may take before the job retries. */
  static readonly timeoutMs = 15_000;

  /** The rules a machine may judge, and what each vendor word maps to. */
  private static readonly RULES: Record<string, ReportReason> = {
    sexual: ReportReason.SEXUAL_CONTENT,
    nudity: ReportReason.SEXUAL_CONTENT,
    porn: ReportReason.SEXUAL_CONTENT,
    violence: ReportReason.VIOLENCE,
    gore: ReportReason.VIOLENCE,
    weapon: ReportReason.VIOLENCE,
    hate: ReportReason.HATE,
  };

  constructor() {
    this.imageUrl = process.env.MEDIA_SCAN_URL || undefined;
    this.imageKey = process.env.MEDIA_SCAN_KEY || undefined;
    this.textUrl = process.env.TEXT_SCAN_URL || undefined;
    this.textKey = process.env.TEXT_SCAN_KEY || undefined;
    if (this.imageUrl) {
      this.logger.log(
        `stored media is classified against ${this.imageUrl}` +
          (this.imageKey ? '' : ' (no key set)'),
      );
    }
    if (this.textUrl) {
      this.logger.log(
        `written posts are classified against ${this.textUrl}` +
          (this.textKey ? '' : ' (no key set)'),
      );
    }
    if (!this.imageUrl && !this.textUrl) {
      this.logger.log(
        'no classifiers are configured (MEDIA_SCAN_URL, TEXT_SCAN_URL), ' +
          'so stored media and written posts are not classified',
      );
    }
  }

  /** Whether there is an image classifier to ask. */
  get imageAvailable(): boolean {
    return this.imageUrl !== undefined;
  }

  /** Whether there is a text classifier to ask. */
  get textAvailable(): boolean {
    return this.textUrl !== undefined;
  }

  /** Which rule a vendor's word maps to, or null when none does. */
  static ruleFor(category: string): ReportReason | null {
    return MediaScanService.RULES[category.toLowerCase()] ?? null;
  }

  /**
   * Asks the image classifier about one picture or keyframe.
   *
   * Null when there is nobody to ask or nobody answered: the caller treats
   * that as "nothing found", and the queue's retries are what make a
   * transient failure a retry rather than a pass.
   */
  async checkImage(bytes: Buffer): Promise<ScanVerdict | null> {
    return this.ask(this.imageUrl, this.imageKey, bytes, undefined);
  }

  /** Asks the text classifier about written words. */
  async checkText(text: string): Promise<ScanVerdict | null> {
    if (!text.trim()) return null;
    return this.ask(
      this.textUrl,
      this.textKey,
      Buffer.from(text, 'utf8'),
      'text/plain',
    );
  }

  private async ask(
    url: string | undefined,
    key: string | undefined,
    body: Buffer,
    contentType: string | undefined,
  ): Promise<ScanVerdict | null> {
    if (!url) return null;

    let answer: unknown;
    try {
      const response = await fetch(url, {
        method: 'POST',
        headers: {
          'content-type': contentType ?? 'application/octet-stream',
          ...(key ? { authorization: `Bearer ${key}` } : {}),
        },
        body: new Uint8Array(body),
        signal: AbortSignal.timeout(MediaScanService.timeoutMs),
      });
      if (!response.ok) {
        throw new Error(`the classifier answered ${response.status}`);
      }
      answer = await response.json();
    } catch (error) {
      // Thrown, not answered: the caller's queue retries, and after its
      // last attempt the content stays up, logged. A classifier that is
      // down must not take the feed down with it.
      throw new Error(`the classifier could not be asked: ${String(error)}`);
    }

    const verdict = answer as
      | { flag?: unknown; confidence?: unknown; category?: unknown }
      | undefined;
    return {
      flag: verdict?.flag === true,
      confidence:
        typeof verdict?.confidence === 'number' ? verdict.confidence : 0,
      category: typeof verdict?.category === 'string' ? verdict.category : '',
    };
  }
}
