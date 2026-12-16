import { Transform, Type } from 'class-transformer';
import {
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  IsUUID,
  Length,
  Matches,
  Max,
  Min,
} from 'class-validator';

const trimmed = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** A creator's request to convert reserved earnings into a bank payout. */
export class RequestWithdrawalDto {
  @IsUUID()
  destinationId!: string;

  @IsInt()
  @Min(1)
  @Max(2_147_483_647)
  coinAmount!: number;

  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  idempotencyKey!: string;
}

/**
 * Staff record of a payout destination verified off platform with the
 * payout provider. The provider owns the recipient reference; the ledger
 * only commits the verified fact.
 */
export class RecordPayoutDestinationDto {
  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  requestId!: string;

  @IsUUID()
  creatorId!: string;

  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9_-]{0,39}$/)
  providerCode!: string;

  /**
   * The recipient reference verified off platform. Optional when account
   * details are supplied instead and the payout provider creates the
   * recipient on recording.
   */
  @IsOptional()
  @IsString()
  @Transform(trimmed)
  @Length(1, 255)
  providerRecipientRef?: string;

  /** What kind of payout account the details describe. */
  @IsOptional()
  @IsIn(['bank', 'mobile_money'])
  recipientType?: 'bank' | 'mobile_money';

  /** The bank account number, or the wallet phone number for mobile money. */
  @IsOptional()
  @IsString()
  @Transform(trimmed)
  @Matches(/^[0-9+][0-9]{5,19}$/)
  accountNumber?: string;

  /** The account holder name the provider registers the recipient under. */
  @IsOptional()
  @IsString()
  @Transform(trimmed)
  @Length(2, 100)
  accountName?: string;

  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Z]{2}$/)
  countryCode!: string;

  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Z]{3}$/)
  currency!: string;

  @IsOptional()
  @IsString()
  @Transform(trimmed)
  bankCode?: string;

  @IsOptional()
  @IsString()
  @Transform(trimmed)
  @Matches(/^[0-9]{4}$/)
  accountLast4?: string;
}

/** A creator's read-only ask for what a withdrawal would pay out. */
export class QuoteWithdrawalDto {
  @IsUUID()
  destinationId!: string;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(2_147_483_647)
  coinAmount!: number;
}

/**
 * A creator's request to add a payout method themselves. Answering it mints
 * a short-lived link to the provider's hosted payout destination page; the
 * details are given there, never to Kyron.
 */
export class StartPayoutMethodSetupDto {
  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z0-9][A-Za-z0-9._:-]{7,159}$/)
  requestId!: string;

  @IsString()
  @Transform(trimmed)
  @Matches(/^[A-Za-z]{2}$/)
  countryCode!: string;
}
