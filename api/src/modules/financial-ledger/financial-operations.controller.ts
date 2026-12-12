import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AuthGuard } from '../../common/guards/auth.guard';
import type { AuthRequest } from '../../common/types/auth-request';
import { FinancialOperationsGuard } from './financial-operations.guard';
import {
  CreatorWithdrawalApprovalDto,
  CreatorWithdrawalQueueQueryDto,
  FailNeverSubmittedPayoutDto,
  FencePayoutSubmissionDto,
  PayoutOperationsReportQueryDto,
  RecordPayoutReversalDto,
  ReprocessPayoutProviderEventDto,
  RequestPayoutManualReviewDto,
  ResolvePayoutManualReviewDto,
} from './financial-operations.dto';
import { RecordPayoutDestinationDto } from './payouts.dto';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';
import { PayoutOperationsService } from './payout-operations.service';

/**
 * Internal financial-operations API. Authentication is verified by AuthGuard;
 * FinancialOperationsGuard then requires an ADMIN account and an AAL2 session
 * on every route, regardless of the general staff second-factor setting.
 */
@Controller('financial-operations')
@UseGuards(AuthGuard, FinancialOperationsGuard)
export class FinancialOperationsController {
  constructor(
    private readonly operations: PayoutOperationsService,
    private readonly withdrawals: CreatorWithdrawalsService,
  ) {}

  /** Read-only report of stale attempts, unmatched evidence and reviews. */
  @Get('payouts')
  report(
    @Req() request: AuthRequest,
    @Query() query: PayoutOperationsReportQueryDto,
  ) {
    return this.operations.getOperationalReportForOperator(
      query,
      request.user.id,
    );
  }

  /** Read-only view of what the treasury must cover, by currency. */
  @Get('treasury/overview')
  treasuryOverview(@Req() request: AuthRequest) {
    return this.operations.getTreasuryOverviewForOperator(request.user.id);
  }

