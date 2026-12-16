import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  Optional,
  ServiceUnavailableException,
} from '@nestjs/common';
import {
  CreatorEarningReservationStatus,
  CreatorWithdrawalStatus,
  FxQuoteStatus,
  PayoutAttemptStatus,
  PayoutDestinationStatus,
  Prisma,
} from '@prisma/client';

import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { DeliveryService } from '../push/delivery.service';
import { CreatorEarningsService } from './creator-earnings.service';
import { bachsPayoutCurrency } from './payout-bachs.config';
import { createHash } from 'node:crypto';

export interface FxQuoteResult {
  providerCode: string;
  providerQuoteRef?: string;
  currency: string;
  targetAmountMinor: bigint;
  rateNumerator: bigint;
  rateDenominator: bigint;
  expiresAt: Date;
}

export abstract class FxQuoteProvider {
  abstract isConfigured(): boolean;

  abstract quote(input: {
    creatorId: string;
    coinAmount: number;
    targetCurrency: string;
  }): Promise<FxQuoteResult>;
}

export interface BankPayoutResult {
  accepted: boolean;
  providerTransferRef?: string;
  errorCode?: string;
}

/**
 * Mobile-money carrier codes we recognise at payout destinations, with the
 * codes for the Ghanaian wallets (MTN MoMo, Telecel Cash,
 * AirtelTigo Cash). Mobile money is a Ghana corridor: a destination that
 * names one of these carriers must be a Ghanaian cedi destination.
 */
export const MOBILE_MONEY_CARRIER_CODES = ['MTN', 'VOD', 'ATL'] as const;

/** Bachs provider names for the carriers we record, shared with the Bachs
 * provider so listings and creations agree on who a wallet belongs to. */
export const BACHS_MOBILE_PROVIDERS: Record<string, string> = {
  MTN: 'MTN',
  VOD: 'VODAFONE',
  ATL: 'AIRTEL',
};

/** The provider code every Bachs payout destination and attempt carries. */
export const BACHS_PROVIDER_CODE = 'bachs';

/** The kind of payout account a recipient stands for. */
export type PayoutRecipientKind = 'bank' | 'mobile_money';

export interface PayoutRecipientResult {
  providerRecipientRef: string;
  accountLast4?: string;
  /** The provider's own review verdict for this destination, when it gives one. */
  providerStatus?: string;
  providerUsable?: boolean;
}

/**
 * One destination as the provider's own listing reports it, used only to
 * recognize a destination an interrupted recording attempt may already have
 * created. Every field is optional except the reference.
 */
export interface PayoutDestinationListing {
  providerRecipientRef: string;
  type: string;
  currency: string;
  providerStatus?: string;
  providerUsable?: boolean;
  accountNumber?: string;
  phoneNumber?: string;
  bankCode?: string;
  mobileProvider?: string;
}

/**
 * What an independent provider status lookup found for one payout attempt.
 * UNAVAILABLE covers every outcome that says nothing about the payout's
 * state — a network failure, a timeout, a malformed response — so the caller
 * leaves the attempt exactly as it was.
 */
export type PayoutStatusLookup =
  | {
      kind: 'FOUND';
      providerTransferRef: string;
      status: 'pending' | 'processing' | 'completed' | 'failed';
      amountMinor: bigint;
      currency: string;
      failureReason: string | null;
      completedAt: Date | null;
    }
  | { kind: 'NOT_FOUND' }
  | { kind: 'UNAVAILABLE' };

export abstract class BankPayoutProvider {
  /** The provider code this adapter answers submissions and lookups for. */
  abstract readonly providerCode: string;

  abstract isConfigured(): boolean;

  abstract submit(input: {
    providerCode: string;
    providerRecipientRef: string;
    currency: string;
    amountMinor: bigint;
    idempotencyKey: string;
    providerQuoteRef?: string;
  }): Promise<BankPayoutResult>;

  /**
   * Creates a transfer recipient on the provider from verified account
   * details, so staff never handle provider-specific references by hand.
   * Providers without on-platform onboarding leave the default, which fails
   * loudly; those flows keep committing an off-platform reference directly.
   */
  createRecipient(input: {
    providerCode: string;
    kind: PayoutRecipientKind;
    currency: string;
    countryCode: string;
    accountNumber: string;
    bankCode: string;
    accountName: string;
  }): Promise<PayoutRecipientResult> {
    void input;
    return Promise.reject(
      new Error('This payout provider does not create recipients.'),
    );
  }

  /**
   * Lists the payout destinations registered with the provider, or null when
   * the provider offers no usable listing. Providers without a listing leave
   * the default: a reclaim attempt finds nothing and recording proceeds as
   * before.
   */
  listDestinations(): Promise<PayoutDestinationListing[] | null> {
    return Promise.resolve(null);
  }

  /**
   * Looks one payout attempt up on the provider by its transfer reference,
   * or by the exact reference the submission carried. Providers without an
   * independent retrieval path leave the default, which reports the payout
   * as unavailable and leaves every attempt state alone.
   */
  fetchPayoutStatus(_input: {
    providerCode: string;
    idempotencyKey: string;
    providerTransferRef: string | null;
  }): Promise<PayoutStatusLookup> {
    void _input;
    return Promise.resolve({ kind: 'UNAVAILABLE' });
  }
}

@Injectable()
export class DisabledFxQuoteProvider extends FxQuoteProvider {
  isConfigured(): boolean {
    return false;
  }

  quote(): Promise<FxQuoteResult> {
    return Promise.reject(
      new ServiceUnavailableException(
        'No foreign-exchange quote provider has been configured.',
      ),
    );
  }
}

@Injectable()
export class DisabledBankPayoutProvider extends BankPayoutProvider {
  readonly providerCode = 'disabled';

  isConfigured(): boolean {
    return false;
  }

  submit(): Promise<BankPayoutResult> {
    return Promise.reject(
      new ServiceUnavailableException(
        'No bank payout provider has been configured.',
      ),
    );
  }
}

/**
 * A terminal settlement writer. Implementations record provider evidence and
 * reconcile it through the normal reconciliation path; the withdrawal flow
 * calls it once a submission is durably SUBMITTED.
 */
export abstract class PayoutSettlementSink {
  abstract settle(input: {
    withdrawalId: string;
    idempotencyKey: string;
    providerTransferRef: string;
    amountMinor: bigint;
    currency: string;
  }): Promise<void>;
}

/** Default sink that records nothing; used until a provider supplies one. */
export class DisabledPayoutSettlementSink extends PayoutSettlementSink {
  settle(): Promise<void> {
    return Promise.resolve();
  }
}

const MAX_POSTGRES_INT = 2_147_483_647;
const MAX_POSTGRES_BIGINT = 9_223_372_036_854_775_807n;

/**
 * A defensive ceiling on how long a provider quote may claim to live. Bachs
 * documents quotes as lasting 30 seconds; a quote saying it is valid for
 * weeks would freeze the earnings reservation it prices for just as long,
 * so anything beyond one day is treated as a malformed quote rather than
 * stored. This is Kyron's own sanity bound, not a documented provider limit.
 */
const MAX_QUOTE_LIFETIME_MS = 24 * 3_600_000;

/**
 * How long a recipient-recording intent stays exclusively claimed. The
 * external call is seconds; a claim older than this means its request died
 * mid-flight, and the next attempt may reclaim it instead of duplicating the
 * provider destination.
 */
const INTENT_CLAIM_STALE_MS = 5 * 60_000;

const RECIPIENT_FINGERPRINT_VERSION = 'kyron-payout-recipient:v1';

/**
 * A deterministic hash of the exact account details, so re-submitting
 * identical details always lands on the same fingerprint — and therefore on
 * the same already-recorded destination — no matter who retries or when.
 */
function recipientDetailsFingerprint(
  providerCode: string,
  details: {
    kind: PayoutRecipientKind;
    currency: string;
    countryCode: string;
    accountNumber: string;
    bankCode: string;
    accountName: string;
  },
): string {
  return createHash('sha256')
    .update(
      JSON.stringify([
        RECIPIENT_FINGERPRINT_VERSION,
        providerCode,
        details.kind,
        details.currency.toUpperCase(),
        details.countryCode.toUpperCase(),
        details.accountNumber.replace(/\D/g, ''),
        details.bankCode.trim().toUpperCase(),
        details.accountName.trim().toLowerCase(),
      ]),
    )
    .digest('hex');
}

/**
 * Whether two account numbers name the same account, tolerating the dial-code
 * form: a local Ghanaian wallet number and its `233...` lift name the same
 * account. The shorter digits must be a suffix of the longer with at most a
 * dial code's worth of prefix.
 */
function onlyDigits(value: string): string {
  return value.replace(/\D/g, '');
}

/**
 * Bank account numbers must match digit for digit: a suffix or near-suffix
 * similarity would let one account answer for another at the same bank.
 */
function sameBankAccountDigits(a: string, b: string): boolean {
  const da = onlyDigits(a);
  const db = onlyDigits(b);
  return da.length >= 5 && da === db;
}

/**
 * Wallet numbers may be recorded locally (0244…) while the provider lists
 * them in dial-code form (233244…), whose international form drops the
 * leading trunk zero. Only these two recognized shapes are cross-compared;
 * anything else must match exactly, so a ported or unrelated number can
 * never answer for the requested wallet.
 */
function sameWalletDigits(a: string, b: string): boolean {
  const da = onlyDigits(a);
  const db = onlyDigits(b);
  if (da.length < 5 || db.length < 5) return false;
  if (da === db) return true;
  const toInternational = (digits: string): string | null => {
    const lifted = digits.startsWith('0') ? `233${digits.slice(1)}` : digits;
    return lifted.length === 12 && lifted.startsWith('233') ? lifted : null;
  };
  const na = toInternational(da);
  const nb = toInternational(db);
  return na !== null && na === nb;
}

