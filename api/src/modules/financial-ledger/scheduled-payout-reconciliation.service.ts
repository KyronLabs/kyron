import {
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
} from '@nestjs/common';
import {
  CreatorWithdrawalStatus,
  PayoutAttemptStatus,
  PayoutProviderEventOutcome,
} from '@prisma/client';
import { createHash } from 'node:crypto';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import {
  BankPayoutProvider,
  type PayoutStatusLookup,
} from './creator-withdrawals.service';
import { PayoutReconciliationService } from './payout-reconciliation.service';

const POLL_INTERVAL_MS = 10 * 60_000;
const BATCH = 50;
/** The most attempts one run may look up on the provider. */
const MAX_ATTEMPTS_PER_RUN = 200;

interface PolledPayoutAttempt {
  id: string;
  providerCode: string;
  idempotencyKey: string;
  providerTransferRef: string | null;
  withdrawal: { id: string; fiatAmountMinor: bigint; currency: string };
}

/**
 * The poller behind the webhooks. Webhooks can arrive late, out of order or
 * not at all, and a submission can time out with its outcome unknown — or a
 * crash can land between creating an attempt and learning the provider's
 * answer — so every created, submitted or unknown payout attempt is asked
 * about independently:
 * the provider is queried for the payout by id, or by the exact reference
 * the submission carried, and a terminal answer is written as a payout
 * provider event and reconciled through the exact path a webhook takes —
 * the same locking, the same amount and currency validation against the
 * withdrawal snapshot, the same reservation settlement, the same audit
 * trail.
 *
 * The poller never submits, retries or releases anything. A provider that
 * says nothing, a payout still in flight and a payout the provider has
 * never heard of all leave the attempt exactly as it was; only an
 * unambiguous terminal answer from the provider itself can settle a
 * withdrawal here. Event ids are deterministic per payout and outcome, so
 * two runs, or two servers, reconcile a settled payout once.
 *
 * Run every ten minutes while the server is up. Disabled in tests and with
 * PAYOUT_RECONCILIATION_POLLING=off.
 */
