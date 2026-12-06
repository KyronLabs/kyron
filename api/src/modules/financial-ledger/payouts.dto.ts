import { Transform } from 'class-transformer';
import {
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

  @IsString()
  @Transform(trimmed)
  @Length(1, 255)
  providerRecipientRef!: string;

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
