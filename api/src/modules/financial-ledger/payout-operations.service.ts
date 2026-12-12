import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import {
  CreatorEarningReservationStatus,
  CreatorWithdrawalStatus,
  PayoutAttemptStatus,
  PayoutProviderEventOutcome,
  Prisma,
} from '@prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { DeliveryService } from '../push/delivery.service';
import { PayoutReconciliationService } from './payout-reconciliation.service';

const MAX_REPORT_LIMIT = 500;
const MAX_STALE_MINUTES = 10_080;

export const PAYOUT_MANUAL_REVIEW_REASON_CODES = [
  'STALE_CREATED_ATTEMPT',
  'STALE_SUBMITTED_ATTEMPT',
  'UNKNOWN_PROVIDER_OUTCOME',
  'MISSING_TRANSFER_REFERENCE',
  'CONFLICTING_PROVIDER_EVIDENCE',
  'OTHER',
] as const;

export const PAYOUT_MANUAL_REVIEW_RESOLUTION_CODES = [
  'EVIDENCE_ATTACHED_FOR_RECONCILIATION',
  'NO_PROVIDER_TRANSFER_FOUND',
  'ESCALATED_TO_PROVIDER',
  'NO_ACTION_REQUIRED',
] as const;

/**
 * Why a settled payout is being reversed. Bachs documents no reversal event
 * or status — its lifecycle ends at completed or failed — so a reversal is
 * recorded by Kyron's own operations team from off-provider evidence, such
 * as funds arriving back in the treasury account.
 */
export const PAYOUT_REVERSAL_REASON_CODES = [
  'FUNDS_RETURNED_TO_TREASURY',
  'PROVIDER_CLAWBACK',
  'FRAUD_RECOVERY',
  'OTHER',
] as const;

export type PayoutReversalReasonCode =
  (typeof PAYOUT_REVERSAL_REASON_CODES)[number];

function metadataString(
  metadata: Prisma.JsonValue,
  key: string,
): string | null {
  if (
    metadata === null ||
    Array.isArray(metadata) ||
    typeof metadata !== 'object'
  ) {
    return null;
  }
  const value = metadata[key];
  return typeof value === 'string' ? value : null;
}

export type PayoutManualReviewReasonCode =
  (typeof PAYOUT_MANUAL_REVIEW_REASON_CODES)[number];

export type PayoutManualReviewResolutionCode =
  (typeof PAYOUT_MANUAL_REVIEW_RESOLUTION_CODES)[number];

export interface PayoutOperationalReportInput {
  staleAfterMinutes?: number;
  limit?: number;
}

export interface PayoutOperationalReport {
  generatedAt: Date;
  staleAfterMinutes: number;
  staleBefore: Date;
  staleAttemptCount: number;
  staleAttempts: Array<{
    id: string;
    status: PayoutAttemptStatus;
    providerCode: string;
    providerTransferRef: string | null;
    providerErrorCode: string | null;
    createdAt: Date;
    submittedAt: Date | null;
    ageMinutes: number;
    withdrawal: {
      id: string;
      status: CreatorWithdrawalStatus;
      currency: string;
      fiatAmountMinor: string;
    };
  }>;
  unresolvedProviderEventCount: number;
  unmatchedTerminalProviderEventCount: number;
  unresolvedProviderEvents: Array<{
    id: string;
    providerCode: string;
    providerEventId: string;
    withdrawalId: string | null;
    eventType: string;
    outcome: PayoutProviderEventOutcome | null;
    providerTransferRef: string | null;
    providerIdempotencyKey: string | null;
    receivedAt: Date;
    providerOccurredAt: Date | null;
    processingError: string | null;
  }>;
  recentManualReviews: Array<{
    payoutAttemptId: string;
    requestId: string;
    reasonCode: string;
    requestedAt: Date;
    resolved: boolean;
    resolvedAt: Date | null;
    resolutionCode: string | null;
  }>;
}

export interface TreasuryCurrencyRow {
  currency: string;
  withdrawalCount: number;
  fiatAmountMinor: string;
  coinAmount: number;
}

export interface TreasuryOverview {
  generatedAt: Date;
  /** Withdrawals whose earnings are still reserved: the fiat Kyron owes. */
  fundingRequired: TreasuryCurrencyRow[];
  /** The slice of that liability already with the payout provider. */
  inFlight: TreasuryCurrencyRow[];
  /** Paid payouts, for context only: no longer owed. */
  settled: TreasuryCurrencyRow[];
  /** Coins held by ACTIVE reservations, whatever their withdrawal's state. */
  activeReservations: { count: number; coinAmount: number };
  /** True when reserved coins exactly cover the outstanding withdrawals. */
  reservationsReconcile: boolean;
}