/**
 * Finds the provider's own listing of the destination these details name —
 * the reclaim path for an attempt that died between creating the destination
 * and recording it. Only an exact type, currency, carrier/bank and account
 * match counts; anything else proceeds to a fresh creation.
 */
function matchRecipientListing(
  listings: PayoutDestinationListing[],
  details: {
    kind: PayoutRecipientKind;
    currency: string;
    accountNumber: string;
    bankCode: string;
  },
): PayoutRecipientResult | null {
  const expectedType =
    details.kind === 'bank' ? 'bank_account' : 'mobile_money';
  const currency = details.currency.toUpperCase();
  const bankCode = details.bankCode.trim().toUpperCase();
  for (const item of listings) {
    if (item.type !== expectedType || item.currency !== currency) continue;
    if (details.kind === 'bank') {
      if (!item.accountNumber || !item.bankCode) continue;
      if (item.bankCode.trim().toUpperCase() !== bankCode) continue;
      if (!sameBankAccountDigits(item.accountNumber, details.accountNumber)) {
        continue;
      }
    } else {
      // A listed wallet answers for these details only when it names the
      // same carrier: a ported number keeps its digits across carriers.
      const expectedProvider = BACHS_MOBILE_PROVIDERS[bankCode] ?? undefined;
      if (
        !item.mobileProvider ||
        expectedProvider === undefined ||
        item.mobileProvider.trim().toUpperCase() !== expectedProvider
      ) {
        continue;
      }
      if (!item.phoneNumber) continue;
      if (!sameWalletDigits(item.phoneNumber, details.accountNumber)) {
        continue;
      }
    }
    const digits = onlyDigits(item.phoneNumber ?? item.accountNumber ?? '');
    return {
      providerRecipientRef: item.providerRecipientRef,
      ...(digits.length >= 4 ? { accountLast4: digits.slice(-4) } : {}),
      ...(item.providerStatus !== undefined
        ? { providerStatus: item.providerStatus }
        : {}),
      ...(item.providerUsable !== undefined
        ? { providerUsable: item.providerUsable }
        : {}),
    };
  }
  return null;
}

export interface CreatorWithdrawalPolicy {
  enabled: boolean;
  minimumCoins: number | null;
}

export interface CreatorPayoutSubmissionPolicy {
  enabled: boolean;
}

export interface CreatorWithdrawalAutoApprovalPolicy {
  enabled: boolean;
  reviewMaxCoins: number | null;
  reviewNewDestinationMinutes: number | null;
  reviewMaxPerWindow: number | null;
  reviewWindowHours: number | null;
  reviewMinAccountAgeDays: number | null;
}

/**
 * Independent kill switch for bank transfers. Withdrawal requests and payout
 * submissions have separate operational approvals; submissions default closed.
 */
export function readCreatorPayoutSubmissionPolicy(
  env: NodeJS.ProcessEnv = process.env,
): CreatorPayoutSubmissionPolicy {
  return {
    enabled: env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED === 'true',
  };
}

export function readCreatorWithdrawalAutoApprovalPolicy(
  env: NodeJS.ProcessEnv = process.env,
): CreatorWithdrawalAutoApprovalPolicy {
  const parsePositive = (raw: string | undefined): number | null => {
    if (!raw || !/^\d+$/.test(raw)) return null;
    const value = Number(raw);
    return Number.isSafeInteger(value) && value > 0 ? value : null;
  };
  const windowHours = parsePositive(env.CREATOR_WITHDRAWAL_REVIEW_WINDOW_HOURS);
  const maxPerWindow = parsePositive(
    env.CREATOR_WITHDRAWAL_REVIEW_MAX_PER_WINDOW,
  );
  const velocityConfigured = windowHours !== null && maxPerWindow !== null;

  return {
    enabled: env.CREATOR_WITHDRAWAL_AUTO_APPROVAL_ENABLED === 'true',
    reviewMaxCoins: parsePositive(env.CREATOR_WITHDRAWAL_REVIEW_MAX_COINS),
    reviewNewDestinationMinutes: parsePositive(
      env.CREATOR_WITHDRAWAL_REVIEW_NEW_DESTINATION_MINUTES,
    ),
    reviewMaxPerWindow: velocityConfigured ? maxPerWindow : null,
    reviewWindowHours: velocityConfigured ? windowHours : null,
    reviewMinAccountAgeDays: parsePositive(
      env.CREATOR_WITHDRAWAL_REVIEW_MIN_ACCOUNT_AGE_DAYS,
    ),
  };
}

export function readCreatorWithdrawalPolicy(
  env: NodeJS.ProcessEnv = process.env,
): CreatorWithdrawalPolicy {
  const rawMinimum = env.CREATOR_WITHDRAWAL_MIN_COINS;
  const parsedMinimum =
    rawMinimum && /^\d+$/.test(rawMinimum) ? Number(rawMinimum) : NaN;
  const minimumCoins =
    Number.isSafeInteger(parsedMinimum) &&
    parsedMinimum > 0 &&
    parsedMinimum <= MAX_POSTGRES_INT
      ? parsedMinimum
      : null;

  return {
    enabled:
      env.CREATOR_WITHDRAWALS_ENABLED === 'true' && minimumCoins !== null,
    minimumCoins,
  };
}

/**
 * The youngest age at which somebody may be paid. Kyron is open from 13,
 * but payout eligibility is governed separately: only adults are paid, and
 * an account whose date of birth is unknown is not paid either — the gate
 * fails closed. A self-declared date of birth is not KYC evidence, so the
 * floor cannot be configured below 18: a lower value disables withdrawals
 * entirely rather than allowing a minor to be paid. Operators may raise
 * the floor; only a separately approved and compliant minor-beneficiary
 * model, which does not exist, could lower it.
 */
export function readPayoutMinimumAge(
  env: NodeJS.ProcessEnv = process.env,
): number | null {
  const raw = env.PAYOUT_MINIMUM_AGE?.trim();
  if (!raw) return 18;
  if (!/^\d+$/.test(raw)) return null;
  const parsed = Number(raw);
  return Number.isSafeInteger(parsed) && parsed >= 18 && parsed <= 99
    ? parsed
    : null;
}

/** Completed years from a date-only birth date, in UTC. */
export function completedYearsAt(dateOfBirth: Date, now: Date): number {
  let years = now.getUTCFullYear() - dateOfBirth.getUTCFullYear();
  const beforeBirthday =
    now.getUTCMonth() < dateOfBirth.getUTCMonth() ||
    (now.getUTCMonth() === dateOfBirth.getUTCMonth() &&
      now.getUTCDate() < dateOfBirth.getUTCDate());
  if (beforeBirthday) years -= 1;
  return years;
}

/**
 * The countries a payout destination may name. It defaults to the one
 * corridor the provider has actually been verified for — Ghanaian cedi —
 * and widens only when operations explicitly list more, after the provider
 * confirms them. An unparseable list disables destinations entirely rather
 * than opening every country.
 */
export function readPayoutSupportedCountries(
  env: NodeJS.ProcessEnv = process.env,
): string[] | null {
  const raw = env.PAYOUT_SUPPORTED_COUNTRIES?.trim();
  if (!raw) return ['GH'];
  const countries = [
    ...new Set(
      raw
        .split(',')
        .map((country) => country.trim().toUpperCase())
        .filter((country) => /^[A-Z]{2}$/.test(country)),
    ),
  ];
  return countries.length > 0 ? countries : null;
}

