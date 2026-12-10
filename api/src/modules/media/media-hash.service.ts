import { Injectable, Logger } from '@nestjs/common';
import { ModerationKind, ReportReason } from '@prisma/client';

import { restrictedError, Restriction } from '../../common/guards/standing';
import { EnforcementService } from '../moderation/enforcement.service';

/**
 * What a hash list answers about one upload.
 */
export interface HashVerdict {
  /** True when the bytes match something the list knows. */
  match: boolean;
  /** What the list said about it, for the case record. Null on no match. */
  detail: string | null;
}

/**
 * A shared database of known-bad media, checked on every public upload.
 *
 * The vendors of record -- Thorn Safer, PhotoDNA Cloud -- hold the NCMEC and
 * IWF hash lists behind an HTTP API that takes the file and answers whether
 * it is on one. This service speaks the plain shape of that: the bytes go up
 * as the body of a POST to a configured address, and a JSON body with a true
 * `match` field comes back. Anything more particular is an adapter away, and
 * the rest of this codebase only ever sees [HashVerdict].
 *
 * Deliberately not wired to the direct-message paths: those are end-to-end
 * encrypted and the server holds nothing readable, which is the point of
 * them. See docs/MODERATION_AUTOMATION.md, Phase 1.
 */
@Injectable()
export class MediaHashService {
  private readonly logger = new Logger(MediaHashService.name);

  /** The address of the list, from the environment. */
  private readonly url: string | undefined;

  /** The key it answers to, from the environment. Never logged. */
  private readonly key: string | undefined;

  /** How long the list may take to answer before the upload goes on. */
  static readonly timeoutMs = 10_000;

  constructor(private readonly enforcement: EnforcementService) {
    this.url = process.env.CSAM_HASH_URL || undefined;
    this.key = process.env.CSAM_HASH_KEY || undefined;
    if (this.url && !this.key) {
      this.logger.warn(
        'CSAM_HASH_URL is set without CSAM_HASH_KEY, so uploads are not ' +
          'matched against a shared hash list.',
      );
      this.url = undefined;
    }
    if (this.url) {
      // The address, never the key.
      this.logger.log(
        `uploads are matched against the shared hash list at ${this.url}`,
      );
    } else if (!process.env.CSAM_HASH_URL) {
      this.logger.log(
        'no shared hash list is configured (CSAM_HASH_URL), so uploads ' +
          'are not matched against one',
      );
    }
  }

  /** Whether there is a list to check against at all. */
  get available(): boolean {
    return this.url !== undefined;
  }

  /**
   * Asks the list about one upload.
   *
   * No list configured, or one that cannot be reached: the upload goes on,
   * logged. The list being down must not take every upload on Kyron down
   * with it -- the queue and the reports still catch what this misses.
   */
  async check(buffer: Buffer): Promise<HashVerdict> {
    if (!this.url || buffer.length === 0) {
      return { match: false, detail: null };
    }

    let answer: unknown;
    try {
      const response = await fetch(this.url, {
        method: 'POST',
        headers: {
          'content-type': 'application/octet-stream',
          ...(this.key ? { authorization: `Bearer ${this.key}` } : {}),
        },
        body: new Uint8Array(buffer),
        signal: AbortSignal.timeout(MediaHashService.timeoutMs),
      });
      if (!response.ok) {
        this.logger.warn(
          `the hash list answered ${response.status}; the upload went on unchecked`,
        );
        return { match: false, detail: null };
      }
      answer = await response.json().catch(() => undefined);
    } catch (error) {
      this.logger.warn(
        `the hash list could not be reached: ${String(error)}; ` +
          'the upload went on unchecked',
      );
      return { match: false, detail: null };
    }

    const body = answer as
      | { match?: unknown; matches?: unknown; detail?: unknown; list?: unknown }
      | undefined;
    const matched = body?.match === true || body?.matches === true;
    if (!matched) {
      return { match: false, detail: null };
    }
    const said = [body?.list, body?.detail]
      .filter((v): v is string => typeof v === 'string' && v.length > 0)
      .join(': ');
    return { match: true, detail: said || 'the hash list matched' };
  }

  /**
   * The machine's look at public media before any of it is stored: the bytes
   * go to the list, and a match refuses the upload, bans the account and
   * opens an urgent case, all without a person. docs/MODERATION_AUTOMATION.md,
   * Phase 1.
   *
   * Community chat media and view-once attachments are deliberately not
   * screened, and direct messages cannot be: the server holds nothing
   * readable of those.
   */
  async screen(userId: string, buffer: Buffer): Promise<void> {
    const verdict = await this.check(buffer);
    if (!verdict.match) return;
    try {
      await this.enforcement.autoAct({
        subjectId: userId,
        kind: ModerationKind.BAN,
        rule: ReportReason.CHILD_SAFETY,
        message:
          'Media you uploaded matched known child sexual abuse material. ' +
          'The upload was not stored, and the account is banned.',
        note:
          `Machine decision, no human reviewed it. The hash list matched: ` +
          `${verdict.detail ?? 'no detail given'}. The media was refused ` +
          'and never stored, so there is nothing to look at here.',
      });
    } catch (error) {
      // The refusal does not depend on the case being written: the media is
      // not stored either way, and a failed record is a bug to fix, not a
      // reason to hold matched material.
      this.logger.error(
        `a hash match by ${userId} could not be recorded: ${String(error)}`,
      );
    }
    throw restrictedError({
      status: 'BANNED',
      until: null,
    } satisfies Restriction);
  }
}
