import { Transform, Type } from 'class-transformer';
import {
  IsBoolean,
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  Matches,
  Max,
  MaxLength,
  Min,
} from 'class-validator';
import {
  PAYOUT_MANUAL_REVIEW_REASON_CODES,
  PAYOUT_MANUAL_REVIEW_RESOLUTION_CODES,
  PAYOUT_REVERSAL_REASON_CODES,
  type PayoutManualReviewReasonCode,
  type PayoutManualReviewResolutionCode,
  type PayoutReversalReasonCode,
} from './payout-operations.service';

const trimmed = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/**
 * Report bounds are explicit and capped so an operator cannot accidentally
 * request an unbounded scan of payout history.
 */
export class PayoutOperationsReportQueryDto {
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(10_080)
  staleAfterMinutes?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(500)
  limit?: number;
}

/** Idempotent request for a human review of an unresolved attempt. */
export class RequestPayoutManualReviewDto {
  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  requestId!: string;

  @IsIn([...PAYOUT_MANUAL_REVIEW_REASON_CODES])
  reasonCode!: PayoutManualReviewReasonCode;
}

/** Close one previously opened review without changing financial state. */
export class ResolvePayoutManualReviewDto {
  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  requestId!: string;

  @IsIn([...PAYOUT_MANUAL_REVIEW_RESOLUTION_CODES])
  resolutionCode!: PayoutManualReviewResolutionCode;
}

/** Idempotent operator confirmation that a created attempt was never submitted. */
export class FailNeverSubmittedPayoutDto {
  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  requestId!: string;
}

/** Idempotent operator fence against payout submission for one withdrawal. */
export class FencePayoutSubmissionDto {
  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  requestId!: string;
}

/** Idempotent request to replay stored terminal provider evidence. */
export class ReprocessPayoutProviderEventDto {
  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  requestId!: string;
}

/** Operator-confirmed reversal of a paid payout, with its evidence trail. */
export class RecordPayoutReversalDto {
  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  requestId!: string;

  @IsIn([...PAYOUT_REVERSAL_REASON_CODES])
  reasonCode!: PayoutReversalReasonCode;

  @IsOptional()
  @IsString()
  @Transform(trimmed)
  @MaxLength(500)
  note?: string;
}

/** Bounded query for the operator withdrawal queue. */
export class CreatorWithdrawalQueueQueryDto {
  @IsOptional()
  @IsIn([
    'REQUESTED',
    'UNDER_REVIEW',
    'APPROVED',
    'PROCESSING',
    'FAILED',
    'PAID',
  ])
  status?: string;

  @IsOptional()
  @Type(() => Boolean)
  @IsBoolean()
  flagged?: boolean;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(500)
  limit?: number;
}

/** Idempotency key for the two-person withdrawal approval workflow. */
export class CreatorWithdrawalApprovalDto {
  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  requestId!: string;
}