  /** Opens an auditable manual-review item for an unresolved payout attempt. */
  @Post('payout-attempts/:id/manual-review')
  requestManualReview(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) payoutAttemptId: string,
    @Body() dto: RequestPayoutManualReviewDto,
  ) {
    return this.operations.requestManualReview({
      payoutAttemptId,
      actorId: request.user.id,
      requestId: dto.requestId,
      reasonCode: dto.reasonCode,
    });
  }

  /** Closes a review without changing payout financial state. */
  @Post('payout-attempts/:id/manual-review/resolve')
  resolveManualReview(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) payoutAttemptId: string,
    @Body() dto: ResolvePayoutManualReviewDto,
  ) {
    return this.operations.resolveManualReview({
      payoutAttemptId,
      actorId: request.user.id,
      requestId: dto.requestId,
      resolutionCode: dto.resolutionCode,
    });
  }

  /**
   * Replays only an unmatched authenticated terminal event. The operations
   * service delegates to the existing reconciliation checks; no payout is
   * submitted and no new payout attempt is created.
   */
  @Post('provider-events/:id/reprocess')
  reprocessProviderEvent(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) providerEventId: string,
    @Body() dto: ReprocessPayoutProviderEventDto,
  ) {
    return this.operations.reprocessUnmatchedProviderEvent({
      providerEventId,
      actorId: request.user.id,
      requestId: dto.requestId,
    });
  }

  /**
   * Declares that no payout submission for this withdrawal may go out.
   * Submission refuses a fenced withdrawal and the never-submitted
   * recovery requires the fence, so a delayed worker cannot pay out after
   * the reservation is released.
   */
  @Post('creator-withdrawals/:id/submission-fence')
  fenceWithdrawalSubmission(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) withdrawalId: string,
    @Body() dto: FencePayoutSubmissionDto,
  ) {
    return this.operations.fenceWithdrawalSubmission({
      withdrawalId,
      actorId: request.user.id,
      requestId: dto.requestId,
    });
  }

  /**
   * Fails a created attempt the operator has confirmed the provider never
   * received, releasing its earnings reservation. Requires the withdrawal
   * to be fenced first; an attempt with a provider transfer reference is
   * refused: it must be reconciled instead.
   */
  @Post('payout-attempts/:id/never-submitted')
  failNeverSubmittedPayoutAttempt(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) payoutAttemptId: string,
    @Body() dto: FailNeverSubmittedPayoutDto,
  ) {
    return this.operations.failNeverSubmittedPayoutAttempt({
      payoutAttemptId,
      actorId: request.user.id,
      requestId: dto.requestId,
    });
  }

  /**
   * Records an operator-confirmed reversal of a paid payout. The provider
   * offers no reversal event, so this lands from off-provider evidence;
   * the earnings reservation is released back to the creator.
   */
  @Post('creator-withdrawals/:id/reversal')
  recordPayoutReversal(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) withdrawalId: string,
    @Body() dto: RecordPayoutReversalDto,
  ) {
    return this.operations.recordPayoutReversal({
      withdrawalId,
      actorId: request.user.id,
      requestId: dto.requestId,
      reasonCode: dto.reasonCode,
      note: dto.note,
    });
  }
  /** First administrator requests approval; withdrawal state is unchanged. */
  @Post('creator-withdrawals/:id/approval-request')
  async requestWithdrawalApproval(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) withdrawalId: string,
    @Body() dto: CreatorWithdrawalApprovalDto,
  ) {
    const withdrawal = await this.withdrawals.requestApproval({
      withdrawalId,
      actorId: request.user.id,
      requestId: dto.requestId,
    });
    return this.serializeWithdrawal(withdrawal);
  }

  /** A different AAL2 administrator completes the approval transition. */
  @Post('creator-withdrawals/:id/approve')
  async approveWithdrawal(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) withdrawalId: string,
    @Body() dto: CreatorWithdrawalApprovalDto,
  ) {
    const withdrawal = await this.withdrawals.approve(
      withdrawalId,
      request.user.id,
      dto.requestId,
    );
    return this.serializeWithdrawal(withdrawal);
  }

  /**
   * Submits an approved withdrawal to the payout provider. Requires the
   * dual-control approval recorded on the withdrawal and the payout
   * submission policy to be enabled server-side.
   */
  @Post('creator-withdrawals/:id/submit')
  submitWithdrawal(@Param('id', ParseUUIDPipe) withdrawalId: string) {
    return this.withdrawals.submitApproved(withdrawalId);
  }

  /** Cancels a stuck withdrawal and releases its earnings reservation. */
  @Post('creator-withdrawals/:id/cancel')
  async cancelWithdrawal(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) withdrawalId: string,
    @Body() dto: CreatorWithdrawalApprovalDto,
  ) {
    const withdrawal = await this.withdrawals.cancelByOperator(
      withdrawalId,
      request.user.id,
      dto.requestId,
    );
    return this.serializeWithdrawal(withdrawal);
  }

  /** BigInt amounts must be strings before Fastify serializes the reply. */
  private serializeWithdrawal(withdrawal: { fiatAmountMinor: bigint }) {
    return {
      ...withdrawal,
      fiatAmountMinor: withdrawal.fiatAmountMinor.toString(),
    };
  }

  /** Commits a payout destination verified off platform with the provider. */
  @Post('creators/:creatorId/destinations')
  recordDestination(
    @Req() request: AuthRequest,
    @Param('creatorId', ParseUUIDPipe) creatorId: string,
    @Body() dto: RecordPayoutDestinationDto,
  ) {
    return this.withdrawals.recordDestination({
      creatorId,
      actorId: request.user.id,
      requestId: dto.requestId,
      providerCode: dto.providerCode,
      ...(dto.providerRecipientRef
        ? { providerRecipientRef: dto.providerRecipientRef }
        : {}),
      countryCode: dto.countryCode,
      currency: dto.currency,
      bankCode: dto.bankCode,
      accountLast4: dto.accountLast4,
      ...(dto.recipientType && dto.accountNumber && dto.accountName
        ? {
            recipient: {
              kind: dto.recipientType,
              accountNumber: dto.accountNumber,
              bankCode: dto.bankCode ?? '',
              accountName: dto.accountName,
            },
          }
        : {}),
    });
  }

  /**
   * Operator queue of withdrawals still moving money or awaiting review.
   * Auto-approved withdrawals pass through here only until their webhook or
   * rejection lands; flagged ones stay until a decision is made.
   */
  @Get('creator-withdrawals')
  withdrawalQueue(
    @Req() request: AuthRequest,
    @Query() query: CreatorWithdrawalQueueQueryDto,
  ) {
    return this.withdrawals.listForOperators({
      status: query.status,
      flagged: query.flagged,
      limit: query.limit,
      actorId: request.user.id,
    });
  }

  @Get('creator-withdrawals/:id/submission-readiness')
  submissionReadiness(
    @Req() request: AuthRequest,
    @Param('id', ParseUUIDPipe) withdrawalId: string,
  ) {
    return this.withdrawals.getSubmissionReadinessForOperator(
      withdrawalId,
      request.user.id,
    );
  }
}