@Injectable()
export class CreatorWithdrawalsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly earnings: CreatorEarningsService,
    private readonly fxProvider: FxQuoteProvider,
    private readonly payoutProvider: BankPayoutProvider,
    @Optional()
    private readonly settlementSink: PayoutSettlementSink = new DisabledPayoutSettlementSink(),
    // Optional so a spec that builds this by hand need not supply it.
    @Optional()
    private readonly delivery?: DeliveryService,
  ) {}

  policy(): CreatorWithdrawalPolicy {
    return readCreatorWithdrawalPolicy();
  }

  /**
   * A provider quote is only as good as its shape: anything off — a currency
   * that does not match the destination, a non-positive amount, an expired
   * quote — would corrupt the withdrawal's fiat figure, so the quote is
   * refused rather than trusted.
   */
  private assertQuoteUsable(quote: FxQuoteResult, currency: string): void {
    if (
      quote.currency !== currency ||
      !/^[A-Z]{3}$/.test(quote.currency) ||
      !quote.providerCode.trim() ||
      quote.providerCode.length > 40 ||
      (quote.providerQuoteRef?.length ?? 0) > 255 ||
      quote.targetAmountMinor <= 0n ||
      quote.targetAmountMinor > MAX_POSTGRES_BIGINT ||
      quote.rateNumerator <= 0n ||
      quote.rateNumerator > MAX_POSTGRES_BIGINT ||
      quote.rateDenominator <= 0n ||
      quote.rateDenominator > MAX_POSTGRES_BIGINT ||
      !Number.isFinite(quote.expiresAt.getTime()) ||
      quote.expiresAt <= new Date() ||
      quote.expiresAt.getTime() > Date.now() + MAX_QUOTE_LIFETIME_MS
    ) {
      throw new BadRequestException(
        'The FX provider returned an invalid quote.',
      );
    }
  }

  /**
   * What a withdrawal of [coinAmount] coins to [destinationId] would pay out,
   * without reserving anything. The estimate the withdrawal request itself
   * shows is priced again at submission, so this is advisory: it exists so
   * the app can disclose the payout amount, fees included, before the
   * creator commits. It passes the same eligibility gates as the request so
   * it never shows a number a request would refuse.
   */
  async quoteWithdrawal(input: {
    creatorId: string;
    destinationId: string;
    coinAmount: number;
  }) {
    const policy = this.policy();
    if (!policy.enabled || policy.minimumCoins === null) {
      throw new ServiceUnavailableException(
        'Creator withdrawals are not enabled.',
      );
    }
    if (
      !Number.isSafeInteger(input.coinAmount) ||
      input.coinAmount <= 0 ||
      input.coinAmount > MAX_POSTGRES_INT ||
      input.coinAmount < policy.minimumCoins
    ) {
      throw new BadRequestException(
        'The withdrawal amount is below the configured minimum or invalid.',
      );
    }
    if (!this.fxProvider.isConfigured()) {
      throw new ServiceUnavailableException(
        'No foreign-exchange quote provider has been configured.',
      );
    }

    const minimumAge = readPayoutMinimumAge();
    if (minimumAge === null) {
      throw new ServiceUnavailableException(
        'Payout eligibility is not configured.',
      );
    }
    const profile = await this.prisma.userProfile.findUnique({
      where: { userId: input.creatorId },
      select: { dateOfBirth: true },
    });
    if (
      !profile?.dateOfBirth ||
      completedYearsAt(profile.dateOfBirth, new Date()) < minimumAge
    ) {
      throw new ForbiddenException(
        'Creator payouts are not available to this account.',
      );
    }

    const destination = await this.prisma.payoutDestination.findFirst({
      where: {
        id: input.destinationId,
        creatorId: input.creatorId,
        status: PayoutDestinationStatus.ACTIVE,
      },
    });
    if (!destination) {
      throw new NotFoundException(
        'An active payout destination was not found.',
      );
    }
    // A destination captured through the provider's hosted payout
    // destination flow lives on the creator's connected account, and paying
    // it means transferring the creator's share to that account first —
    // the Connect payout leg, which is not built. Refusing here keeps the
    // reservation, attempt and ledger semantics exactly as they are until
    // that leg exists.
    if (destination.connectedAccountId) {
      throw new BadRequestException(
        'Payouts to self-recorded payout methods are not available yet.',
      );
    }

    const quote = await this.fxProvider.quote({
      creatorId: input.creatorId,
      coinAmount: input.coinAmount,
      targetCurrency: destination.currency,
    });
    this.assertQuoteUsable(quote, destination.currency);

    return {
      currency: quote.currency,
      fiatAmountMinor: quote.targetAmountMinor.toString(),
      rateNumerator: quote.rateNumerator.toString(),
      rateDenominator: quote.rateDenominator.toString(),
      expiresAt: quote.expiresAt.toISOString(),
    };
  }

  async request(input: {
    creatorId: string;
    destinationId: string;
    coinAmount: number;
    idempotencyKey: string;
  }) {
    const withdrawal = await this.requestWithdrawal(input);
    return this.autoSubmitAfterRequest(withdrawal);
  }

  private async requestWithdrawal(input: {
    creatorId: string;
    destinationId: string;
    coinAmount: number;
    idempotencyKey: string;
  }) {
    const policy = this.policy();
    if (!policy.enabled || policy.minimumCoins === null) {
      throw new ServiceUnavailableException(
        'Creator withdrawals are not enabled.',
      );
    }
    if (
      !Number.isSafeInteger(input.coinAmount) ||
      input.coinAmount <= 0 ||
      input.coinAmount > MAX_POSTGRES_INT ||
      input.coinAmount < policy.minimumCoins
    ) {
      throw new BadRequestException(
        'The withdrawal amount is below the configured minimum or invalid.',
      );
    }
    if (!input.idempotencyKey.trim() || input.idempotencyKey.length > 160) {
      throw new BadRequestException(
        'A valid withdrawal idempotency key is required.',
      );
    }

    const minimumAge = readPayoutMinimumAge();
    if (minimumAge === null) {
      throw new ServiceUnavailableException(
        'Payout eligibility is not configured.',
      );
    }
    const profile = await this.prisma.userProfile.findUnique({
      where: { userId: input.creatorId },
      select: { dateOfBirth: true },
    });
    if (
      !profile?.dateOfBirth ||
      completedYearsAt(profile.dateOfBirth, new Date()) < minimumAge
    ) {
      throw new ForbiddenException(
        'Creator payouts are not available to this account.',
      );
    }

    const existing = await this.prisma.creatorWithdrawal.findUnique({
      where: { idempotencyKey: input.idempotencyKey },
    });
    if (existing) {
      if (
        existing.creatorId !== input.creatorId ||
        existing.destinationId !== input.destinationId ||
        existing.coinAmount !== input.coinAmount
      ) {
        throw new ConflictException(
          'The withdrawal idempotency key was already used for another request.',
        );
      }
      return existing;
    }

    if (!this.fxProvider.isConfigured()) {
      throw new ServiceUnavailableException(
        'No foreign-exchange quote provider has been configured.',
      );
    }

    const destination = await this.prisma.payoutDestination.findFirst({
      where: {
        id: input.destinationId,
        creatorId: input.creatorId,
        status: PayoutDestinationStatus.ACTIVE,
      },
    });
    if (!destination) {
      throw new NotFoundException(
        'An active payout destination was not found.',
      );
    }
    // A destination captured through the provider's hosted payout
    // destination flow lives on the creator's connected account, and paying
    // it means transferring the creator's share to that account first —
    // the Connect payout leg, which is not built. Refusing here keeps the
    // reservation, attempt and ledger semantics exactly as they are until
    // that leg exists.
    if (destination.connectedAccountId) {
      throw new BadRequestException(
        'Payouts to self-recorded payout methods are not available yet.',
      );
    }

    const quote = await this.fxProvider.quote({
      creatorId: input.creatorId,
      coinAmount: input.coinAmount,
      targetCurrency: destination.currency,
    });
    const now = new Date();
    this.assertQuoteUsable(quote, destination.currency);

    const reservation = await this.earnings.reserve({
      creatorId: input.creatorId,
      amount: input.coinAmount,
      idempotencyKey: `withdrawal:${input.idempotencyKey}`,
      expiresAt: quote.expiresAt,
      actorId: input.creatorId,
      now,
    });

    if (
      reservation.status !== CreatorEarningReservationStatus.ACTIVE ||
      !reservation.expiresAt ||
      reservation.expiresAt <= now
    ) {
      throw new ConflictException(
        'The earnings reservation has expired or is no longer active.',
      );
    }
    const quoteExpiresAt =
      reservation.expiresAt < quote.expiresAt
        ? reservation.expiresAt
        : quote.expiresAt;

    const autoApproval = readCreatorWithdrawalAutoApprovalPolicy();

    return this.prisma.$transaction(async (tx) => {
      // The velocity gate counts withdrawals that concurrent requests are
      // about to create, so the risk decision runs inside this transaction
      // behind a per-creator advisory lock: two simultaneous requests
      // serialize, and the second one counts the first one's withdrawal.
      // Without the lock both count the same past and both slip past the
      // review gate.
      if (autoApproval.enabled) {
        await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtextextended(${`creator-withdrawal-auto-approval:${input.creatorId}`}, 0))`;
      }
      const riskCodes = autoApproval.enabled
        ? await this.evaluateWithdrawalRisk({
            tx,
            creatorId: input.creatorId,
            coinAmount: input.coinAmount,
            destinationCreatedAt: destination.createdAt,
            now,
          })
        : [];
      const autoApproved = autoApproval.enabled && riskCodes.length === 0;
      const fxQuote = await tx.fxQuote.create({
        data: {
          creatorId: input.creatorId,
          coinAmount: input.coinAmount,
          targetCurrency: destination.currency,
          targetAmountMinor: quote.targetAmountMinor,
          rateNumerator: quote.rateNumerator,
          rateDenominator: quote.rateDenominator,
          providerCode: quote.providerCode,
          providerQuoteRef: quote.providerQuoteRef,
          expiresAt: quoteExpiresAt,
        },
      });
      const withdrawal = await tx.creatorWithdrawal.create({
        data: {
          creatorId: input.creatorId,
          reservationId: reservation.id,
          destinationId: destination.id,
          fxQuoteId: fxQuote.id,
          idempotencyKey: input.idempotencyKey,
          coinAmount: input.coinAmount,
          currency: destination.currency,
          fiatAmountMinor: quote.targetAmountMinor,
          status: autoApproved ? CreatorWithdrawalStatus.APPROVED : undefined,
          autoApprovedAt: autoApproved ? now : null,
          riskCodes: riskCodes.length > 0 ? riskCodes.join(',') : null,
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId: input.creatorId,
          eventType: 'CREATOR_WITHDRAWAL_REQUESTED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: withdrawal.id,
          requestId: input.idempotencyKey,
          metadata: {
            coinAmount: input.coinAmount,
            currency: destination.currency,
            fiatAmountMinor: quote.targetAmountMinor.toString(),
            fxQuoteId: fxQuote.id,
            reservationId: reservation.id,
          },
        },
      });
      if (autoApproved) {
        await tx.financialAuditEvent.create({
          data: {
            actorId: input.creatorId,
            eventType: 'CREATOR_WITHDRAWAL_AUTO_APPROVED',
            subjectType: 'CREATOR_WITHDRAWAL',
            subjectId: withdrawal.id,
            requestId: input.idempotencyKey,
            metadata: {
              coinAmount: input.coinAmount,
              currency: destination.currency,
              fiatAmountMinor: quote.targetAmountMinor.toString(),
              fxQuoteId: fxQuote.id,
              reservationId: reservation.id,
            },
          },
        });
      } else if (riskCodes.length > 0) {
        await tx.financialAuditEvent.create({
          data: {
            actorId: input.creatorId,
            eventType: 'CREATOR_WITHDRAWAL_FLAGGED_FOR_REVIEW',
            subjectType: 'CREATOR_WITHDRAWAL',
            subjectId: withdrawal.id,
            requestId: input.idempotencyKey,
            metadata: { riskCodes },
          },
        });
      }
      return withdrawal;
    });
  }

  /**
   * A clean auto-approved withdrawal goes straight to the payout provider in
   * the same request. Anything the policy, provider or persistence blocks is
   * left in its current state for the operator surface or webhook
   * reconciliation to finish; the creator is never shown a broken request.
   */
  private async autoSubmitAfterRequest<
    T extends { id: string; status: CreatorWithdrawalStatus },
  >(withdrawal: T) {
    if (withdrawal.status !== CreatorWithdrawalStatus.APPROVED) {
      return withdrawal;
    }
    if (
      !readCreatorPayoutSubmissionPolicy().enabled ||
      !this.payoutProvider.isConfigured()
    ) {
      return withdrawal;
    }
    try {
      await this.submitApproved(withdrawal.id);
    } catch {
      return this.reloadWithdrawalOrSelf(withdrawal);
    }
    return this.reloadWithdrawalOrSelf(withdrawal);
  }

  private async reloadWithdrawalOrSelf<T extends { id: string }>(
    withdrawal: T,
  ) {
    const current = await this.prisma.creatorWithdrawal.findUnique({
      where: { id: withdrawal.id },
    });
    return current ?? withdrawal;
  }

  /**
   * Rule-based review gate for auto-approval. Every threshold is operator
   * configured; unset thresholds disable their signal entirely.
   */
  private async evaluateWithdrawalRisk(input: {
    tx: Prisma.TransactionClient;
    creatorId: string;
    coinAmount: number;
    destinationCreatedAt: Date;
    now: Date;
  }): Promise<string[]> {
    const autoApproval = readCreatorWithdrawalAutoApprovalPolicy();
    const codes: string[] = [];
    if (
      autoApproval.reviewMaxCoins !== null &&
      input.coinAmount > autoApproval.reviewMaxCoins
    ) {
      codes.push('AMOUNT_ABOVE_REVIEW_CAP');
    }
    if (
      autoApproval.reviewNewDestinationMinutes !== null &&
      input.now.getTime() - input.destinationCreatedAt.getTime() <
        autoApproval.reviewNewDestinationMinutes * 60_000
    ) {
      codes.push('NEW_PAYOUT_DESTINATION');
    }
    if (
      autoApproval.reviewMaxPerWindow !== null &&
      autoApproval.reviewWindowHours !== null
    ) {
      const prior = await input.tx.creatorWithdrawal.count({
        where: {
          creatorId: input.creatorId,
          requestedAt: {
            gte: new Date(
              input.now.getTime() - autoApproval.reviewWindowHours * 3_600_000,
            ),
          },
        },
      });
      if (prior >= autoApproval.reviewMaxPerWindow) {
        codes.push('WITHDRAWAL_VELOCITY');
      }
    }
    if (autoApproval.reviewMinAccountAgeDays !== null) {
      const creator = await input.tx.user.findUnique({
        where: { id: input.creatorId },
        select: { createdAt: true },
      });
      if (
        !creator ||
        input.now.getTime() - creator.createdAt.getTime() <
          autoApproval.reviewMinAccountAgeDays * 86_400_000
      ) {
        codes.push('YOUNG_CREATOR_ACCOUNT');
      }
    }
    return codes;
  }

  /**
   * First-person approval request. The withdrawal remains REQUESTED/UNDER_REVIEW;
   * this records the initiating administrator but does not approve or submit it.
   */
  async requestApproval(input: {
    withdrawalId: string;
    actorId: string;
    requestId: string;
  }) {
    return this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "CreatorWithdrawal" WHERE id = ${input.withdrawalId}::uuid FOR UPDATE`;
      const withdrawal = await tx.creatorWithdrawal.findUnique({
        where: { id: input.withdrawalId },
      });
      if (!withdrawal) {
        throw new NotFoundException('Creator withdrawal not found.');
      }
      if (withdrawal.approvalRequestId) {
        if (
          withdrawal.approvalRequestId === input.requestId &&
          withdrawal.approvalRequestedById === input.actorId
        ) {
          return withdrawal;
        }
        throw new ConflictException(
          'A dual-control approval request is already pending.',
        );
      }
      if (
        withdrawal.status !== CreatorWithdrawalStatus.REQUESTED &&
        withdrawal.status !== CreatorWithdrawalStatus.UNDER_REVIEW
      ) {
        throw new ConflictException(
          'This withdrawal cannot enter approval from its current state.',
        );
      }

      const requestedAt = new Date();
      const updated = await tx.creatorWithdrawal.update({
        where: { id: withdrawal.id },
        data: {
          approvalRequestId: input.requestId,
          approvalRequestedById: input.actorId,
          approvalRequestedAt: requestedAt,
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId: input.actorId,
          eventType: 'CREATOR_WITHDRAWAL_APPROVAL_REQUESTED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: withdrawal.id,
          requestId: input.requestId,
          metadata: {
            priorStatus: withdrawal.status,
            requiresDifferentAdministrator: true,
          },
        },
      });
      return updated;
    });
  }

  /**
   * Second-person approval. The request key and distinct actor are both checked
   * while holding the withdrawal row lock, so concurrent approvals serialize.
   */
  async approve(withdrawalId: string, actorId: string, requestId: string) {
    return this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "CreatorWithdrawal" WHERE id = ${withdrawalId}::uuid FOR UPDATE`;
      const withdrawal = await tx.creatorWithdrawal.findUnique({
        where: { id: withdrawalId },
      });
      if (!withdrawal) {
        throw new NotFoundException('Creator withdrawal not found.');
      }
      if (
        withdrawal.status === CreatorWithdrawalStatus.APPROVED &&
        withdrawal.approvalRequestId === requestId &&
        withdrawal.approvedById === actorId
      ) {
        return withdrawal;
      }
      if (
        withdrawal.status !== CreatorWithdrawalStatus.REQUESTED &&
        withdrawal.status !== CreatorWithdrawalStatus.UNDER_REVIEW
      ) {
        throw new ConflictException(
          'This withdrawal cannot be approved from its current state.',
        );
      }
      if (
        !withdrawal.approvalRequestId ||
        withdrawal.approvalRequestId !== requestId ||
        !withdrawal.approvalRequestedById
      ) {
        throw new ConflictException(
          'A matching dual-control approval request is required.',
        );
      }
      if (withdrawal.approvalRequestedById === actorId) {
        throw new ConflictException(
          'The administrator who requested approval cannot approve the same withdrawal.',
        );
      }

      const approvedAt = new Date();
      const approved = await tx.creatorWithdrawal.update({
        where: { id: withdrawal.id },
        data: {
          status: CreatorWithdrawalStatus.APPROVED,
          approvedAt,
          approvedById: actorId,
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId,
          eventType: 'CREATOR_WITHDRAWAL_APPROVED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: withdrawal.id,
          requestId,
          metadata: {
            approvalRequestedById: withdrawal.approvalRequestedById,
            approvedById: actorId,
            approvalRequestId: requestId,
          },
        },
      });
      return approved;
    });
  }

  /**
   * Re-prices a withdrawal whose FX quote expired before submission.
   * Bachs quotes last 30 seconds, so a withdrawal waiting on dual-control
   * approval outlives its quote; submission then refuses it for good. This
   * is the deliberate, non-silent way out: an explicit operator action that
   * prices the same coins afresh, re-reserves them inside one transaction —
   * if the earnings no longer cover the amount, nothing changes and the
   * withdrawal keeps its expired quote for cancellation — swaps the fiat
   * figure for the new quote's, and records both figures in the audit
   * trail. The creator sees the new amount through the ordinary withdrawal
   * views; nothing is re-priced automatically and no payout is submitted.
   */
  async requoteExpiredWithdrawal(input: {
    withdrawalId: string;
    actorId: string;
    requestId: string;
  }) {
    if (!this.fxProvider.isConfigured()) {
      throw new ServiceUnavailableException(
        'No foreign-exchange quote provider has been configured.',
      );
    }

    const stale = await this.prisma.creatorWithdrawal.findUnique({
      where: { id: input.withdrawalId },
      select: { creatorId: true, coinAmount: true, currency: true },
    });
    if (!stale) {
      throw new NotFoundException('Creator withdrawal not found.');
    }

    const quote = await this.fxProvider.quote({
      creatorId: stale.creatorId,
      coinAmount: stale.coinAmount,
      targetCurrency: stale.currency,
    });
    this.assertQuoteUsable(quote, stale.currency);

    return this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "CreatorWithdrawal" WHERE id = ${input.withdrawalId}::uuid FOR UPDATE`;
      const withdrawal = await tx.creatorWithdrawal.findUnique({
        where: { id: input.withdrawalId },
        include: {
          fxQuote: true,
          reservation: true,
          destination: { select: { status: true } },
          attempts: { select: { status: true } },
        },
      });
      if (!withdrawal) {
        throw new NotFoundException('Creator withdrawal not found.');
      }
      if (
        withdrawal.status !== CreatorWithdrawalStatus.REQUESTED &&
        withdrawal.status !== CreatorWithdrawalStatus.UNDER_REVIEW &&
        withdrawal.status !== CreatorWithdrawalStatus.APPROVED
      ) {
        throw new ConflictException(
          'Only a withdrawal that has not been submitted can be re-quoted.',
        );
      }
      if (
        withdrawal.fxQuote.status !== FxQuoteStatus.ACTIVE ||
        withdrawal.fxQuote.expiresAt > new Date()
      ) {
        throw new ConflictException(
          'Only a withdrawal with an expired FX quote can be re-quoted.',
        );
      }
      if (
        withdrawal.destination.status !== PayoutDestinationStatus.ACTIVE ||
        withdrawal.attempts.some(
          (attempt) =>
            attempt.status === PayoutAttemptStatus.CREATED ||
            attempt.status === PayoutAttemptStatus.SUBMITTED ||
            attempt.status === PayoutAttemptStatus.UNKNOWN,
        )
      ) {
        throw new ConflictException(
          'The withdrawal destination or payout state does not allow a re-quote.',
        );
      }
      if (
        withdrawal.reservation.status !== CreatorEarningReservationStatus.ACTIVE
      ) {
        throw new ConflictException(
          'The earnings reservation is no longer active; manual reconciliation is required.',
        );
      }

      const now = new Date();
      // The expired reservation no longer counts against availability, so
      // another withdrawal may have claimed the same coins while this one
      // waited: release it and re-reserve from scratch rather than extend
      // it, which could over-commit earnings that are no longer free.
      await tx.creatorEarningReservation.update({
        where: { id: withdrawal.reservationId },
        data: {
          status: CreatorEarningReservationStatus.RELEASED,
          finalizedAt: now,
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId: input.actorId,
          eventType: 'CREATOR_EARNINGS_RESERVATION_RELEASED',
          subjectType: 'CREATOR_EARNING_RESERVATION',
          subjectId: withdrawal.reservationId,
          requestId: input.requestId,
          metadata: {
            reason: 'FX_QUOTE_EXPIRED_REQUOTE',
            amount: withdrawal.reservation.amount,
            withdrawalId: withdrawal.id,
          },
        },
      });
      const reservation = await this.earnings.reserveWithinTransaction(tx, {
        creatorId: withdrawal.creatorId,
        amount: withdrawal.coinAmount,
        idempotencyKey: `withdrawal-requote:${withdrawal.id}:${withdrawal.fxQuoteId}`,
        expiresAt: quote.expiresAt,
        actorId: input.actorId,
        now,
      });
      await tx.fxQuote.update({
        where: { id: withdrawal.fxQuoteId },
        data: { status: FxQuoteStatus.EXPIRED },
      });
      const fxQuote = await tx.fxQuote.create({
        data: {
          creatorId: withdrawal.creatorId,
          coinAmount: withdrawal.coinAmount,
          targetCurrency: withdrawal.currency,
          targetAmountMinor: quote.targetAmountMinor,
          rateNumerator: quote.rateNumerator,
          rateDenominator: quote.rateDenominator,
          providerCode: quote.providerCode,
          providerQuoteRef: quote.providerQuoteRef,
          expiresAt: quote.expiresAt,
        },
      });
      const updated = await tx.creatorWithdrawal.update({
        where: { id: withdrawal.id },
        data: {
          reservationId: reservation.id,
          fxQuoteId: fxQuote.id,
          fiatAmountMinor: quote.targetAmountMinor,
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId: input.actorId,
          eventType: 'CREATOR_WITHDRAWAL_REQUOTED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: withdrawal.id,
          requestId: input.requestId,
          metadata: {
            priorFxQuoteId: withdrawal.fxQuoteId,
            newFxQuoteId: fxQuote.id,
            priorFiatAmountMinor: withdrawal.fiatAmountMinor.toString(),
            newFiatAmountMinor: quote.targetAmountMinor.toString(),
            currency: withdrawal.currency,
            coinAmount: withdrawal.coinAmount,
          },
        },
      });
      return updated;
    });
  }

  /**
   * Operator queue of withdrawals. Defaults to everything still in flight;
   * finalized withdrawals are listed only when explicitly asked for.
   */
  async listForOperators(input: {
    status?: string;
    flagged?: boolean;
    limit?: number;
    actorId: string;
  }) {
    const limit = input.limit ?? 100;
    if (!Number.isSafeInteger(limit) || limit < 1 || limit > 500) {
      throw new BadRequestException('limit must be between 1 and 500.');
    }
    const validStatuses = Object.values(CreatorWithdrawalStatus) as string[];
    if (input.status && !validStatuses.includes(input.status)) {
      throw new BadRequestException('status is not a withdrawal status.');
    }
    const where: {
      status: { in: CreatorWithdrawalStatus[] };
      riskCodes?: { not: null };
    } = {
      status: {
        in: input.status
          ? [input.status as CreatorWithdrawalStatus]
          : [
              CreatorWithdrawalStatus.REQUESTED,
              CreatorWithdrawalStatus.UNDER_REVIEW,
              CreatorWithdrawalStatus.APPROVED,
              CreatorWithdrawalStatus.PROCESSING,
            ],
      },
    };
    if (input.flagged) {
      where.riskCodes = { not: null };
    }

    const rows = await this.prisma.creatorWithdrawal.findMany({
      where,
      orderBy: { requestedAt: 'desc' },
      take: limit,
      select: {
        id: true,
        creatorId: true,
        status: true,
        riskCodes: true,
        autoApprovedAt: true,
        coinAmount: true,
        currency: true,
        fiatAmountMinor: true,
        requestedAt: true,
        approvedAt: true,
        completedAt: true,
        failureCode: true,
        approvalRequestedById: true,
        approvedById: true,
        destination: {
          select: {
            providerCode: true,
            countryCode: true,
            currency: true,
            accountLast4: true,
          },
        },
        _count: {
          select: { attempts: true },
        },
      },
    });

    await this.prisma.financialAuditEvent.create({
      data: {
        actorId: input.actorId,
        eventType: 'CREATOR_WITHDRAWAL_QUEUE_VIEWED',
        subjectType: 'CREATOR_WITHDRAWAL_QUEUE',
        subjectId: input.actorId,
        metadata: {
          status: input.status ?? 'OPEN',
          flaggedOnly: input.flagged === true,
          returned: rows.length,
        },
      },
    });

    return rows.map((row) => ({
      ...row,
      fiatAmountMinor: row.fiatAmountMinor.toString(),
    }));
  }

  /**
   * Operator cancellation of a withdrawal that cannot proceed, e.g. its FX
   * quote expired after dual-control approval. Releases the reservation the
   * same way a provider rejection does; a submitted payout must still be
   * reconciled before the withdrawal can be cancelled.
   */
  async cancelByOperator(
    withdrawalId: string,
    actorId: string,
    requestId: string,
  ) {
    const cancelled = await this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "CreatorWithdrawal" WHERE id = ${withdrawalId}::uuid FOR UPDATE`;
      const withdrawal = await tx.creatorWithdrawal.findUnique({
        where: { id: withdrawalId },
      });
      if (!withdrawal) {
        throw new NotFoundException('Creator withdrawal not found.');
      }
      if (
        withdrawal.status === CreatorWithdrawalStatus.FAILED &&
        withdrawal.failureCode === 'OPERATOR_CANCELLED'
      ) {
        return withdrawal;
      }
      if (
        withdrawal.status !== CreatorWithdrawalStatus.REQUESTED &&
        withdrawal.status !== CreatorWithdrawalStatus.UNDER_REVIEW &&
        withdrawal.status !== CreatorWithdrawalStatus.APPROVED
      ) {
        throw new ConflictException(
          'Only a requested or approved withdrawal can be cancelled; a submitted payout must be reconciled first.',
        );
      }
      const unresolved = await tx.payoutAttempt.findFirst({
        where: {
          withdrawalId: withdrawal.id,
          status: {
            in: [
              PayoutAttemptStatus.CREATED,
              PayoutAttemptStatus.SUBMITTED,
              PayoutAttemptStatus.UNKNOWN,
            ],
          },
        },
        select: { id: true },
      });
      if (unresolved) {
        throw new ConflictException(
          'An existing payout attempt must be reconciled before the withdrawal can be cancelled.',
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
          'The earnings reservation is no longer active; manual reconciliation is required.',
        );
      }

      const completedAt = new Date();
      const cancelled = await tx.creatorWithdrawal.update({
        where: { id: withdrawal.id },
        data: {
          status: CreatorWithdrawalStatus.FAILED,
          completedAt,
          failureCode: 'OPERATOR_CANCELLED',
        },
      });
      await tx.creatorEarningReservation.update({
        where: { id: reservation.id },
        data: {
          status: CreatorEarningReservationStatus.RELEASED,
          finalizedAt: completedAt,
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId,
          eventType: 'CREATOR_WITHDRAWAL_CANCELLED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: withdrawal.id,
          requestId,
          metadata: {
            priorStatus: withdrawal.status,
            reservationId: reservation.id,
          },
        },
      });
      await tx.financialAuditEvent.create({
        data: {
          actorId: withdrawal.creatorId,
          eventType: 'CREATOR_EARNINGS_RESERVATION_RELEASED',
          subjectType: 'CREATOR_EARNING_RESERVATION',
          subjectId: reservation.id,
          metadata: {
            amount: reservation.amount,
            withdrawalId: withdrawal.id,
            reason: 'OPERATOR_CANCELLED',
          },
        },
      });
      return cancelled;
    });
    this.tellFinalized(cancelled.creatorId, cancelled.id);
    return cancelled;
  }

  /** Tells the creator's open app a request of theirs is finished; the
   * notifications list picks it up from the withdrawal row either way. */
  private tellFinalized(creatorId: string, withdrawalId: string): void {
    this.delivery?.tell(creatorId, {
      type: 'notification.new',
      kind: 'withdrawal',
      withdrawalId,
    });
  }

  /**
   * Read-only preflight for an operator. It deliberately does not reserve,
   * create attempts, consume FX quotes or call the payout provider.
   */
  async getSubmissionReadinessForOperator(
    withdrawalId: string,
    actorId: string,
    now = new Date(),
  ) {
    const withdrawal = await this.prisma.creatorWithdrawal.findUnique({
      where: { id: withdrawalId },
      select: {
        id: true,
        creatorId: true,
        coinAmount: true,
        currency: true,
        fiatAmountMinor: true,
        status: true,
        approvalRequestId: true,
        approvalRequestedById: true,
        approvalRequestedAt: true,
        approvedById: true,
        approvedAt: true,
        autoApprovedAt: true,
        destination: {
          select: {
            creatorId: true,
            status: true,
            providerCode: true,
            providerUsable: true,
            currency: true,
            countryCode: true,
          },
        },
        fxQuote: {
          select: {
            creatorId: true,
            coinAmount: true,
            targetCurrency: true,
            targetAmountMinor: true,
            status: true,
            expiresAt: true,
          },
        },
        reservation: {
          select: {
            status: true,
          },
        },
        attempts: {
          select: {
            status: true,
          },
        },
      },
    });
    if (!withdrawal) {
      throw new NotFoundException('Creator withdrawal not found.');
    }

    const withdrawalPolicy = this.policy();
    const submissionPolicy = readCreatorPayoutSubmissionPolicy();
    const blockers: string[] = [];

    if (!submissionPolicy.enabled) {
      blockers.push('PAYOUT_SUBMISSIONS_DISABLED');
    }
    if (!withdrawalPolicy.enabled) {
      blockers.push('CREATOR_WITHDRAWALS_DISABLED');
    }
    if (withdrawalPolicy.minimumCoins === null) {
      blockers.push('WITHDRAWAL_MINIMUM_NOT_CONFIGURED');
    }
    if (!this.payoutProvider.isConfigured()) {
      blockers.push('BANK_PAYOUT_PROVIDER_NOT_CONFIGURED');
    }
    if (withdrawal.status !== CreatorWithdrawalStatus.APPROVED) {
      blockers.push('WITHDRAWAL_NOT_APPROVED');
    }
    if (
      !withdrawal.autoApprovedAt &&
      (!withdrawal.approvalRequestId ||
        !withdrawal.approvalRequestedById ||
        !withdrawal.approvalRequestedAt ||
        !withdrawal.approvedById ||
        !withdrawal.approvedAt ||
        withdrawal.approvalRequestedById === withdrawal.approvedById)
    ) {
      blockers.push('DUAL_CONTROL_APPROVAL_INCOMPLETE');
    }
    if (
      withdrawalPolicy.minimumCoins !== null &&
      withdrawal.coinAmount < withdrawalPolicy.minimumCoins
    ) {
      blockers.push('BELOW_WITHDRAWAL_MINIMUM');
    }
    if (
      withdrawal.destination.status !== PayoutDestinationStatus.ACTIVE ||
      withdrawal.destination.creatorId !== withdrawal.creatorId
    ) {
      blockers.push('PAYOUT_DESTINATION_INVALID');
    }
    if (
      withdrawal.destination.providerCode !== this.payoutProvider.providerCode
    ) {
      blockers.push('PAYOUT_PROVIDER_MISMATCH');
    }
    if (withdrawal.destination.currency !== withdrawal.currency) {
      blockers.push('PAYOUT_DESTINATION_CURRENCY_MISMATCH');
    }
    const supportedCountries = readPayoutSupportedCountries();
    if (
      supportedCountries === null ||
      !supportedCountries.includes(
        withdrawal.destination.countryCode.toUpperCase(),
      )
    ) {
      blockers.push('PAYOUT_COUNTRY_UNSUPPORTED');
    }
    if (
      withdrawal.destination.providerCode === BACHS_PROVIDER_CODE &&
      withdrawal.destination.providerUsable !== true
    ) {
      blockers.push('PAYOUT_DESTINATION_NOT_PROVIDER_CLEARED');
    }
    if (
      withdrawal.fxQuote.creatorId !== withdrawal.creatorId ||
      withdrawal.fxQuote.coinAmount !== withdrawal.coinAmount ||
      withdrawal.fxQuote.targetCurrency !== withdrawal.currency ||
      withdrawal.fxQuote.targetAmountMinor !== withdrawal.fiatAmountMinor ||
      withdrawal.fxQuote.status !== FxQuoteStatus.ACTIVE ||
      withdrawal.fxQuote.expiresAt <= now
    ) {
      blockers.push('FX_QUOTE_INVALID_OR_EXPIRED');
    }
    if (
      withdrawal.reservation.status !== CreatorEarningReservationStatus.ACTIVE
    ) {
      blockers.push('EARNINGS_RESERVATION_NOT_ACTIVE');
    }
    if (
      withdrawal.attempts.some(
        (attempt) =>
          attempt.status === PayoutAttemptStatus.CREATED ||
          attempt.status === PayoutAttemptStatus.SUBMITTED ||
          attempt.status === PayoutAttemptStatus.UNKNOWN,
      )
    ) {
      blockers.push('PAYOUT_ATTEMPT_REQUIRES_RECONCILIATION');
    }

    const ready = blockers.length === 0;
    const result = {
      withdrawalId: withdrawal.id,
      ready,
      blockers,
      coinAmount: withdrawal.coinAmount,
      currency: withdrawal.currency,
      fiatAmountMinor: withdrawal.fiatAmountMinor.toString(),
      checkedAt: now.toISOString(),
    };

    await this.prisma.financialAuditEvent.create({
      data: {
        actorId,
        eventType: 'CREATOR_PAYOUT_SUBMISSION_PREFLIGHT_VIEWED',
        subjectType: 'CREATOR_WITHDRAWAL',
        subjectId: withdrawal.id,
        metadata: {
          ready,
          blockerCodes: blockers,
        },
      },
    });

    return result;
  }

  /**
   * Submits only an approved withdrawal. A provider timeout is UNKNOWN, never
   * treated as a definite failure and never blindly retried.
   */
  async submitApproved(withdrawalId: string) {
    if (!readCreatorPayoutSubmissionPolicy().enabled) {
      throw new ServiceUnavailableException(
        'Creator payout submissions are disabled by server policy.',
      );
    }

    const policy = this.policy();
    if (!policy.enabled) {
      throw new ServiceUnavailableException(
        'Creator withdrawals are not enabled.',
      );
    }

    if (!this.payoutProvider.isConfigured()) {
      throw new ServiceUnavailableException(
        'No bank payout provider has been configured.',
      );
    }

    const prepared = await this.prisma.$transaction(async (tx) => {
      // Serialize submission with new reservations across the quote expiry boundary.
      await tx.$queryRaw`SELECT w.id FROM "CreatorWithdrawal" w
        JOIN "User" u ON u.id = w."creatorId"
        WHERE w.id = ${withdrawalId}::uuid FOR UPDATE OF w, u`;
      const withdrawal = await tx.creatorWithdrawal.findUnique({
        where: { id: withdrawalId },
        include: {
          destination: true,
          fxQuote: true,
          attempts: true,
          reservation: true,
        },
      });
      if (!withdrawal) {
        throw new NotFoundException('Creator withdrawal not found.');
      }
      if (withdrawal.status !== CreatorWithdrawalStatus.APPROVED) {
        throw new ConflictException(
          'Only an approved withdrawal can be submitted.',
        );
      }
      if (
        !withdrawal.autoApprovedAt &&
        (!withdrawal.approvalRequestId ||
          !withdrawal.approvalRequestedById ||
          !withdrawal.approvalRequestedAt ||
          !withdrawal.approvedById ||
          !withdrawal.approvedAt ||
          withdrawal.approvalRequestedById === withdrawal.approvedById)
      ) {
        throw new ConflictException(
          'A complete dual-control approval by two different administrators is required before payout submission.',
        );
      }
      if (
        withdrawal.reservation.status !== CreatorEarningReservationStatus.ACTIVE
      ) {
        throw new ConflictException(
          'The creator earnings reservation must be active before payout submission.',
        );
      }
      if (
        withdrawal.coinAmount <
          (policy.minimumCoins ?? Number.MAX_SAFE_INTEGER) ||
        withdrawal.destination.status !== PayoutDestinationStatus.ACTIVE ||
        withdrawal.destination.creatorId !== withdrawal.creatorId ||
        withdrawal.fxQuote.creatorId !== withdrawal.creatorId ||
        withdrawal.fxQuote.coinAmount !== withdrawal.coinAmount ||
        withdrawal.fxQuote.targetCurrency !== withdrawal.currency ||
        withdrawal.fxQuote.targetAmountMinor !== withdrawal.fiatAmountMinor ||
        withdrawal.fxQuote.status !== FxQuoteStatus.ACTIVE ||
        withdrawal.fxQuote.expiresAt <= new Date()
      ) {
        throw new ConflictException(
          'The withdrawal destination or FX quote is invalid, expired or consumed.',
        );
      }
      // The readiness preflight and this transaction agree on the same
      // gates, re-evaluated here against the row locked for update: policy
      // lists and verdicts may have changed since the withdrawal was
      // approved, and the approval is not a licence to skip them.
      if (
        withdrawal.destination.providerCode !== this.payoutProvider.providerCode
      ) {
        throw new ConflictException(
          'The withdrawal names a payout provider other than the configured one.',
        );
      }
      if (withdrawal.destination.currency !== withdrawal.currency) {
        throw new ConflictException(
          'The payout destination currency does not match the withdrawal.',
        );
      }
      const supportedCountries = readPayoutSupportedCountries();
      if (
        supportedCountries === null ||
        !supportedCountries.includes(
          withdrawal.destination.countryCode.toUpperCase(),
        )
      ) {
        throw new ConflictException(
          'Payouts are no longer supported in the destination country.',
        );
      }
      if (
        withdrawal.destination.providerCode === BACHS_PROVIDER_CODE &&
        withdrawal.destination.providerUsable !== true
      ) {
        // Bachs reviews every destination and refuses payouts to one it has
        // not cleared. Recording the destination is not the verdict.
        throw new ConflictException(
          'The payout destination has not been cleared by the payout provider yet; submission stays blocked until its review completes.',
        );
      }
      const priorUnresolved = withdrawal.attempts.some(
        (attempt) =>
          attempt.status === PayoutAttemptStatus.CREATED ||
          attempt.status === PayoutAttemptStatus.SUBMITTED ||
          attempt.status === PayoutAttemptStatus.UNKNOWN,
      );
      if (priorUnresolved) {
        throw new ConflictException(
          'An existing payout attempt must be reconciled before another submission.',
        );
      }
      const attempt = await tx.payoutAttempt.create({
        data: {
          withdrawalId: withdrawal.id,
          providerCode: withdrawal.destination.providerCode,
          idempotencyKey: `payout:${withdrawal.id}`,
        },
      });
      await tx.creatorWithdrawal.update({
        where: { id: withdrawal.id },
        data: { status: CreatorWithdrawalStatus.PROCESSING },
      });
      await tx.fxQuote.update({
        where: { id: withdrawal.fxQuoteId },
        data: { status: FxQuoteStatus.CONSUMED },
      });
      return { withdrawal, attempt };
    });

    let result: BankPayoutResult;
    try {
      result = await this.payoutProvider.submit({
        providerCode: prepared.withdrawal.destination.providerCode,
        providerRecipientRef:
          prepared.withdrawal.destination.providerRecipientRef,
        currency: prepared.withdrawal.currency,
        amountMinor: prepared.withdrawal.fiatAmountMinor,
        idempotencyKey: prepared.attempt.idempotencyKey,
        providerQuoteRef:
          prepared.withdrawal.fxQuote.providerQuoteRef ?? undefined,
      });
    } catch (error) {
      await this.prisma.payoutAttempt.update({
        where: { id: prepared.attempt.id },
        data: {
          status: PayoutAttemptStatus.UNKNOWN,
          providerErrorCode: 'PROVIDER_OUTCOME_UNKNOWN',
        },
      });
      throw error;
    }

    if (!result.accepted) {
      const providerErrorCode = result.errorCode ?? 'PROVIDER_REJECTED';
      await this.prisma.$transaction(async (tx) => {
        await tx.$queryRaw`SELECT id FROM "PayoutAttempt" WHERE id = ${prepared.attempt.id}::uuid FOR UPDATE`;
        const currentAttempt = await tx.payoutAttempt.findUnique({
          where: { id: prepared.attempt.id },
          select: { status: true },
        });
        if (
          !currentAttempt ||
          currentAttempt.status !== PayoutAttemptStatus.CREATED
        ) {
          throw new ConflictException(
            'The payout attempt changed before the provider rejection could be finalized; manual reconciliation is required.',
          );
        }

        await tx.$queryRaw`SELECT id FROM "CreatorEarningReservation" WHERE id = ${prepared.withdrawal.reservationId}::uuid FOR UPDATE`;
        const reservation = await tx.creatorEarningReservation.findUnique({
          where: { id: prepared.withdrawal.reservationId },
        });
        if (
          !reservation ||
          reservation.status !== CreatorEarningReservationStatus.ACTIVE
        ) {
          throw new ConflictException(
            'The provider rejected the payout, but its earnings reservation is no longer active; manual reconciliation is required.',
          );
        }

        const completedAt = new Date();
        await tx.payoutAttempt.update({
          where: { id: prepared.attempt.id },
          data: {
            status: PayoutAttemptStatus.FAILED,
            completedAt,
            providerErrorCode,
          },
        });
        await tx.creatorWithdrawal.update({
          where: { id: prepared.withdrawal.id },
          data: {
            status: CreatorWithdrawalStatus.FAILED,
            completedAt,
            failureCode: providerErrorCode,
          },
        });
        await tx.creatorEarningReservation.update({
          where: { id: reservation.id },
          data: {
            status: CreatorEarningReservationStatus.RELEASED,
            finalizedAt: completedAt,
          },
        });
        await tx.financialAuditEvent.create({
          data: {
            eventType: 'CREATOR_PAYOUT_REJECTED',
            subjectType: 'CREATOR_WITHDRAWAL',
            subjectId: prepared.withdrawal.id,
            metadata: {
              payoutAttemptId: prepared.attempt.id,
              providerErrorCode,
              reservationId: reservation.id,
            },
          },
        });
        await tx.financialAuditEvent.create({
          data: {
            actorId: prepared.withdrawal.creatorId,
            eventType: 'CREATOR_EARNINGS_RESERVATION_RELEASED',
            subjectType: 'CREATOR_EARNING_RESERVATION',
            subjectId: reservation.id,
            metadata: {
              amount: reservation.amount,
              payoutAttemptId: prepared.attempt.id,
              reason: 'PROVIDER_REJECTED',
            },
          },
        });
      });
      this.tellFinalized(prepared.withdrawal.creatorId, prepared.withdrawal.id);
      return { status: 'FAILED' as const };
    }

    if (!result.providerTransferRef?.trim()) {
      await this.prisma.payoutAttempt.update({
        where: { id: prepared.attempt.id },
        data: {
          status: PayoutAttemptStatus.UNKNOWN,
          providerErrorCode: 'PROVIDER_ACCEPTED_WITHOUT_TRANSFER_REFERENCE',
        },
      });
      throw new Error(
        'Provider accepted a payout without a transfer reference.',
      );
    }

    try {
      await this.prisma.$transaction(async (tx) => {
        // Only a still-CREATED attempt may be moved to SUBMITTED. The
        // reconciliation poller watches CREATED attempts too: if it settled
        // this one while the submission response was in flight, writing
        // SUBMITTED here would drag a settled payout backwards.
        const persisted = await tx.payoutAttempt.updateMany({
          where: {
            id: prepared.attempt.id,
            status: PayoutAttemptStatus.CREATED,
          },
          data: {
            status: PayoutAttemptStatus.SUBMITTED,
            submittedAt: new Date(),
            providerTransferRef: result.providerTransferRef,
          },
        });
        if (persisted.count !== 1) {
          const current = await tx.payoutAttempt.findUnique({
            where: { id: prepared.attempt.id },
            select: { status: true, providerTransferRef: true },
          });
          if (
            current?.status === PayoutAttemptStatus.SUCCEEDED &&
            current.providerTransferRef === result.providerTransferRef
          ) {
            // Reconciliation already recorded this exact payout as settled;
            // nothing left to write and nothing to undo.
            return;
          }
          throw new ConflictException(
            'The payout attempt changed before the submission could be recorded; manual reconciliation is required.',
          );
        }
        await tx.financialAuditEvent.create({
          data: {
            eventType: 'CREATOR_PAYOUT_SUBMITTED',
            subjectType: 'CREATOR_WITHDRAWAL',
            subjectId: prepared.withdrawal.id,
            metadata: {
              payoutAttemptId: prepared.attempt.id,
              providerTransferRef: result.providerTransferRef,
            },
          },
        });
      });
    } catch (error) {
      let currentStatus: PayoutAttemptStatus | null = null;
      try {
        const current = await this.prisma.payoutAttempt.findUnique({
          where: { id: prepared.attempt.id },
          select: { status: true },
        });
        currentStatus = current?.status ?? null;
      } catch {
        currentStatus = null;
      }
      if (currentStatus && currentStatus !== PayoutAttemptStatus.CREATED) {
        // Another writer finalized the attempt; downgrading it to UNKNOWN
        // would erase a terminal decision this process did not make.
        throw error;
      }
      await this.prisma.payoutAttempt.updateMany({
        where: { id: prepared.attempt.id, status: PayoutAttemptStatus.CREATED },
        data: {
          status: PayoutAttemptStatus.UNKNOWN,
          providerErrorCode: 'PROVIDER_OUTCOME_PERSISTENCE_UNKNOWN',
        },
      });
      throw error;
    }

    // The sink records terminal provider evidence and reconciles it through
    // the normal path. A sink failure leaves an unprocessed event for the
    // operations report and reprocess endpoint; the submission stands.
    await this.settlementSink
      .settle({
        withdrawalId: prepared.withdrawal.id,
        idempotencyKey: prepared.attempt.idempotencyKey,
        providerTransferRef: result.providerTransferRef,
        amountMinor: prepared.withdrawal.fiatAmountMinor,
        currency: prepared.withdrawal.currency,
      })
      .catch(() => undefined);

    return { status: 'SUBMITTED' as const };
  }

  /** Destinations this creator may withdraw to, newest first. */
  async listDestinations(creatorId: string) {
    return this.prisma.payoutDestination.findMany({
      where: { creatorId },
      orderBy: { createdAt: 'desc' },
      select: {
        id: true,
        providerCode: true,
        countryCode: true,
        currency: true,
        bankCode: true,
        accountLast4: true,
        providerUsable: true,
        connectedAccountId: true,
        status: true,
        createdAt: true,
      },
    });
  }

  /** The creator's own withdrawal history, latest requests first. */
  async listForCreator(creatorId: string) {
    const rows = await this.prisma.creatorWithdrawal.findMany({
      where: { creatorId },
      orderBy: { requestedAt: 'desc' },
      take: 50,
      select: {
        id: true,
        status: true,
        coinAmount: true,
        currency: true,
        fiatAmountMinor: true,
        requestedAt: true,
        completedAt: true,
        failureCode: true,
        destination: {
          select: {
            id: true,
            providerCode: true,
            countryCode: true,
            currency: true,
            accountLast4: true,
            status: true,
            createdAt: true,
          },
        },
        attempts: {
          orderBy: { createdAt: 'asc' as const },
          select: {
            id: true,
            status: true,
            submittedAt: true,
            completedAt: true,
            providerErrorCode: true,
          },
        },
      },
    });
    return rows.map((row) => ({
      ...row,
      fiatAmountMinor: row.fiatAmountMinor.toString(),
    }));
  }

  /**
   * Records a payout destination. Staff either commit a recipient reference
   * they verified with the provider directly, or hand over the verified
   * account details and the payout provider creates the recipient here;
   * either way this only commits the verified fact to the ledger.
   */
  async recordDestination(input: {
    creatorId: string;
    actorId: string;
    requestId: string;
    providerCode: string;
    providerRecipientRef?: string;
    countryCode: string;
    currency: string;
    bankCode?: string;
    accountLast4?: string;
    recipient?: {
      kind: PayoutRecipientKind;
      accountNumber: string;
      bankCode: string;
      accountName: string;
    };
  }) {
    if (input.recipient && input.providerRecipientRef?.trim()) {
      throw new BadRequestException(
        'Give either a provider recipient reference or account details, not both.',
      );
    }
    // Mobile money is a Ghana corridor, whichever way the carrier was
    // named; this gate runs before anything is asked of the provider. The
    // corridor's currency is configuration, not a constant: the destination
    // must name the currency the payout provider has actually opened.
    const carrier = input.recipient?.bankCode ?? input.bankCode;
    if (
      carrier !== undefined &&
      (MOBILE_MONEY_CARRIER_CODES as readonly string[]).includes(carrier) &&
      (input.currency !== bachsPayoutCurrency() || input.countryCode !== 'GH')
    ) {
      throw new BadRequestException(
        'Mobile money destinations are Ghana-only.',
      );
    }
    const supportedCountries = readPayoutSupportedCountries();
    if (
      supportedCountries === null ||
      !supportedCountries.includes(input.countryCode.toUpperCase())
    ) {
      throw new BadRequestException(
        'Payouts are not supported in this country yet.',
      );
    }
    let providerRecipientRef = input.providerRecipientRef?.trim() ?? '';
    let accountLast4 = input.accountLast4;
    let providerStatus: string | undefined;
    let providerUsable: boolean | undefined;
    let recipientFingerprint: string | undefined;
    let recipientIntentId: string | undefined;
    if (input.recipient) {
      const details = input.recipient;
      if (
        !['bank', 'mobile_money'].includes(details.kind) ||
        !/^[0-9+][0-9]{5,19}$/.test(details.accountNumber) ||
        details.accountName.trim().length < 2 ||
        details.accountName.length > 100 ||
        !details.bankCode.trim() ||
        details.bankCode.length > 40 ||
        (details.kind === 'mobile_money' &&
          !(MOBILE_MONEY_CARRIER_CODES as readonly string[]).includes(
            details.bankCode,
          ))
      ) {
        throw new BadRequestException(
          'The payout account details are invalid.',
        );
      }
      // Bachs documents no idempotency key for destination creation, so the
      // dedupe is Kyron-side, in three layers: identical details always hash
      // to one fingerprint and reuse the destination already recorded for it;
      // a fresh claim refuses a concurrent recording of the same details; and
      // a stale claim — its request died after the provider may have accepted
      // — tries to reclaim the destination from the provider's own listing
      // before creating a new one.
      const fingerprint = recipientDetailsFingerprint(input.providerCode, {
        kind: details.kind,
        currency: input.currency,
        countryCode: input.countryCode,
        accountNumber: details.accountNumber,
        bankCode: details.bankCode,
        accountName: details.accountName,
      });
      const recorded = await this.prisma.payoutDestination.findUnique({
        where: { recipientFingerprint: fingerprint },
      });
      if (recorded) {
        if (recorded.creatorId !== input.creatorId) {
          throw new ConflictException(
            'These payout account details are already recorded for another account.',
          );
        }
        // Re-recording is the documented way to learn a destination's
        // current review state; reusing the record must not freeze the
        // verdict it was first stored with. A listing that says nothing
        // leaves the stored verdict untouched.
        const listed = await this.payoutProvider.listDestinations();
        if (listed) {
          const item = listed.find(
            (entry) =>
              entry.providerRecipientRef === recorded.providerRecipientRef,
          );
          if (
            item &&
            (item.providerStatus !== undefined ||
              item.providerUsable !== undefined)
          ) {
            return this.prisma.payoutDestination.update({
              where: { id: recorded.id },
              data: {
                providerStatus: item.providerStatus ?? recorded.providerStatus,
                providerUsable: item.providerUsable ?? recorded.providerUsable,
                providerVerifiedAt: new Date(),
              },
            });
          }
        }
        return recorded;
      }
      const claim = await this.prisma.$transaction(async (tx) => {
        const intent = await tx.payoutRecipientIntent.findUnique({
          where: { fingerprint },
        });
        const now = new Date();
        if (
          intent &&
          intent.claimedAt &&
          intent.recordedAt === null &&
          now.getTime() - intent.claimedAt.getTime() < INTENT_CLAIM_STALE_MS
        ) {
          throw new ConflictException(
            'These payout account details are already being recorded.',
          );
        }
        if (intent) {
          // The claim is acquired conditionally on the observed state, so
          // two retries that both saw the same stale claim cannot both win.
          const acquired = await tx.payoutRecipientIntent.updateMany({
            where: {
              id: intent.id,
              recordedAt: null,
              claimedAt: intent.claimedAt,
            },
            data: { claimedAt: now },
          });
          if (acquired.count !== 1) {
            throw new ConflictException(
              'These payout account details are already being recorded.',
            );
          }
          return { id: intent.id, stale: intent.claimedAt !== null };
        }
        try {
          const createdIntent = await tx.payoutRecipientIntent.create({
            data: {
              creatorId: input.creatorId,
              providerCode: input.providerCode,
              fingerprint,
              claimedAt: now,
            },
          });
          return { id: createdIntent.id, stale: false };
        } catch (error) {
          // A concurrent claim of the same fresh intent lost the fingerprint
          // unique constraint here; it is a concurrent recording, not an
          // error to retry blindly.
          if (
            error instanceof Prisma.PrismaClientKnownRequestError &&
            error.code === 'P2002'
          ) {
            throw new ConflictException(
              'These payout account details are already being recorded.',
            );
          }
          throw error;
        }
      });
      let created: PayoutRecipientResult | null = null;
      if (claim.stale) {
        const listed = await this.payoutProvider.listDestinations();
        if (listed) {
          created = matchRecipientListing(listed, {
            kind: details.kind,
            currency: input.currency,
            accountNumber: details.accountNumber,
            bankCode: details.bankCode,
          });
        }
      }
      if (!created) {
        created = await this.payoutProvider.createRecipient({
          providerCode: input.providerCode,
          kind: details.kind,
          currency: input.currency,
          countryCode: input.countryCode,
          accountNumber: details.accountNumber,
          bankCode: details.bankCode,
          accountName: details.accountName.trim(),
        });
      }
      providerRecipientRef = created.providerRecipientRef;
      accountLast4 = created.accountLast4 ?? accountLast4;
      providerStatus = created.providerStatus;
      providerUsable = created.providerUsable;
      recipientFingerprint = fingerprint;
      recipientIntentId = claim.id;
    }
    if (
      !/^[A-Za-z0-9][A-Za-z0-9_-]{0,39}$/.test(input.providerCode) ||
      !providerRecipientRef ||
      providerRecipientRef.length > 255 ||
      !/^[A-Z]{2}$/.test(input.countryCode) ||
      !/^[A-Z]{3}$/.test(input.currency) ||
      (input.bankCode !== undefined && input.bankCode.length > 40) ||
      (accountLast4 !== undefined && !/^[0-9]{4}$/.test(accountLast4))
    ) {
      throw new BadRequestException(
        'The payout destination details are invalid.',
      );
    }
    const existing = await this.prisma.payoutDestination.findUnique({
      where: {
        providerCode_providerRecipientRef: {
          providerCode: input.providerCode,
          providerRecipientRef,
        },
      },
    });
    if (existing) {
      if (existing.creatorId !== input.creatorId) {
        throw new ConflictException(
          'The payout recipient reference belongs to another account.',
        );
      }
      if (providerStatus !== undefined || providerUsable !== undefined) {
        // A fresh provider answer outranks whatever was last recorded, and
        // re-recording is the one documented way to learn a destination's
        // current review state.
        return this.prisma.payoutDestination.update({
          where: { id: existing.id },
          data: {
            providerStatus: providerStatus ?? existing.providerStatus,
            providerUsable: providerUsable ?? existing.providerUsable,
            providerVerifiedAt: new Date(),
          },
        });
      }
      return existing;
    }

    let destination;
    try {
      destination = await this.prisma.$transaction(async (tx) => {
        const created = await tx.payoutDestination.create({
          data: {
            creatorId: input.creatorId,
            providerCode: input.providerCode,
            providerRecipientRef,
            countryCode: input.countryCode,
            currency: input.currency,
            bankCode: input.bankCode,
            accountLast4,
            providerStatus: providerStatus ?? null,
            providerUsable: providerUsable ?? null,
            providerVerifiedAt:
              providerStatus !== undefined || providerUsable !== undefined
                ? new Date()
                : null,
            ...(recipientFingerprint ? { recipientFingerprint } : {}),
          },
        });
        if (recipientIntentId) {
          await tx.payoutRecipientIntent.update({
            where: { id: recipientIntentId },
            data: { recordedAt: new Date(), destinationId: created.id },
          });
        }
        await tx.financialAuditEvent.create({
          data: {
            actorId: input.actorId,
            eventType: 'CREATOR_PAYOUT_DESTINATION_RECORDED',
            subjectType: 'PAYOUT_DESTINATION',
            subjectId: created.id,
            requestId: input.requestId,
            metadata: {
              creatorId: input.creatorId,
              providerCode: input.providerCode,
              countryCode: input.countryCode,
              currency: input.currency,
              accountLast4: accountLast4 ?? null,
              providerStatus: providerStatus ?? null,
              providerUsable: providerUsable ?? null,
            },
          },
        });
        return created;
      });
    } catch (error) {
      // A concurrent recording of the same details won the fingerprint race.
      // PostgreSQL has already aborted the transaction that hit the unique
      // violation, so the winner is read on a fresh connection instead —
      // a lookup inside the failed transaction would only see the abort.
      if (
        !recipientFingerprint ||
        !(error instanceof Prisma.PrismaClientKnownRequestError) ||
        error.code !== 'P2002'
      ) {
        throw error;
      }
      const winner = await this.prisma.payoutDestination.findUnique({
        where: { recipientFingerprint },
      });
      if (!winner || winner.creatorId !== input.creatorId) {
        throw error;
      }
      if (recipientIntentId) {
        await this.prisma.payoutRecipientIntent
          .update({
            where: { id: recipientIntentId },
            data: { recordedAt: new Date(), destinationId: winner.id },
          })
          .catch(() => undefined);
      }
      destination = winner;
    }
    return destination;
  }
}