@Injectable()
export class PayoutOperationsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly reconciliation: PayoutReconciliationService,
    // Optional so a spec that builds this by hand need not supply it; with
    // none, a reversed payout is on the notifications list the next time it
    // loads, and not told to a socket that moment.
    @Optional() private readonly delivery?: DeliveryService,
  ) {}

  /**
   * Read-only operational snapshot. Stale attempts and events are reported,
   * never mutated or retried by this method.
   */
  async getOperationalReport(
    input: PayoutOperationalReportInput = {},
  ): Promise<PayoutOperationalReport> {
    const staleAfterMinutes = input.staleAfterMinutes ?? 60;
    const limit = input.limit ?? 100;
    if (
      !Number.isSafeInteger(staleAfterMinutes) ||
      staleAfterMinutes < 1 ||
      staleAfterMinutes > MAX_STALE_MINUTES
    ) {
      throw new BadRequestException(
        'staleAfterMinutes must be between 1 and 10080.',
      );
    }
    if (!Number.isSafeInteger(limit) || limit < 1 || limit > MAX_REPORT_LIMIT) {
      throw new BadRequestException('limit must be between 1 and 500.');
    }

    const generatedAt = new Date();
    const staleBefore = new Date(
      generatedAt.getTime() - staleAfterMinutes * 60_000,
    );
    const staleAttemptWhere = {
      status: {
        in: [
          PayoutAttemptStatus.CREATED,
          PayoutAttemptStatus.SUBMITTED,
          PayoutAttemptStatus.UNKNOWN,
        ],
      },
      OR: [
        { submittedAt: { lte: staleBefore } },
        { submittedAt: null, createdAt: { lte: staleBefore } },
      ],
    };
    const unresolvedEventWhere = {
      processedAt: null,
      receivedAt: { lte: staleBefore },
    };

    const [
      staleAttempts,
      staleAttemptCount,
      unresolvedProviderEvents,
      unresolvedProviderEventCount,
      unmatchedTerminalProviderEventCount,
      reviewRequests,
    ] = await Promise.all([
      this.prisma.payoutAttempt.findMany({
        where: staleAttemptWhere,
        select: {
          id: true,
          status: true,
          providerCode: true,
          providerTransferRef: true,
          providerErrorCode: true,
          createdAt: true,
          submittedAt: true,
          withdrawal: {
            select: {
              id: true,
              status: true,
              currency: true,
              fiatAmountMinor: true,
            },
          },
        },
        orderBy: { createdAt: 'asc' },
        take: limit,
      }),
      this.prisma.payoutAttempt.count({ where: staleAttemptWhere }),
      this.prisma.payoutProviderEvent.findMany({
        where: unresolvedEventWhere,
        select: {
          id: true,
          providerCode: true,
          providerEventId: true,
          withdrawalId: true,
          eventType: true,
          outcome: true,
          providerTransferRef: true,
          providerIdempotencyKey: true,
          receivedAt: true,
          providerOccurredAt: true,
          processingError: true,
        },
        orderBy: { receivedAt: 'asc' },
        take: limit,
      }),
      this.prisma.payoutProviderEvent.count({
        where: unresolvedEventWhere,
      }),
      this.prisma.payoutProviderEvent.count({
        where: {
          ...unresolvedEventWhere,
          withdrawalId: null,
          outcome: {
            in: [
              PayoutProviderEventOutcome.SUCCEEDED,
              PayoutProviderEventOutcome.FAILED,
            ],
          },
        },
      }),
      this.prisma.financialAuditEvent.findMany({
        where: {
          eventType: 'CREATOR_PAYOUT_MANUAL_REVIEW_REQUESTED',
          subjectType: 'PAYOUT_ATTEMPT',
        },
        select: {
          subjectId: true,
          requestId: true,
          metadata: true,
          createdAt: true,
        },
        orderBy: { createdAt: 'desc' },
        take: limit,
      }),
    ]);

    const validReviewRequests = reviewRequests.filter(
      (
        review,
      ): review is typeof review & {
        subjectId: string;
        requestId: string;
      } => Boolean(review.subjectId && review.requestId),
    );
    const resolutions =
      validReviewRequests.length > 0
        ? await this.prisma.financialAuditEvent.findMany({
            where: {
              eventType: 'CREATOR_PAYOUT_MANUAL_REVIEW_RESOLVED',
              subjectType: 'PAYOUT_ATTEMPT',
              OR: validReviewRequests.map((review) => ({
                subjectId: review.subjectId,
                requestId: review.requestId,
              })),
            },
            select: {
              subjectId: true,
              requestId: true,
              metadata: true,
              createdAt: true,
            },
          })
        : [];

    const resolutionByReview = new Map<
      string,
      { resolutionCode: string; resolvedAt: Date }
    >();
    for (const resolution of resolutions) {
      if (!resolution.subjectId || !resolution.requestId) continue;
      resolutionByReview.set(
        `${resolution.subjectId}:${resolution.requestId}`,
        {
          resolutionCode:
            metadataString(resolution.metadata, 'resolutionCode') ?? 'UNKNOWN',
          resolvedAt: resolution.createdAt,
        },
      );
    }

    return {
      generatedAt,
      staleAfterMinutes,
      staleBefore,
      staleAttemptCount,
      staleAttempts: staleAttempts.map((attempt) => ({
        ...attempt,
        ageMinutes: Math.max(
          0,
          Math.floor(
            (generatedAt.getTime() -
              (attempt.submittedAt ?? attempt.createdAt).getTime()) /
              60_000,
          ),
        ),
        withdrawal: {
          ...attempt.withdrawal,
          fiatAmountMinor: attempt.withdrawal.fiatAmountMinor.toString(),
        },
      })),
      unresolvedProviderEventCount,
      unmatchedTerminalProviderEventCount,
      unresolvedProviderEvents,
      recentManualReviews: validReviewRequests.map((review) => {
        const key = `${review.subjectId}:${review.requestId}`;
        const resolution = resolutionByReview.get(key);
        return {
          payoutAttemptId: review.subjectId,
          requestId: review.requestId,
          reasonCode:
            metadataString(review.metadata, 'reasonCode') ?? 'UNKNOWN',
          requestedAt: review.createdAt,
          resolved: Boolean(resolution),
          resolvedAt: resolution?.resolvedAt ?? null,
          resolutionCode: resolution?.resolutionCode ?? null,
        };
      }),
    };
  }

  /**
   * Reads the report and records who accessed financial operations. Only
   * aggregate counts and the requested bounds are added to the audit trail;
   * individual payout details remain in the report response only.
   */
  async getOperationalReportForOperator(
    input: PayoutOperationalReportInput,
    actorId: string,
  ): Promise<PayoutOperationalReport> {
    if (!actorId.trim() || actorId.length > 80) {
      throw new BadRequestException('A valid audit actor is required.');
    }

    const report = await this.getOperationalReport(input);
    await this.prisma.financialAuditEvent.create({
      data: {
        actorId,
        eventType: 'FINANCIAL_OPERATIONS_REPORT_VIEWED',
        subjectType: 'PAYOUT_OPERATIONS_REPORT',
        metadata: {
          staleAfterMinutes: report.staleAfterMinutes,
          limit: input.limit ?? 100,
          staleAttemptCount: report.staleAttemptCount,
          unresolvedProviderEventCount: report.unresolvedProviderEventCount,
          unmatchedTerminalProviderEventCount:
            report.unmatchedTerminalProviderEventCount,
          returnedStaleAttemptCount: report.staleAttempts.length,
          returnedProviderEventCount: report.unresolvedProviderEvents.length,
        },
      },
    });
    return report;
  }

  /**
   * What the treasury must cover, by currency. Creator liabilities are the
   * withdrawals whose earnings are still reserved; a paid, failed, cancelled
   * or reversed payout is no longer owed. Nothing here claims cash is sitting
   * in the Bachs balance — only the provider's own statements establish that —
   * so the reservation totals are what funding decisions must clear, and a
   * mismatch between them and the outstanding withdrawals is surfaced rather
   * than smoothed over.
   */
  async getTreasuryOverviewForOperator(
    actorId: string,
  ): Promise<TreasuryOverview> {
    if (!actorId.trim() || actorId.length > 80) {
      throw new BadRequestException('A valid audit actor is required.');
    }

    // Both sides of the liability comparison must come from one snapshot:
    // read independently, a payout completing in between would show a
    // withdrawal still outstanding next to a reservation already settled,
    // and report a treasury discrepancy that never existed.
    const [rows, reservations] = await this.prisma.$transaction(
      async (tx) =>
        Promise.all([
          tx.creatorWithdrawal.groupBy({
            by: ['currency', 'status'],
            _count: { _all: true },
            _sum: { fiatAmountMinor: true, coinAmount: true },
          }),
          tx.creatorEarningReservation.aggregate({
            where: { status: CreatorEarningReservationStatus.ACTIVE },
            _count: { _all: true },
            _sum: { amount: true },
          }),
        ]),
      { isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead },
    );

    const mergeByCurrency = (filtered: typeof rows): TreasuryCurrencyRow[] => {
      const byCurrency = new Map<
        string,
        {
          currency: string;
          withdrawalCount: number;
          fiatAmountMinor: bigint;
          coinAmount: number;
        }
      >();
      for (const row of filtered) {
        const merged = byCurrency.get(row.currency) ?? {
          currency: row.currency,
          withdrawalCount: 0,
          fiatAmountMinor: 0n,
          coinAmount: 0,
        };
        merged.withdrawalCount += row._count._all;
        merged.fiatAmountMinor += row._sum.fiatAmountMinor ?? 0n;
        merged.coinAmount += row._sum.coinAmount ?? 0;
        byCurrency.set(row.currency, merged);
      }
      return [...byCurrency.values()]
        .map((merged) => ({
          currency: merged.currency,
          withdrawalCount: merged.withdrawalCount,
          fiatAmountMinor: merged.fiatAmountMinor.toString(),
          coinAmount: merged.coinAmount,
        }))
        .sort((a, b) => a.currency.localeCompare(b.currency));
    };

    const outstandingStatuses: CreatorWithdrawalStatus[] = [
      CreatorWithdrawalStatus.REQUESTED,
      CreatorWithdrawalStatus.UNDER_REVIEW,
      CreatorWithdrawalStatus.APPROVED,
      CreatorWithdrawalStatus.PROCESSING,
    ];
    const fundingRequired = mergeByCurrency(
      rows.filter((row) => outstandingStatuses.includes(row.status)),
    );
    const inFlight = mergeByCurrency(
      rows.filter((row) => row.status === CreatorWithdrawalStatus.PROCESSING),
    );
    const settled = mergeByCurrency(
      rows.filter((row) => row.status === CreatorWithdrawalStatus.PAID),
    );

    const reservedCoins = reservations._sum.amount ?? 0;
    const outstandingCoins = fundingRequired.reduce(
      (sum, row) => sum + row.coinAmount,
      0,
    );

    await this.prisma.financialAuditEvent.create({
      data: {
        actorId,
        eventType: 'FINANCIAL_TREASURY_OVERVIEW_VIEWED',
        subjectType: 'TREASURY_OVERVIEW',
        metadata: {
          outstandingWithdrawalCount: fundingRequired.reduce(
            (sum, row) => sum + row.withdrawalCount,
            0,
          ),
          outstandingFiatCurrencies: fundingRequired.map((row) => row.currency),
          reservedCoins,
          reservationsReconcile: reservedCoins === outstandingCoins,
        },
      },
    });

    return {
      generatedAt: new Date(),
      fundingRequired,
      inFlight,
      settled,
      activeReservations: {
        count: reservations._count._all,
        coinAmount: reservedCoins,
      },
      reservationsReconcile: reservedCoins === outstandingCoins,
    };
  }

  /**
   * Records a human review request. It deliberately does not change payout
   * state, submit a transfer, release a reservation, or retry a provider call.
   */
  async requestManualReview(input: {
    payoutAttemptId: string;
    actorId: string;
    requestId: string;
    reasonCode: PayoutManualReviewReasonCode;
  }) {
    this.validateAuditInput(input.actorId, input.requestId);
    if (!PAYOUT_MANUAL_REVIEW_REASON_CODES.includes(input.reasonCode)) {
      throw new BadRequestException('Invalid payout review reason code.');
    }

    return this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "PayoutAttempt" WHERE id = ${input.payoutAttemptId}::uuid FOR UPDATE`;
      const attempt = await tx.payoutAttempt.findUnique({
        where: { id: input.payoutAttemptId },
        select: {
          id: true,
          status: true,
          providerCode: true,
          providerTransferRef: true,
          withdrawalId: true,
        },
      });
      if (!attempt) {
        throw new NotFoundException('Payout attempt not found.');
      }
      if (
        attempt.status !== PayoutAttemptStatus.CREATED &&
        attempt.status !== PayoutAttemptStatus.SUBMITTED &&
        attempt.status !== PayoutAttemptStatus.UNKNOWN
      ) {
        throw new ConflictException(
          'Only unresolved payout attempts can be sent for manual review.',
        );
      }

      const existing = await tx.financialAuditEvent.findFirst({
        where: {
          eventType: 'CREATOR_PAYOUT_MANUAL_REVIEW_REQUESTED',
          subjectType: 'PAYOUT_ATTEMPT',
          subjectId: attempt.id,
          requestId: input.requestId,
        },
        select: { actorId: true, metadata: true },
      });
      if (existing) {
        if (
          existing.actorId !== input.actorId ||
          metadataString(existing.metadata, 'reasonCode') !== input.reasonCode
        ) {
          throw new ConflictException(
            'The review request ID was already used with different details.',
          );
        }
        return {
          status: 'DUPLICATE' as const,
          payoutAttemptId: attempt.id,
        };
      }

      await tx.financialAuditEvent.create({
        data: {
          actorId: input.actorId,
          eventType: 'CREATOR_PAYOUT_MANUAL_REVIEW_REQUESTED',
          subjectType: 'PAYOUT_ATTEMPT',
          subjectId: attempt.id,
          requestId: input.requestId,
          metadata: {
            reasonCode: input.reasonCode,
            payoutStatus: attempt.status,
            providerCode: attempt.providerCode,
            providerTransferRef: attempt.providerTransferRef,
            withdrawalId: attempt.withdrawalId,
          },
        },
      });
      return {
        status: 'REVIEW_REQUESTED' as const,
        payoutAttemptId: attempt.id,
      };
    });
  }

  /**
   * Closes an operational review record only. This is an audit action, not a
   * financial decision; payout reconciliation remains a separate operation.
   */
  async resolveManualReview(input: {
    payoutAttemptId: string;
    actorId: string;
    requestId: string;
    resolutionCode: PayoutManualReviewResolutionCode;
  }) {
    this.validateAuditInput(input.actorId, input.requestId);
    if (!PAYOUT_MANUAL_REVIEW_RESOLUTION_CODES.includes(input.resolutionCode)) {
      throw new BadRequestException('Invalid payout review resolution code.');
    }

    return this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "PayoutAttempt" WHERE id = ${input.payoutAttemptId}::uuid FOR UPDATE`;
      const attempt = await tx.payoutAttempt.findUnique({
        where: { id: input.payoutAttemptId },
        select: { id: true },
      });
      if (!attempt) {
        throw new NotFoundException('Payout attempt not found.');
      }

      const reviewRequest = await tx.financialAuditEvent.findFirst({
        where: {
          eventType: 'CREATOR_PAYOUT_MANUAL_REVIEW_REQUESTED',
          subjectType: 'PAYOUT_ATTEMPT',
          subjectId: attempt.id,
          requestId: input.requestId,
        },
        select: { id: true },
      });
      if (!reviewRequest) {
        throw new NotFoundException('Payout manual review request not found.');
      }

      const existingResolution = await tx.financialAuditEvent.findFirst({
        where: {
          eventType: 'CREATOR_PAYOUT_MANUAL_REVIEW_RESOLVED',
          subjectType: 'PAYOUT_ATTEMPT',
          subjectId: attempt.id,
          requestId: input.requestId,
        },
        select: { actorId: true, metadata: true },
      });
      if (existingResolution) {
        if (
          existingResolution.actorId !== input.actorId ||
          metadataString(existingResolution.metadata, 'resolutionCode') !==
            input.resolutionCode
        ) {
          throw new ConflictException(
            'The review request was already resolved with different details.',
          );
        }
        return {
          status: 'DUPLICATE' as const,
          payoutAttemptId: attempt.id,
        };
      }

      await tx.financialAuditEvent.create({
        data: {
          actorId: input.actorId,
          eventType: 'CREATOR_PAYOUT_MANUAL_REVIEW_RESOLVED',
          subjectType: 'PAYOUT_ATTEMPT',
          subjectId: attempt.id,
          requestId: input.requestId,
          metadata: { resolutionCode: input.resolutionCode },
        },
      });
      return {
        status: 'RESOLVED' as const,
        payoutAttemptId: attempt.id,
      };
    });
  }

  /**
   * Replays only a previously authenticated terminal webhook event that is
   * still unmatched and unprocessed. The reconciliation service retains all
   * amount, currency, attempt-state, reservation and locking checks.
   */
  async reprocessUnmatchedProviderEvent(input: {
    providerEventId: string;
    actorId: string;
    requestId: string;
  }) {
    this.validateAuditInput(input.actorId, input.requestId);

    const prepared = await this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "PayoutProviderEvent" WHERE id = ${input.providerEventId}::uuid FOR UPDATE`;
      const event = await tx.payoutProviderEvent.findUnique({
        where: { id: input.providerEventId },
        select: {
          id: true,
          providerCode: true,
          outcome: true,
          withdrawalId: true,
          processedAt: true,
        },
      });
      if (!event) {
        throw new NotFoundException('Payout provider event not found.');
      }
      if (event.processedAt) {
        return { status: 'DUPLICATE' as const, eventId: event.id };
      }
      if (event.withdrawalId) {
        throw new ConflictException(
          'Only unmatched payout provider events can be reprocessed.',
        );
      }
      if (
        event.outcome !== PayoutProviderEventOutcome.SUCCEEDED &&
        event.outcome !== PayoutProviderEventOutcome.FAILED
      ) {
        throw new ConflictException(
          'Only authenticated terminal payout events can be reprocessed.',
        );
      }

      const completed = await tx.financialAuditEvent.findFirst({
        where: {
          eventType: 'PAYOUT_PROVIDER_EVENT_REPROCESS_COMPLETED',
          subjectType: 'PAYOUT_PROVIDER_EVENT',
          subjectId: event.id,
          requestId: input.requestId,
        },
        select: { id: true },
      });
      if (completed) {
        return { status: 'DUPLICATE' as const, eventId: event.id };
      }

      const existingRequest = await tx.financialAuditEvent.findFirst({
        where: {
          eventType: 'PAYOUT_PROVIDER_EVENT_REPROCESS_REQUESTED',
          subjectType: 'PAYOUT_PROVIDER_EVENT',
          subjectId: event.id,
          requestId: input.requestId,
        },
        select: { actorId: true },
      });
      if (existingRequest && existingRequest.actorId !== input.actorId) {
        throw new ConflictException(
          'The event reprocessing request ID belongs to another actor.',
        );
      }
      if (!existingRequest) {
        await tx.financialAuditEvent.create({
          data: {
            actorId: input.actorId,
            eventType: 'PAYOUT_PROVIDER_EVENT_REPROCESS_REQUESTED',
            subjectType: 'PAYOUT_PROVIDER_EVENT',
            subjectId: event.id,
            requestId: input.requestId,
            metadata: {
              providerCode: event.providerCode,
              outcome: event.outcome,
            },
          },
        });
      }
      return { status: 'READY' as const, eventId: event.id };
    });

    if (prepared.status === 'DUPLICATE') {
      return prepared;
    }

    let result: Awaited<ReturnType<PayoutReconciliationService['reconcile']>>;
    try {
      result = await this.reconciliation.reconcile(prepared.eventId);
    } catch (error) {
      await this.prisma.financialAuditEvent.create({
        data: {
          actorId: input.actorId,
          eventType: 'PAYOUT_PROVIDER_EVENT_REPROCESS_FAILED',
          subjectType: 'PAYOUT_PROVIDER_EVENT',
          subjectId: prepared.eventId,
          requestId: input.requestId,
          metadata: { failureCode: 'RECONCILIATION_FAILED' },
        },
      });
      throw error;
    }

    await this.prisma.financialAuditEvent.create({
      data: {
        actorId: input.actorId,
        eventType: 'PAYOUT_PROVIDER_EVENT_REPROCESS_COMPLETED',
        subjectType: 'PAYOUT_PROVIDER_EVENT',
        subjectId: prepared.eventId,
        requestId: input.requestId,
        metadata: { resultStatus: result.status },
      },
    });
    return result;
  }

  /**
   * Records an operator-confirmed reversal of a paid payout, from evidence
   * outside the provider's API — funds arriving back in the treasury, a
   * clawback notice, a fraud decision. The paid attempt becomes a failure
   * and the settled earnings reservation is released, so the coins return
   * to the creator's available balance; the withdrawal itself carries
   * REVERSED, which the app shows as its own outcome. Idempotent on the
   * request ID, and refuses anything but a paid withdrawal.
   */
  async recordPayoutReversal(input: {
    withdrawalId: string;
    actorId: string;
    requestId: string;
    reasonCode: PayoutReversalReasonCode;
    note?: string;
  }) {
    this.validateAuditInput(input.actorId, input.requestId);
    if (!PAYOUT_REVERSAL_REASON_CODES.includes(input.reasonCode)) {
      throw new BadRequestException('Invalid payout reversal reason code.');
    }
    const note = input.note?.trim() ?? null;
    if (note !== null && note.length > 500) {
      throw new BadRequestException(
        'The reversal note must be at most 500 characters.',
      );
    }

    const outcome = await this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "CreatorWithdrawal" WHERE id = ${input.withdrawalId}::uuid FOR UPDATE`;
      const withdrawal = await tx.creatorWithdrawal.findUnique({
        where: { id: input.withdrawalId },
        include: { attempts: { orderBy: { createdAt: 'desc' } } },
      });
      if (!withdrawal) {
        throw new NotFoundException('Creator withdrawal not found.');
      }

      const priorReversal = await tx.financialAuditEvent.findFirst({
        where: {
          eventType: 'CREATOR_PAYOUT_REVERSED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: withdrawal.id,
          requestId: input.requestId,
        },
        select: { actorId: true, metadata: true },
      });
      if (priorReversal) {
        if (
          priorReversal.actorId !== input.actorId ||
          metadataString(priorReversal.metadata, 'reasonCode') !==
            input.reasonCode
        ) {
          throw new ConflictException(
            'The withdrawal was already reversed with different details.',
          );
        }
        return { status: 'DUPLICATE' as const, withdrawalId: withdrawal.id };
      }
      if (withdrawal.status === CreatorWithdrawalStatus.REVERSED) {
        throw new ConflictException('The withdrawal was already reversed.');
      }
      if (withdrawal.status !== CreatorWithdrawalStatus.PAID) {
        throw new ConflictException('Only a paid withdrawal can be reversed.');
      }

      await tx.$queryRaw`SELECT id FROM "CreatorEarningReservation" WHERE id = ${withdrawal.reservationId}::uuid FOR UPDATE`;
      const reservation = await tx.creatorEarningReservation.findUnique({
        where: { id: withdrawal.reservationId },
      });
      if (
        !reservation ||
        reservation.status !== CreatorEarningReservationStatus.SETTLED
      ) {
        throw new ConflictException(
          'The paid withdrawal\u2019s earnings reservation is not settled; manual reconciliation is required.',
        );
      }

      const paidAttempt = withdrawal.attempts.find(
        (attempt) => attempt.status === PayoutAttemptStatus.SUCCEEDED,
      );
      if (!paidAttempt) {
        throw new ConflictException(
          'The paid withdrawal has no succeeded payout attempt; manual reconciliation is required.',
        );
      }
      await tx.$queryRaw`SELECT id FROM "PayoutAttempt" WHERE id = ${paidAttempt.id}::uuid FOR UPDATE`;
      const lockedAttempt = await tx.payoutAttempt.findUnique({
        where: { id: paidAttempt.id },
      });
      if (lockedAttempt?.status !== PayoutAttemptStatus.SUCCEEDED) {
        throw new ConflictException(
          'The payout attempt is not in a succeeded state; manual reconciliation is required.',
        );
      }

      const now = new Date();
      await tx.payoutAttempt.update({
        where: { id: lockedAttempt.id },
        data: {
          status: PayoutAttemptStatus.FAILED,
          providerErrorCode: 'OPERATOR_REVERSED',
        },
      });
      await tx.creatorWithdrawal.update({
        where: { id: withdrawal.id },
        data: {
          status: CreatorWithdrawalStatus.REVERSED,
          failureCode: 'OPERATOR_REVERSED',
          completedAt: now,
        },
      });
      // The database trigger admits SETTLED→RELEASED only as this reversal
      // transition, with the original settlement timestamp left untouched.
      await tx.creatorEarningReservation.update({
        where: { id: reservation.id },
        data: {
          status: CreatorEarningReservationStatus.RELEASED,
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId: input.actorId,
          eventType: 'CREATOR_PAYOUT_REVERSED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: withdrawal.id,
          requestId: input.requestId,
          metadata: {
            reasonCode: input.reasonCode,
            note,
            payoutAttemptId: lockedAttempt.id,
            providerCode: lockedAttempt.providerCode,
            providerTransferRef: lockedAttempt.providerTransferRef ?? null,
            reservationId: reservation.id,
            amountMinor: withdrawal.fiatAmountMinor.toString(),
            currency: withdrawal.currency,
          },
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          eventType: 'CREATOR_EARNINGS_RESERVATION_RELEASED',
          subjectType: 'CREATOR_EARNING_RESERVATION',
          subjectId: reservation.id,
          metadata: {
            amount: reservation.amount,
            payoutAttemptId: lockedAttempt.id,
            reason: 'CREATOR_PAYOUT_REVERSED',
          },
        },
      });
      return {
        status: 'REVERSED' as const,
        withdrawalId: withdrawal.id,
        creatorId: withdrawal.creatorId,
      };
    });

    if (outcome.status === 'REVERSED' && this.delivery) {
      this.delivery.tell(outcome.creatorId, {
        type: 'notification.new',
        kind: 'withdrawal',
        withdrawalId: outcome.withdrawalId,
      });
    }
    return outcome;
  }

  /**
   * Fails a CREATED payout attempt an operator has confirmed the provider
   * never received. The poller records a NOT_FOUND answer as evidence but
   * deliberately acts on nothing; without this step such an attempt could
   * never leave its deadlock, because submission and cancellation both wait
   * on it and reconciliation has no provider evidence to apply. A recorded
   * transfer reference means the provider may hold the payout, so the
   * attempt must be reconciled instead — this action refuses it.
   */
  async failNeverSubmittedPayoutAttempt(input: {
    payoutAttemptId: string;
    actorId: string;
    requestId: string;
  }) {
    this.validateAuditInput(input.actorId, input.requestId);

    const outcome = await this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "PayoutAttempt" WHERE id = ${input.payoutAttemptId}::uuid FOR UPDATE`;
      const attempt = await tx.payoutAttempt.findUnique({
        where: { id: input.payoutAttemptId },
        include: { withdrawal: true },
      });
      if (!attempt) {
        throw new NotFoundException('Payout attempt not found.');
      }

      const priorAbandonment = await tx.financialAuditEvent.findFirst({
        where: {
          eventType: 'CREATOR_PAYOUT_FAILED_NEVER_SUBMITTED',
          subjectType: 'PAYOUT_ATTEMPT',
          subjectId: attempt.id,
          requestId: input.requestId,
        },
        select: { actorId: true },
      });
      if (priorAbandonment) {
        if (priorAbandonment.actorId !== input.actorId) {
          throw new ConflictException(
            'The payout attempt was already abandoned with a different actor.',
          );
        }
        return {
          status: 'DUPLICATE' as const,
          payoutAttemptId: attempt.id,
          withdrawalId: attempt.withdrawalId,
        };
      }

      if (attempt.providerTransferRef) {
        throw new ConflictException(
          'The payout attempt has a provider transfer reference; it must be reconciled, not abandoned.',
        );
      }
      if (attempt.status !== PayoutAttemptStatus.CREATED) {
        throw new ConflictException(
          'Only a created payout attempt that no provider response reached can be failed as never submitted.',
        );
      }
      const withdrawal = attempt.withdrawal;
      if (withdrawal.status !== CreatorWithdrawalStatus.PROCESSING) {
        throw new ConflictException(
          'The withdrawal is not awaiting payout reconciliation.',
        );
      }
      // A CREATED attempt alone does not prove the submission is over: its
      // worker reaches the provider after the attempt transaction commits.
      // The fence is the operator's declaration that no submission may go
      // out; without it the release could hand the creator spendable
      // earnings while a delayed worker pays them too.
      if (!withdrawal.submissionFencedAt) {
        throw new ConflictException(
          'Fence the withdrawal against payout submission before failing its attempt as never submitted.',
        );
      }
      await tx.$queryRaw`SELECT id FROM "CreatorEarningReservation" WHERE id = ${withdrawal.reservationId}::uuid FOR UPDATE`;
      const reservation = await tx.creatorEarningReservation.findUnique({
        where: { id: withdrawal.reservationId },
      });
      if (
        !reservation ||
        reservation.status !== CreatorEarningReservationStatus.ACTIVE
      ) {
        throw new ConflictException(
          'The creator earnings reservation is not active; manual reconciliation is required.',
        );
      }

      const now = new Date();
      await tx.payoutAttempt.update({
        where: { id: attempt.id },
        data: {
          status: PayoutAttemptStatus.FAILED,
          completedAt: now,
          providerErrorCode: 'OPERATOR_CONFIRMED_NEVER_SUBMITTED',
        },
      });
      await tx.creatorWithdrawal.update({
        where: { id: withdrawal.id },
        data: {
          status: CreatorWithdrawalStatus.FAILED,
          completedAt: now,
          failureCode: 'OPERATOR_CONFIRMED_NEVER_SUBMITTED',
        },
      });
      await tx.creatorEarningReservation.update({
        where: { id: reservation.id },
        data: {
          status: CreatorEarningReservationStatus.RELEASED,
          finalizedAt: now,
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId: input.actorId,
          eventType: 'CREATOR_PAYOUT_FAILED_NEVER_SUBMITTED',
          subjectType: 'PAYOUT_ATTEMPT',
          subjectId: attempt.id,
          requestId: input.requestId,
          metadata: {
            withdrawalId: withdrawal.id,
            providerCode: attempt.providerCode,
            idempotencyKey: attempt.idempotencyKey,
            reservationId: reservation.id,
            amountMinor: withdrawal.fiatAmountMinor.toString(),
            currency: withdrawal.currency,
          },
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          eventType: 'CREATOR_EARNINGS_RESERVATION_RELEASED',
          subjectType: 'CREATOR_EARNING_RESERVATION',
          subjectId: reservation.id,
          metadata: {
            amount: reservation.amount,
            payoutAttemptId: attempt.id,
            reason: 'OPERATOR_CONFIRMED_NEVER_SUBMITTED',
          },
        },
      });
      return {
        status: 'FAILED' as const,
        payoutAttemptId: attempt.id,
        withdrawalId: withdrawal.id,
        creatorId: withdrawal.creatorId,
      };
    });

    if (outcome.status === 'FAILED' && this.delivery) {
      this.delivery.tell(outcome.creatorId, {
        type: 'notification.new',
        kind: 'withdrawal',
        withdrawalId: outcome.withdrawalId,
      });
    }
    return outcome;
  }

  /**
   * Fences a withdrawal against payout submission. A CREATED attempt with
   * no transfer reference does not prove a submission cannot still happen:
   * the worker that created the attempt reaches the provider after its
   * transaction commits, so a paused or delayed worker may send the payout
   * long after the attempt was recorded. The fence is the operator's
   * declaration that no submission for this withdrawal may go out —
   * submission refuses a fenced withdrawal and re-checks immediately
   * before the provider call, and the never-submitted recovery requires
   * the fence before it releases the reservation.
   */
  async fenceWithdrawalSubmission(input: {
    withdrawalId: string;
    actorId: string;
    requestId: string;
  }) {
    this.validateAuditInput(input.actorId, input.requestId);

    return this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "CreatorWithdrawal" WHERE id = ${input.withdrawalId}::uuid FOR UPDATE`;
      const withdrawal = await tx.creatorWithdrawal.findUnique({
        where: { id: input.withdrawalId },
      });
      if (!withdrawal) {
        throw new NotFoundException('Creator withdrawal not found.');
      }

      const priorFence = await tx.financialAuditEvent.findFirst({
        where: {
          eventType: 'CREATOR_PAYOUT_SUBMISSION_FENCED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: withdrawal.id,
          requestId: input.requestId,
        },
        select: { actorId: true },
      });
      if (priorFence) {
        if (priorFence.actorId !== input.actorId) {
          throw new ConflictException(
            'The withdrawal was already fenced with a different actor.',
          );
        }
        return {
          status: 'DUPLICATE' as const,
          withdrawalId: withdrawal.id,
        };
      }
      if (withdrawal.submissionFencedAt) {
        throw new ConflictException(
          'The withdrawal is already fenced against payout submission.',
        );
      }
      if (
        withdrawal.status !== CreatorWithdrawalStatus.PROCESSING &&
        withdrawal.status !== CreatorWithdrawalStatus.APPROVED
      ) {
        throw new ConflictException(
          'Only an approved or processing withdrawal can be fenced.',
        );
      }

      await tx.creatorWithdrawal.update({
        where: { id: withdrawal.id },
        data: { submissionFencedAt: new Date() },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId: input.actorId,
          eventType: 'CREATOR_PAYOUT_SUBMISSION_FENCED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: withdrawal.id,
          requestId: input.requestId,
          metadata: {
            withdrawalStatus: withdrawal.status,
          },
        },
      });
      return {
        status: 'FENCED' as const,
        withdrawalId: withdrawal.id,
      };
    });
  }

  private validateAuditInput(actorId: string, requestId: string): void {
    if (!actorId.trim() || actorId.length > 80) {
      throw new BadRequestException('A valid audit actor is required.');
    }
    if (!requestId.trim() || requestId.length > 160) {
      throw new BadRequestException(
        'A valid operational idempotency key is required.',
      );
    }
  }
}