@Injectable()
export class ScheduledPayoutReconciliationService
  implements OnApplicationBootstrap, OnModuleDestroy
{
  private readonly log = new Logger(ScheduledPayoutReconciliationService.name);
  private timer: NodeJS.Timeout | null = null;
  private running = false;
  /** The id the next run continues from; null starts from the beginning. */
  private pollingCursor: string | null = null;

  constructor(
    private readonly prisma: PrismaService,
    private readonly bankProvider: BankPayoutProvider,
    private readonly reconciliation: PayoutReconciliationService,
  ) {}

  onApplicationBootstrap(): void {
    if (
      process.env.NODE_ENV === 'test' ||
      process.env.PAYOUT_RECONCILIATION_POLLING === 'off'
    ) {
      return;
    }
    this.timer = setInterval(() => void this.runDue(), POLL_INTERVAL_MS);
    // Never what keeps the process alive.
    this.timer.unref();
  }

  onModuleDestroy(): void {
    if (this.timer) clearInterval(this.timer);
  }

  async runDue(): Promise<{
    polled: number;
    settled: number;
    failed: number;
    notFound: number;
    unavailable: number;
  }> {
    const idle = {
      polled: 0,
      settled: 0,
      failed: 0,
      notFound: 0,
      unavailable: 0,
    };
    if (this.running || !this.bankProvider.isConfigured()) return idle;
    this.running = true;
    try {
      // Selection walks the eligible attempts in id order from where the
      // last run stopped, wrapping around when it reaches the end, so a
      // block of old attempts that stays unresolved cannot permanently
      // starve newer ones out of a bounded window.
      const selected: PolledPayoutAttempt[] = [];
      let cursor = this.pollingCursor;
      while (selected.length < MAX_ATTEMPTS_PER_RUN) {
        const page = await this.prisma.payoutAttempt.findMany({
          where: {
            providerCode: this.bankProvider.providerCode,
            status: {
              in: [
                PayoutAttemptStatus.CREATED,
                PayoutAttemptStatus.SUBMITTED,
                PayoutAttemptStatus.UNKNOWN,
              ],
            },
            withdrawal: { status: CreatorWithdrawalStatus.PROCESSING },
            ...(cursor ? { id: { gt: cursor } } : {}),
          },
          select: {
            id: true,
            providerCode: true,
            idempotencyKey: true,
            providerTransferRef: true,
            withdrawal: {
              select: { id: true, fiatAmountMinor: true, currency: true },
            },
          },
          orderBy: { id: 'asc' },
          take: BATCH,
        });
        if (!page.length) {
          cursor = null;
          break;
        }
        selected.push(...page);
        cursor = page[page.length - 1].id;
      }
      this.pollingCursor = cursor;
      const attempts = selected;
      const counts = { ...idle };
      for (const attempt of attempts) {
        let lookup: PayoutStatusLookup;
        try {
          lookup = await this.bankProvider.fetchPayoutStatus({
            providerCode: attempt.providerCode,
            idempotencyKey: attempt.idempotencyKey,
            providerTransferRef: attempt.providerTransferRef,
          });
        } catch (error) {
          this.log.warn(
            `Payout ${attempt.id} could not be looked up: ${String(error)}`,
          );
          counts.unavailable += 1;
          continue;
        }
        if (lookup.kind === 'UNAVAILABLE') {
          counts.unavailable += 1;
          continue;
        }
        if (lookup.kind === 'NOT_FOUND') {
          // A payout the provider has never heard of is evidence, not
          // permission: nothing is retried or released here.
          counts.notFound += 1;
          this.log.warn(
            `Payout attempt ${attempt.id} (${attempt.idempotencyKey}) has no payout on the provider; the outcome stays unresolved for manual reconciliation.`,
          );
          continue;
        }
        counts.polled += 1;
        if (lookup.status !== 'completed' && lookup.status !== 'failed') {
          continue;
        }
        const result = await this.recordTerminalOutcome(attempt, lookup);
        if (result === 'settled') counts.settled += 1;
        else if (result === 'failed') counts.failed += 1;
      }
      if (
        counts.settled ||
        counts.failed ||
        counts.notFound ||
        counts.unavailable
      ) {
        this.log.log(
          `Polled ${attempts.length} payout attempt(s): ${counts.settled} settled, ${counts.failed} provider-confirmed failed, ${counts.notFound} not found on the provider, ${counts.unavailable} unavailable.`,
        );
      }
      return counts;
    } catch (error) {
      this.log.error(`A scheduled payout poll failed: ${String(error)}`);
      return idle;
    } finally {
      this.running = false;
    }
  }

  /**
   * Writes a terminal provider answer as a payout provider event with a
   * deterministic id, then reconciles it through the webhook path. An event
   * already recorded for this payout and outcome is reused; one recorded
   * with different content is a discrepancy that stops this run rather than
   * something the poller adjudicates.
   */
  private async recordTerminalOutcome(
    attempt: PolledPayoutAttempt,
    lookup: Extract<PayoutStatusLookup, { kind: 'FOUND' }>,
  ): Promise<'settled' | 'failed' | 'skipped'> {
    const succeeded = lookup.status === 'completed';
    // An UNKNOWN attempt records no transfer reference, but reconciliation
    // matches events by reference when one is present, so a recovered
    // payout would never find its attempt. Correlation here is sound: the
    // lookup found this payout by the exact reference the submission
    // carried, and references are unique per provider account. Recording
    // the reference restores exactly what a submission response would have
    // written; if another writer recorded a different one in the meantime,
    // the run stops instead of adjudicating.
    if (attempt.providerTransferRef === null) {
      const claimed = await this.prisma.payoutAttempt.updateMany({
        where: {
          id: attempt.id,
          providerTransferRef: null,
          status: {
            in: [
              PayoutAttemptStatus.CREATED,
              PayoutAttemptStatus.SUBMITTED,
              PayoutAttemptStatus.UNKNOWN,
            ],
          },
        },
        data: { providerTransferRef: lookup.providerTransferRef },
      });
      if (claimed.count !== 1) {
        this.log.error(
          `Payout attempt ${attempt.id} changed while a recovered payout reference was being recorded; manual reconciliation is required.`,
        );
        return 'skipped';
      }
    }
    const providerEventId = `poll:${lookup.providerTransferRef}:${lookup.status}`;
    const payloadHash = createHash('sha256')
      .update(
        JSON.stringify({
          source: 'payout-status-poll',
          payoutId: lookup.providerTransferRef,
          status: lookup.status,
          amountMinor: lookup.amountMinor.toString(),
          currency: lookup.currency,
        }),
      )
      .digest('hex');
    let eventId: string;
    try {
      const created = await this.prisma.payoutProviderEvent.create({
        data: {
          providerCode: this.bankProvider.providerCode,
          providerEventId,
          eventType: succeeded ? 'payout.paid' : 'payout.failed',
          payloadHash,
          outcome: succeeded
            ? PayoutProviderEventOutcome.SUCCEEDED
            : PayoutProviderEventOutcome.FAILED,
          providerTransferRef: lookup.providerTransferRef,
          providerIdempotencyKey: attempt.idempotencyKey,
          amountMinor: lookup.amountMinor,
          currency: lookup.currency,
          providerOccurredAt: lookup.completedAt ?? new Date(),
        },
        select: { id: true },
      });
      eventId = created.id;
    } catch (error) {
      const existing = await this.prisma.payoutProviderEvent.findUnique({
        where: {
          providerCode_providerEventId: {
            providerCode: this.bankProvider.providerCode,
            providerEventId,
          },
        },
        select: { id: true, payloadHash: true },
      });
      if (!existing) throw error;
      if (existing.payloadHash !== payloadHash) {
        this.log.error(
          `The provider now reports payout ${lookup.providerTransferRef} differently than the recorded poll evidence; manual reconciliation is required.`,
        );
        return 'skipped';
      }
      eventId = existing.id;
    }
    try {
      const outcome = await this.reconciliation.reconcile(eventId);
      if (outcome.status === 'PAID') return 'settled';
      if (outcome.status === 'FAILED') return 'failed';
      return 'skipped';
    } catch (error) {
      this.log.error(
        `Poll evidence for payout ${lookup.providerTransferRef} does not reconcile against the withdrawal snapshot: ${String(error)}`,
      );
      return 'skipped';
    }
  }
}
