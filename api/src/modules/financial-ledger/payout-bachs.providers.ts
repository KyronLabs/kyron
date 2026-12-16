import {
  BadRequestException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { createHmac, timingSafeEqual } from 'node:crypto';
import { PayoutProviderEventOutcome } from '@prisma/client';
import {
  BACHS_MOBILE_PROVIDERS,
  BACHS_PROVIDER_CODE,
  BankPayoutProvider,
  FxQuoteProvider,
  type FxQuoteResult,
  type PayoutDestinationListing,
  type PayoutRecipientResult,
  type PayoutStatusLookup,
} from './creator-withdrawals.service';
import {
  type NormalizedPayoutWebhookEvent,
  PayoutWebhookProvider,
} from './payout-reconciliation.service';

export { BACHS_PROVIDER_CODE };

/** Webhook signature freshness, in seconds, per the Bachs verification guide. */
const BACHS_SIGNATURE_TOLERANCE_SECONDS = 300;

/**
 * How far the quoted source cost may exceed the conversion the probe rate
 * implies before the corridor is refused. The difference is the withdrawal
 * fee; Bachs publishes no rate, so this treasury-protection bound only
 * rejects a corridor whose fee would double the source cost, which no
 * legitimate payout fee approaches. Kyron policy, not a documented limit.
 */
const MAX_SOURCE_OVERPAYMENT_RATIO = 2n;

/**
 * Bachs payout providers. Bachs is the sole external payout provider: creator
 * disbursements leave Kyron's treasury through Bachs payouts, while the
 * internal ledger stays the authoritative record of every obligation. These
 * adapters sit behind the same abstract interfaces the sandbox fills, so the
 * withdrawal pipeline, the reconciliation semantics and the operator surfaces
 * do not change with the provider. Nothing here runs unless
 * PAYOUT_PROVIDER_MODE is exactly 'bachs' and a correctly prefixed secret key
 * is present.
 */
export function bachsPayoutMode(): boolean {
  return process.env.PAYOUT_PROVIDER_MODE === 'bachs';
}

export type BachsEnvironment = 'sandbox' | 'live';

/**
 * A live key moves real money, so the deployment holding one must say so:
 * PAYOUT_BACHS_ALLOW_LIVE must be exactly 'true' in that environment. A live
 * key pasted anywhere else — play-test, a staging app, a colleague's shell —
 * is treated as no key at all and every readiness check fails closed. The
 * key prefix alone cannot know where a key was misplaced; this switch can.
 */
function bachsLiveAllowed(env: NodeJS.ProcessEnv = process.env): boolean {
  return env.PAYOUT_BACHS_ALLOW_LIVE?.trim() === 'true';
}

function readBachsSecretKey(env: NodeJS.ProcessEnv = process.env): {
  key: string;
  environment: BachsEnvironment;
} | null {
  const key = env.BACHS_SECRET_KEY?.trim() ?? '';
  const match = /^(sk_sandbox_|sk_live_)\S+$/.exec(key);
  if (!match || key.length < 32 || key.length > 255) return null;
  const environment: BachsEnvironment = key.startsWith('sk_sandbox_')
    ? 'sandbox'
    : 'live';
  if (environment === 'live' && !bachsLiveAllowed(env)) return null;
  return { key, environment };
}

/**
 * The API host follows the key prefix, so a sandbox key can never call the
 * production API and a live key can never call the sandbox. A live key is
 * additionally gated by the deployment-level allowance above: without it,
 * the provider is simply unconfigured. The two environments share nothing:
 * not balances, not destinations, not webhook endpoints.
 */
export function bachsApiBaseUrl(): string | null {
  const read = readBachsSecretKey();
  if (!read) return null;
  return read.environment === 'sandbox'
    ? 'https://sandbox-api.bachs.io'
    : 'https://api.bachs.io';
}

export function bachsEnvironment(): BachsEnvironment | null {
  return readBachsSecretKey()?.environment ?? null;
}

function bachsSecretKey(): string | null {
  return readBachsSecretKey()?.key ?? null;
}

/**
 * The signing secret of the webhook endpoint, not the API key. Bachs returns
 * it once when the endpoint is created (whsec_...), shows it in the dashboard
 * and rotates it on demand; deliveries carry one signature per currently
 * valid secret. A leaked signing secret lets an attacker forge payout events,
 * so it is stored and rotated like a password.
 */
function bachsWebhookSecret(): string | null {
  const secret = process.env.BACHS_WEBHOOK_SECRET?.trim() ?? '';
  return secret.startsWith('whsec_') &&
    secret.length >= 16 &&
    secret.length <= 255
    ? secret
    : null;
}

/**
 * Connect self-service payout destinations are separately switched on, on
 * top of the Bachs payout mode: a connected account is a long-lived piece of
 * provider state per creator, so it must never come alive merely because a
 * key exists. Every environment that has not explicitly opted in fails
 * closed, exactly like the payout mode itself.
 */
export function bachsConnectEnabled(
  env: NodeJS.ProcessEnv = process.env,
): boolean {
  return (
    bachsPayoutMode() &&
    bachsSecretKey() !== null &&
    env.PAYOUT_CONNECT_ENABLED?.trim() === 'true'
  );
}

/**
 * The URLs the hosted payout destination page sends the creator's browser
 * to. Bachs requires both; the return lands the creator back in the app and
 * confirms nothing, and an expired link re-mints a fresh one from the
 * refresh page. They name Kyron's own surfaces, so they are configuration,
 * not constants — and an unconfigured or non-HTTPS pair disables the flow.
 */
export function bachsConnectFlowUrls(
  env: NodeJS.ProcessEnv = process.env,
): { returnUrl: string; refreshUrl: string } | null {
  const returnUrl = env.PAYOUT_CONNECT_RETURN_URL?.trim() ?? '';
  const refreshUrl = env.PAYOUT_CONNECT_REFRESH_URL?.trim() ?? '';
  if (!/^https:\/\/[^\s]+$/.test(returnUrl)) return null;
  if (!/^https:\/\/[^\s]+$/.test(refreshUrl)) return null;
  return { returnUrl, refreshUrl };
}

/** The one currency whose payout corridor the business has opened. */
import {
  bachsBalanceCurrency,
  bachsPayoutCurrency,
} from './payout-bachs.config';

export { bachsBalanceCurrency, bachsPayoutCurrency };

/**
 * Bachs payout references accept only letters, digits, `.` `-` and `_`, while
 * a payout attempt's idempotency key is `payout:<withdrawal uuid>`. The
 * translation is deterministic and reversible for the attempt key format, so
 * the reference Bachs echoes back on webhooks maps to the exact attempt key
 * the reconciliation service compares against.
 */
export function idempotencyKeyToReference(idempotencyKey: string): string {
  return idempotencyKey.replace(/[^A-Za-z0-9._-]/g, '-').slice(0, 128);
}

export function referenceToIdempotencyKey(reference: string): string {
  const match =
    /^payout-([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})$/.exec(
      reference,
    );
  return match ? `payout:${match[1]}` : reference;
}

const PHONE_COUNTRY_DIAL_CODES: Record<string, string> = {
  GH: '233',
  KE: '254',
  TZ: '255',
  NG: '234',
};

/**
 * Bachs mobile money destinations take the wallet phone number with its
 * country code (`233240000000` for Ghana). Local Ghanaian numbers recorded
 * with a leading zero are lifted to the dial-code form; numbers already
 * carrying a country code pass through untouched.
 */
export function normalizeMobilePhoneNumber(
  accountNumber: string,
  countryCode: string,
): string {
  const digits = accountNumber.replace(/\D/g, '');
  const dialCode = PHONE_COUNTRY_DIAL_CODES[countryCode.toUpperCase()];
  if (!dialCode) return digits;
  if (digits.startsWith('00')) return digits.slice(2);
  if (digits.startsWith(dialCode)) return digits;
  if (digits.startsWith('0')) return dialCode + digits.slice(1);
  return dialCode + digits;
}

/** A decimal like "8.5" becomes the exact ratio 85/10. */
function minorPerCoin(): { numerator: bigint; denominator: bigint } | null {
  const raw = process.env.PAYOUT_BACHS_MINOR_PER_COIN?.trim() ?? '';
  const match = /^(\d{1,9})(?:\.(\d{1,4}))?$/.exec(raw);
  if (!match) return null;
  const fraction = match[2] ?? '';
  const denominator = 10n ** BigInt(fraction.length);
  const numerator = BigInt(match[1] + fraction);
  return numerator > 0n ? { numerator, denominator } : null;
}

/**
 * ISO 4217 minor-unit digits for every fiat currency Bachs documents as a
 * payout destination (`GET /v1/currencies/payout-supported`, plus the mobile
 * money currencies the payouts guides name). Notably, UGX, RWF, XAF and XOF
 * carry no minor unit at all, so a blanket two-decimal assumption would
 * misprice those corridors by a factor of a hundred. A currency missing from
 * this table is refused rather than assumed.
 */
export const CURRENCY_DECIMAL_DIGITS: Record<string, number> = {
  NGN: 2,
  GHS: 2,
  KES: 2,
  TZS: 2,
  UGX: 0,
  GBP: 2,
  USD: 2,
  CAD: 2,
  EUR: 2,
  RWF: 0,
  MWK: 2,
  ZMW: 2,
  XAF: 0,
  XOF: 0,
};

export function currencyDecimalDigits(currency: string): number | null {
  if (!/^[A-Z]{3}$/.test(currency)) return null;
  const digits = CURRENCY_DECIMAL_DIGITS[currency];
  return typeof digits === 'number' ? digits : null;
}

/**
 * Bachs amounts are decimal strings at the currency's precision, never minor
 * units. The precision comes from the currency's ISO 4217 minor unit, so the
 * conversion is exact and no floating-point arithmetic is involved.
 */
export function minorUnitsToDecimalString(
  amountMinor: bigint,
  currency: string,
): string {
  const digits = currencyDecimalDigits(currency);
  if (digits === null) {
    throw new Error(
      `The payout currency ${currency} is not a known payout currency.`,
    );
  }
  if (amountMinor <= 0n) {
    throw new Error('The payout amount must be a positive minor-unit value.');
  }
  if (digits === 0) {
    return amountMinor.toString();
  }
  const scale = 10n ** BigInt(digits);
  const whole = amountMinor / scale;
  const remainder = amountMinor % scale;
  return `${whole}.${remainder.toString().padStart(digits, '0')}`;
}

/**
 * The exact inverse at the currency's precision, rejecting anything that is
 * not an amount at that precision — including a currency whose minor unit is
 * unknown, which must never be parsed by guesswork.
 */
export function decimalStringToMinorUnits(
  amount: string,
  currency: string,
): bigint | null {
  const digits = currencyDecimalDigits(currency);
  if (digits === null) return null;
  const pattern =
    digits === 0 ? /^(\d+)$/ : new RegExp(`^(\\d+)(?:\\.(\\d{1,${digits}}))?$`);
  const match = pattern.exec(amount.trim());
  if (!match) return null;
  if (digits === 0) return BigInt(match[1]);
  const fraction = (match[2] ?? '').padEnd(digits, '0');
  return BigInt(match[1] + fraction);
}

async function bachsRequest(input: {
  method: 'POST' | 'GET';
  path: string;
  key: string;
  body?: unknown;
  idempotencyKey?: string;
  accountRef?: string;
}): Promise<{ status: number; payload: Record<string, unknown> | null }> {
  let response: Response;
  try {
    response = await fetch(`${bachsApiBaseUrl()}${input.path}`, {
      method: input.method,
      headers: {
        Authorization: `Bearer ${input.key}`,
        Accept: 'application/json',
        ...(input.accountRef ? { 'X-Account-Id': input.accountRef } : {}),
        ...(input.body !== undefined
          ? { 'Content-Type': 'application/json' }
          : {}),
        ...(input.idempotencyKey
          ? { 'Idempotency-Key': input.idempotencyKey }
          : {}),
      },
      body: input.body !== undefined ? JSON.stringify(input.body) : undefined,
      signal: AbortSignal.timeout(15_000),
    });
  } catch (error) {
    // A network failure or timeout says nothing about whether the payout or
    // destination exists; the caller must treat the outcome as UNKNOWN for
    // reconciliation, not as a confirmed failure.
    throw error instanceof Error ? error : new Error(String(error));
  }
  const payload = (await response.json().catch(() => null)) as Record<
    string,
    unknown
  > | null;
  return { status: response.status, payload };
}

function bachsErrorCode(payload: Record<string, unknown> | null): string {
  const code = payload?.['error_code'];
  if (typeof code === 'string' && code.trim()) return code.trim().slice(0, 100);
  const detail = payload?.['detail'];
  if (typeof detail === 'string' && detail.trim()) {
    return detail.trim().slice(0, 100);
  }
  return 'BACHS_REJECTED';
}

@Injectable()
export class BachsFxQuoteProvider extends FxQuoteProvider {
  isConfigured(): boolean {
    return (
      bachsPayoutMode() && bachsSecretKey() !== null && minorPerCoin() !== null
    );
  }

  /**
   * Snapshots what the creator receives and what the treasury debits into one
   * immutable quote. The corridor gate and the coins-to-fiat policy rate are
   * Kyron's; when the destination currency differs from the balance currency
   * — which is every international route, funded from USD — the actual
   * conversion comes from a Bachs payout quote, whose id, rate and expiry are
   * stored on the FX quote row the withdrawal pipeline already validates at
   * submission time.
   */
  async quote(input: {
    creatorId: string;
    coinAmount: number;
    targetCurrency: string;
  }): Promise<FxQuoteResult> {
    const ratio = minorPerCoin();
    const key = bachsSecretKey();
    if (!bachsPayoutMode() || !key || !ratio) {
      throw new Error('The Bachs FX provider is not configured.');
    }
    const currency = bachsPayoutCurrency();
    if (input.targetCurrency !== currency) {
      throw new BadRequestException(
        'Payouts in this currency are not offered yet.',
      );
    }
    const targetMinor =
      (BigInt(input.coinAmount) * ratio.numerator) / ratio.denominator;
    const balanceCurrency = bachsBalanceCurrency();
    if (input.targetCurrency === balanceCurrency) {
      return {
        providerCode: BACHS_PROVIDER_CODE,
        providerQuoteRef: `bachs_quote_${input.coinAmount}`,
        currency,
        targetAmountMinor: targetMinor,
        rateNumerator: ratio.numerator,
        rateDenominator: ratio.denominator,
        expiresAt: new Date(Date.now() + 10 * 60_000),
      };
    }
    const balanceDigits = currencyDecimalDigits(balanceCurrency);
    if (balanceDigits === null) {
      throw new Error(
        `The balance currency ${balanceCurrency} is not a known payout currency.`,
      );
    }
    const probe = await this.createQuote(key, {
      from_currency: balanceCurrency,
      to_currency: currency,
      amount: minorUnitsToDecimalString(
        10n ** BigInt(balanceDigits),
        balanceCurrency,
      ),
    });
    // The quoted rate converts whole units, so sizing between currencies of
    // different minor-unit precisions carries the powers of ten explicitly:
    // source minor units are the target's scaled by 10^(dS - dT) over the
    // rate. For the two-decimal corridors in use the scale is one.
    const targetDigits = currencyDecimalDigits(currency);
    if (targetDigits === null) {
      throw new Error(
        `The payout currency ${currency} is not a known payout currency.`,
      );
    }
    const sourceScaleNumerator =
      10n ** BigInt(Math.max(0, balanceDigits - targetDigits));
    const sourceScaleDenominator =
      10n ** BigInt(Math.max(0, targetDigits - balanceDigits));
    // Bachs deducts the withdrawal fee from the quoted source amount before
    // applying the exchange rate, so the fee is invisible until a real quote
    // comes back. Size the source from the probe rate, then keep re-quoting
    // until the quote's own to_amount covers the policy target; a corridor
    // that cannot deliver the target fails the request instead of silently
    // shorting the creator.
    let sourceMinor = roundedQuoteSource(
      targetMinor,
      probe.rateNumerator,
      probe.rateDenominator,
      sourceScaleNumerator,
      sourceScaleDenominator,
    );
    // The probe-implied source covers the conversion exactly; the fee on top
    // is the only reason to re-quote upward. A corridor whose fee could
    // double the source cost is not one the treasury signed up for, so the
    // sizing loop stops there instead of chasing an unbounded shortfall.
    const maxSourceMinor = sourceMinor * MAX_SOURCE_OVERPAYMENT_RATIO;
    let quote = await this.createQuote(key, {
      from_currency: balanceCurrency,
      to_currency: currency,
      amount: minorUnitsToDecimalString(sourceMinor, balanceCurrency),
    });
    for (
      let attempt = 0;
      quote.toAmountMinor < targetMinor && attempt < 3;
      attempt += 1
    ) {
      const shortfallMinor = targetMinor - quote.toAmountMinor;
      sourceMinor +=
        roundedQuoteSource(
          shortfallMinor,
          quote.rateNumerator,
          quote.rateDenominator,
          sourceScaleNumerator,
          sourceScaleDenominator,
        ) + 1n;
      if (sourceMinor > maxSourceMinor) {
        throw new Error(
          'The payout provider could not quote a conversion that delivers the payout amount within the treasury cost limit.',
        );
      }
      quote = await this.createQuote(key, {
        from_currency: balanceCurrency,
        to_currency: currency,
        amount: minorUnitsToDecimalString(sourceMinor, balanceCurrency),
      });
    }
    if (quote.toAmountMinor < targetMinor) {
      throw new Error(
        'The payout provider could not quote a conversion that delivers the payout amount.',
      );
    }
    return {
      providerCode: BACHS_PROVIDER_CODE,
      providerQuoteRef: quote.quoteId,
      currency,
      targetAmountMinor: quote.toAmountMinor,
      rateNumerator: quote.rateNumerator,
      rateDenominator: quote.rateDenominator,
      expiresAt: quote.expiresAt,
    };
  }

  private async createQuote(
    key: string,
    body: {
      from_currency: string;
      to_currency: string;
      amount: string;
    },
  ): Promise<{
    quoteId: string;
    fromAmountMinor: bigint;
    toAmountMinor: bigint;
    rateNumerator: bigint;
    rateDenominator: bigint;
    expiresAt: Date;
  }> {
    const { status, payload } = await bachsRequest({
      method: 'POST',
      path: '/v1/payouts/quotes',
      key,
      body,
    });
    if (status < 200 || status >= 300) {
      if (status >= 400 && status < 500) {
        throw new BadRequestException(
          'The payout provider refused this conversion.',
        );
      }
      throw new Error(`Bachs quote outcome is unknown (HTTP ${status}).`);
    }
    const quoteId =
      typeof payload?.['quote_id'] === 'string' ? payload['quote_id'] : null;
    // The documented quote echoes the pair it prices and the amount it
    // debits; anything other than the exact requested pair would bind a
    // wrong-conversion quote to a withdrawal.
    const fromCurrency =
      typeof payload?.['from_currency'] === 'string'
        ? payload['from_currency']
        : null;
    const toCurrency =
      typeof payload?.['to_currency'] === 'string'
        ? payload['to_currency']
        : null;
    const fromAmount =
      typeof payload?.['from_amount'] === 'string'
        ? decimalStringToMinorUnits(payload['from_amount'], body.from_currency)
        : null;
    const toAmount =
      typeof payload?.['to_amount'] === 'string'
        ? decimalStringToMinorUnits(payload['to_amount'], body.to_currency)
        : null;
    const rate =
      typeof payload?.['exchange_rate'] === 'string'
        ? decimalStringToRatio(payload['exchange_rate'])
        : null;
    const expiresRaw = payload?.['expires_at'];
    const expiresAt =
      typeof expiresRaw === 'string' && expiresRaw
        ? new Date(expiresRaw)
        : null;
    if (
      !quoteId ||
      fromCurrency !== body.from_currency ||
      toCurrency !== body.to_currency ||
      fromAmount === null ||
      fromAmount <= 0n ||
      toAmount === null ||
      !rate ||
      !expiresAt
    ) {
      throw new Error('Bachs returned an incomplete payout quote.');
    }
    // Documented fee semantics: the withdrawal fee is deducted from
    // from_amount before the exchange rate is applied, so to_amount can
    // never exceed the gross conversion of from_amount. A quote that
    // over-delivers against its own rate violates the contract the
    // reconciliation figures rely on. The rate converts whole units, so the
    // conversion into the destination's minor units scales by both
    // currencies' precisions.
    const fromDigits = currencyDecimalDigits(body.from_currency);
    const toDigits = currencyDecimalDigits(body.to_currency);
    if (fromDigits === null || toDigits === null) {
      throw new Error('Bachs returned an incomplete payout quote.');
    }
    const toScaleNumerator = 10n ** BigInt(Math.max(0, toDigits - fromDigits));
    const toScaleDenominator =
      10n ** BigInt(Math.max(0, fromDigits - toDigits));
    const grossNumerator = fromAmount * rate.numerator * toScaleNumerator;
    const grossDenominator = rate.denominator * toScaleDenominator;
    const grossCeiling =
      (grossNumerator + grossDenominator - 1n) / grossDenominator;
    if (toAmount > grossCeiling) {
      throw new Error(
        'Bachs returned a payout quote that over-delivers against its own exchange rate.',
      );
    }
    return {
      quoteId,
      fromAmountMinor: fromAmount,
      toAmountMinor: toAmount,
      rateNumerator: rate.numerator,
      rateDenominator: rate.denominator,
      expiresAt,
    };
  }
}

/**
 * Maps one item of the documented destination list onto the shared listing
 * shape, or null when the item is not recognizable enough to compare
 * against. Only the documented `DestinationResponse` fields are read.
 */
export function parseBachsDestinationListing(
  item: Record<string, unknown> | null,
): PayoutDestinationListing | null {
  if (!item) return null;
  const id = item['id'];
  const type = item['type'];
  const currency = item['currency'];
  if (
    typeof id !== 'string' ||
    !/^[\w.-]{1,128}$/.test(id) ||
    typeof type !== 'string' ||
    !['bank_account', 'mobile_money', 'crypto_wallet'].includes(type) ||
    typeof currency !== 'string' ||
    !/^[A-Z0-9_]{3,10}$/.test(currency)
  ) {
    return null;
  }
  const accountNumber =
    typeof item['account_number'] === 'string' && item['account_number']
      ? item['account_number']
      : undefined;
  const phoneNumber =
    typeof item['phone_number'] === 'string' && item['phone_number']
      ? item['phone_number']
      : undefined;
  const bankCode =
    typeof item['bank_code'] === 'string' && item['bank_code']
      ? item['bank_code']
      : undefined;
  const mobileProvider =
    typeof item['mobile_provider'] === 'string' && item['mobile_provider']
      ? item['mobile_provider']
      : undefined;
  const providerStatus =
    typeof item['status'] === 'string' && item['status'].length <= 40
      ? item['status']
      : undefined;
  const providerUsable =
    typeof item['is_usable'] === 'boolean' ? item['is_usable'] : undefined;
  return {
    providerRecipientRef: id,
    type,
    currency,
    ...(providerStatus !== undefined ? { providerStatus } : {}),
    ...(providerUsable !== undefined ? { providerUsable } : {}),
    ...(accountNumber !== undefined ? { accountNumber } : {}),
    ...(phoneNumber !== undefined ? { phoneNumber } : {}),
    ...(bankCode !== undefined ? { bankCode } : {}),
    ...(mobileProvider !== undefined ? { mobileProvider } : {}),
  };
}

/**
 * Maps a documented `PayoutResponse` — the one shape a payout has across
 * create, retrieve and list — onto the shared lookup contract. `amount` is
 * the net amount delivered to the destination, denominated in `currency`
 * (the destination's currency), exactly what the webhook normalizer records
 * and what reconciliation compares against the withdrawal snapshot.
 */
export function normalizeBachsPayoutResponse(
  payload: Record<string, unknown> | null,
): PayoutStatusLookup {
  if (!payload) return { kind: 'UNAVAILABLE' };
  const status = payload['status'];
  const payoutId = payload['id'];
  const currency = payload['currency'];
  if (
    typeof status !== 'string' ||
    !['pending', 'processing', 'completed', 'failed'].includes(status) ||
    typeof payoutId !== 'string' ||
    !/^[\w.-]{1,128}$/.test(payoutId) ||
    typeof currency !== 'string' ||
    !/^[A-Z]{3}$/.test(currency)
  ) {
    return { kind: 'UNAVAILABLE' };
  }
  const amountMinor =
    typeof payload['amount'] === 'string'
      ? decimalStringToMinorUnits(payload['amount'], currency)
      : null;
  if (amountMinor === null || amountMinor <= 0n) {
    return { kind: 'UNAVAILABLE' };
  }
  const completedRaw = payload['completed_at'];
  const completedAt =
    typeof completedRaw === 'string' && completedRaw
      ? new Date(completedRaw)
      : null;
  return {
    kind: 'FOUND',
    providerTransferRef: payoutId,
    status: status as 'pending' | 'processing' | 'completed' | 'failed',
    amountMinor,
    currency,
    failureReason:
      typeof payload['failure_reason'] === 'string' &&
      payload['failure_reason'].trim()
        ? payload['failure_reason'].trim().slice(0, 255)
        : null,
    completedAt:
      completedAt && !Number.isNaN(completedAt.getTime()) ? completedAt : null,
  };
}

/** An exact ratio from a decimal exchange rate like "1500.00". */
export function decimalStringToRatio(
  value: string,
): { numerator: bigint; denominator: bigint } | null {
  const match = /^(\d+)(?:\.(\d{1,8}))?$/.exec(value.trim());
  if (!match) return null;
  const fraction = match[2] ?? '';
  const denominator = 10n ** BigInt(fraction.length);
  const numerator = BigInt(match[1] + fraction);
  return numerator > 0n ? { numerator, denominator } : null;
}

/**
 * The smallest source amount, in the source currency's minor units, whose
 * conversion does not fall below the target: ceiling of the target scaled
 * across the two currencies' minor-unit precisions and divided by the
 * provider rate. The quoted rate converts whole units of source currency
 * into whole units of target currency, so a zero-decimal corridor needs the
 * powers of ten explicitly; with equal precisions the scale is one and this
 * is the plain ceiling division it always was. The quote's own to_amount is
 * validated separately, because the withdrawal fee comes out of the source
 * before the rate is applied.
 */
export function roundedQuoteSource(
  targetMinor: bigint,
  rateNumerator: bigint,
  rateDenominator: bigint,
  sourceScaleNumerator = 1n,
  sourceScaleDenominator = 1n,
): bigint {
  const numerator = targetMinor * sourceScaleNumerator * rateDenominator;
  const denominator = sourceScaleDenominator * rateNumerator;
  return (numerator + denominator - 1n) / denominator;
}

@Injectable()
export class BachsBankPayoutProvider extends BankPayoutProvider {
  readonly providerCode = BACHS_PROVIDER_CODE;

  isConfigured(): boolean {
    return bachsPayoutMode() && bachsSecretKey() !== null;
  }

  /**
   * Retrieves one payout from Bachs by id, or — when the submission outcome
   * was never learned and no id is recorded — by the exact reference the
   * submission carried, which Bachs matches uniquely. The answer is mapped
   * onto the shared lookup contract: anything malformed, refused or
   * unreachable is UNAVAILABLE and the attempt keeps its state, because a
   * retrieval that says nothing must never move money.
   */
  async fetchPayoutStatus(input: {
    providerCode: string;
    idempotencyKey: string;
    providerTransferRef: string | null;
  }): Promise<PayoutStatusLookup> {
    const key = bachsSecretKey();
    if (
      !bachsPayoutMode() ||
      !key ||
      input.providerCode !== BACHS_PROVIDER_CODE
    ) {
      return { kind: 'UNAVAILABLE' };
    }
    try {
      if (input.providerTransferRef) {
        if (!/^[\w.-]{1,128}$/.test(input.providerTransferRef)) {
          return { kind: 'UNAVAILABLE' };
        }
        const { status, payload } = await bachsRequest({
          method: 'GET',
          path: `/v1/payouts/${encodeURIComponent(input.providerTransferRef)}`,
          key,
        });
        if (status === 404) return { kind: 'NOT_FOUND' };
        if (status < 200 || status >= 300) return { kind: 'UNAVAILABLE' };
        return normalizeBachsPayoutResponse(payload);
      }
      const reference = idempotencyKeyToReference(input.idempotencyKey);
      if (!reference) return { kind: 'UNAVAILABLE' };
      const { status, payload } = await bachsRequest({
        method: 'GET',
        path: `/v1/payouts?reference=${encodeURIComponent(reference)}`,
        key,
      });
      if (status < 200 || status >= 300) {
        return status === 404 ? { kind: 'NOT_FOUND' } : { kind: 'UNAVAILABLE' };
      }
      const items = Array.isArray(payload?.['items']) ? payload['items'] : null;
      if (!items || items.length !== 1) return { kind: 'NOT_FOUND' };
      const found = items[0] as Record<string, unknown> | null;
      // The list endpoint matched on the reference server-side; when the
      // payout echoes one back, it must be the exact reference the
      // submission carried before anything is correlated with an attempt.
      if (
        found &&
        typeof found['reference'] === 'string' &&
        found['reference'] !== reference
      ) {
        return { kind: 'UNAVAILABLE' };
      }
      return normalizeBachsPayoutResponse(found);
    } catch {
      return { kind: 'UNAVAILABLE' };
    }
  }

  /**
   * Creates a payout destination from staff-verified account details, so a
   * creator lands in the system as a bank account or a mobile money wallet
   * without anybody copying provider codes around. Bachs reviews each new
   * destination before it becomes usable; the reference is recorded either
   * way and payout submission stays blocked until Bachs clears it. A refusal
   * means the details were wrong for this corridor, which the recording
   * staff sees immediately; a network failure says nothing about whether the
   * destination exists and stays an error.
   */
  async createRecipient(input: {
    providerCode: string;
    kind: 'bank' | 'mobile_money';
    currency: string;
    countryCode: string;
    accountNumber: string;
    bankCode: string;
    accountName: string;
  }): Promise<PayoutRecipientResult> {
    const key = bachsSecretKey();
    if (!bachsPayoutMode() || !key) {
      throw new Error('The Bachs bank payout provider is not configured.');
    }
    const type = BACHS_DESTINATION_TYPES[input.kind];
    if (!type) {
      throw new Error('This recipient kind is not supported here.');
    }
    // Mobile money destinations take the wallet phone number and the network
    // name, not bank fields; the recorded carrier code (MTN, VOD, ATL) maps
    // to the provider name Bachs documents for the corridor.
    const body =
      type === 'mobile_money'
        ? (() => {
            const provider = BACHS_MOBILE_PROVIDERS[input.bankCode];
            if (!provider) {
              throw new BadRequestException(
                'This mobile money carrier is not supported by the payout provider.',
              );
            }
            return {
              name: input.accountName,
              type,
              currency: input.currency,
              phone_number: normalizeMobilePhoneNumber(
                input.accountNumber,
                input.countryCode,
              ),
              mobile_provider: provider,
            };
          })()
        : {
            name: input.accountName,
            type,
            currency: input.currency,
            account_number: input.accountNumber,
            bank_code: input.bankCode,
          };
    const { status, payload } = await bachsRequest({
      method: 'POST',
      path: '/v1/payouts/destinations',
      key,
      body,
    });
    if (status >= 200 && status < 300) {
      const id = typeof payload?.['id'] === 'string' ? payload['id'] : null;
      if (!id) {
        throw new Error('Bachs returned no payout destination id.');
      }
      const recorded =
        typeof payload?.['account_number'] === 'string'
          ? payload['account_number']
          : typeof payload?.['phone_number'] === 'string'
            ? payload['phone_number']
            : input.accountNumber;
      const last4 = recorded.replace(/\D/g, '').slice(-4);
      // Bachs reviews every destination before it accepts payouts to it:
      // `pending_review` with `is_usable: false` until cleared. Both facts
      // travel with the reference so a destination Bachs has not cleared
      // can never be submitted to.
      const providerStatus =
        typeof payload?.['status'] === 'string' &&
        payload['status'].length <= 40
          ? payload['status']
          : undefined;
      const providerUsable =
        typeof payload?.['is_usable'] === 'boolean'
          ? payload['is_usable']
          : undefined;
      return {
        providerRecipientRef: id,
        ...(last4.length === 4 ? { accountLast4: last4 } : {}),
        ...(providerStatus !== undefined ? { providerStatus } : {}),
        ...(providerUsable !== undefined ? { providerUsable } : {}),
      };
    }
    if (status >= 400 && status < 500) {
      // As with payouts, a timeout, rate limit or idempotency conflict is
      // not a verdict: no destination may be recorded from it, and the
      // caller must not treat it as evidence the details were rejected.
      if (status === 408 || status === 409 || status === 429) {
        throw new Error(
          `Bachs destination creation outcome is unknown (HTTP ${status}).`,
        );
      }
      const code = bachsErrorCode(payload);
      const rawDetail = payload?.['detail'];
      const detail =
        code === 'BACHS_REJECTED' &&
        typeof rawDetail === 'string' &&
        rawDetail.trim()
          ? rawDetail.trim().slice(0, 200)
          : 'The payout provider rejected these account details.';
      throw new BadRequestException(detail);
    }
    throw new Error(
      `Bachs destination creation outcome is unknown (HTTP ${status}).`,
    );
  }

  /**
   * Pages through the documented destination list. A listing that says
   * nothing — a network failure, a non-2xx, a malformed envelope — returns
   * null, never an empty list: the caller must not mistake "the listing
   * failed" for "the provider has no such destination".
   */
  async listDestinations(): Promise<PayoutDestinationListing[] | null> {
    const key = bachsSecretKey();
    if (!bachsPayoutMode() || !key) return null;
    try {
      const collected: PayoutDestinationListing[] = [];
      const pageSize = 100;
      for (let page = 0; page < 10; page += 1) {
        const { status, payload } = await bachsRequest({
          method: 'GET',
          path: `/v1/payouts/destinations?limit=${pageSize}&offset=${page * pageSize}`,
          key,
        });
        if (status < 200 || status >= 300) return null;
        const items = Array.isArray(payload?.['destinations'])
          ? payload['destinations']
          : null;
        if (!items) return null;
        for (const item of items) {
          const parsed = parseBachsDestinationListing(
            item as Record<string, unknown> | null,
          );
          if (parsed) collected.push(parsed);
        }
        const total =
          typeof payload?.['total'] === 'number' ? payload['total'] : null;
        if (items.length === 0 || total === null || collected.length >= total) {
          break;
        }
      }
      return collected;
    } catch {
      return null;
    }
  }

  /**
   * Submits one payout against the treasury balance. The idempotency key is
   * the payout attempt's own key, so a retry of the same attempt can never
   * pay out twice, and Bachs answers a conflicting retry with 409 instead of
   * a second transfer. Anything other than a confirmed acceptance or a
   * confirmed 4xx refusal leaves the attempt UNKNOWN for reconciliation.
   */
  async submit(input: {
    providerCode: string;
    providerRecipientRef: string;
    currency: string;
    amountMinor: bigint;
    idempotencyKey: string;
    providerQuoteRef?: string;
  }): Promise<{
    accepted: boolean;
    providerTransferRef?: string;
    errorCode?: string;
  }> {
    const key = bachsSecretKey();
    if (!bachsPayoutMode() || !key) {
      throw new Error('The Bachs bank payout provider is not configured.');
    }
    const reference = idempotencyKeyToReference(input.idempotencyKey);
    // Exactly one of amount and quote_id, never both: a payout whose
    // destination currency differs from the funding balance is cross-currency
    // and is fixed by its provider quote, not by an amount.
    const crossCurrency = input.currency !== bachsBalanceCurrency();
    const body: Record<string, string> = {
      destination: input.providerRecipientRef,
      reference,
    };
    if (crossCurrency) {
      if (!input.providerQuoteRef) {
        throw new Error(
          'A cross-currency payout requires its provider quote reference.',
        );
      }
      body['quote_id'] = input.providerQuoteRef;
    } else {
      body['amount'] = minorUnitsToDecimalString(
        input.amountMinor,
        input.currency,
      );
    }
    const { status, payload } = await bachsRequest({
      method: 'POST',
      path: '/v1/payouts',
      key,
      body,
      idempotencyKey: input.idempotencyKey,
    });
    if (status >= 200 && status < 300) {
      const id = typeof payload?.['id'] === 'string' ? payload['id'] : null;
      if (!id) {
        throw new Error('Bachs returned no payout id.');
      }
      return { accepted: true, providerTransferRef: id };
    }
    if (status >= 400 && status < 500) {
      // A timeout, a rate limit or an idempotency conflict says nothing
      // about whether a payout exists. A 409 means Bachs saw this key with
      // a different body — an earlier request may already be a live
      // transfer — and 408 and 429 arrive before any verdict. Only an
      // unambiguous refusal closes the attempt as provider-confirmed
      // failure; everything else stays UNKNOWN for reconciliation.
      if (status === 408 || status === 409 || status === 429) {
        throw new Error(`Bachs payout outcome is unknown (HTTP ${status}).`);
      }
      // Bachs refused the payout outright: no money moved, so the attempt
      // can close as a provider-confirmed failure.
      return { accepted: false, errorCode: bachsErrorCode(payload) };
    }
    throw new Error(`Bachs payout outcome is unknown (HTTP ${status}).`);
  }
}

const BACHS_DESTINATION_TYPES = {
  bank: 'bank_account',
  mobile_money: 'mobile_money',
} as const;

const BACHS_TERMINAL_OUTCOMES: Record<string, PayoutProviderEventOutcome> = {
  'payout.paid': PayoutProviderEventOutcome.SUCCEEDED,
  'payout.failed': PayoutProviderEventOutcome.FAILED,
};

/**
 * Verifies the `X-Bachs-Signature-V2` header (`t=<ts>,v1=<sig>...`) over the
 * exact bytes delivered, with a five-minute freshness window and constant-time
 * comparison of every v1 entry, so a delivery signed by a still-valid secret
 * during a rotation is never rejected. Anything that fails verification never
 * reaches the parser.
 */
export function verifyBachsSignature(
  rawBody: Uint8Array,
  signatureHeader: string | undefined,
  secret: string,
  nowSeconds: number = Math.floor(Date.now() / 1000),
): boolean {
  if (!signatureHeader) return false;
  const parts = signatureHeader.split(',').map((part) => part.split('=', 2));
  const timestampPart = parts.find(([name]) => name === 't');
  const signatures = parts
    .filter(([name]) => name === 'v1')
    .map(([, value]) => value);
  if (!timestampPart || signatures.length === 0) return false;
  const timestamp = Number(timestampPart[1]);
  if (!Number.isFinite(timestamp)) return false;
  if (Math.abs(nowSeconds - timestamp) > BACHS_SIGNATURE_TOLERANCE_SECONDS) {
    return false;
  }
  const expected = createHmac('sha256', secret)
    .update(Buffer.concat([Buffer.from(`${timestamp}.`), Buffer.from(rawBody)]))
    .digest('hex');
  const expectedBytes = Buffer.from(expected, 'utf8');
  return signatures.some((given) => {
    const givenBytes = Buffer.from(given, 'utf8');
    return (
      givenBytes.length === expectedBytes.length &&
      timingSafeEqual(givenBytes, expectedBytes)
    );
  });
}

export interface BachsConnectedAccount {
  providerAccountRef: string;
  countryCode: string;
  capabilities: Record<string, unknown> | null;
}

export interface BachsAccountLink {
  providerLinkRef: string;
  url: string;
  expiresAt: Date;
}

/**
 * The Connect side of the Bachs integration: opening one connected account
 * per creator (the documented marketplace setup — the account only receives
 * money from the platform) and minting the hosted `payout_destination`
 * account link the creator follows to give their bank or wallet details
 * themselves. Every account-scoped call is sent with `X-Account-Id` and the
 * response's identity fields are validated against the intended account
 * before anything is persisted, because a misspelled `X-Account-Id` is not
 * an error: it silently acts as the platform.
 */
@Injectable()
export class BachsConnectProvider {
  readonly providerCode = BACHS_PROVIDER_CODE;

  isConfigured(): boolean {
    return bachsConnectEnabled();
  }

  /**
   * Opens the connected account. The marketplace shape is fixed: payouts
   * capability only, the platform carries the losses, nobody logs in — and
   * `contact_email` must be the creator's own address, which the caller
   * verifies; Bachs refuses platform-domain aliases. The idempotency key
   * makes a retried open answer with the same account instead of a second
   * one.
   */
  async createAccount(input: {
    contactEmail: string;
    countryCode: string;
    idempotencyKey: string;
  }): Promise<BachsConnectedAccount> {
    const key = bachsSecretKey();
    if (!bachsConnectEnabled() || !key) {
      throw new Error('The Bachs connect provider is not configured.');
    }
    const { status, payload } = await bachsRequest({
      method: 'POST',
      path: '/v1/accounts',
      key,
      idempotencyKey: input.idempotencyKey,
      body: {
        contact_email: input.contactEmail,
        country: input.countryCode.toUpperCase(),
        entity_type: 'individual',
        capabilities: { payouts: { requested: true } },
        responsibilities: { losses: { collector: 'platform' } },
        dashboard: 'none',
      },
    });
    if (status < 200 || status >= 300) {
      throw this.refusal('connected account creation', status, payload);
    }
    const ref = typeof payload?.['id'] === 'string' ? payload['id'] : null;
    if (!ref || !ref.startsWith('acct_') || ref.length > 255) {
      throw new Error('Bachs returned no connected account id.');
    }
    const country =
      typeof payload?.['country'] === 'string' &&
      payload['country'].length === 2
        ? payload['country'].toUpperCase()
        : input.countryCode.toUpperCase();
    const capabilities =
      payload?.['capabilities'] &&
      typeof payload['capabilities'] === 'object' &&
      !Array.isArray(payload['capabilities'])
        ? (payload['capabilities'] as Record<string, unknown>)
        : null;
    return { providerAccountRef: ref, countryCode: country, capabilities };
  }

  /**
   * Mints the hosted payout destination link. The `url` is returned only on
   * this response and cannot be read back, the link opens once and runs out
   * minutes later; the creator's browser is sent straight there. The
   * response must name the exact account the link was asked for.
   */
  async createAccountLink(input: {
    accountRef: string;
    returnUrl: string;
    refreshUrl: string;
    idempotencyKey?: string;
  }): Promise<BachsAccountLink> {
    const key = bachsSecretKey();
    if (!bachsConnectEnabled() || !key) {
      throw new Error('The Bachs connect provider is not configured.');
    }
    const { status, payload } = await bachsRequest({
      method: 'POST',
      path: `/v1/accounts/${encodeURIComponent(input.accountRef)}/account-links`,
      key,
      idempotencyKey: input.idempotencyKey,
      body: {
        type: 'payout_destination',
        return_url: input.returnUrl,
        refresh_url: input.refreshUrl,
      },
    });
    if (status < 200 || status >= 300) {
      throw this.refusal('account link creation', status, payload);
    }
    const url = typeof payload?.['url'] === 'string' ? payload['url'] : null;
    const account =
      typeof payload?.['account'] === 'string' ? payload['account'] : null;
    const linkRef = typeof payload?.['id'] === 'string' ? payload['id'] : null;
    const expiresRaw =
      typeof payload?.['expires_at'] === 'string'
        ? payload['expires_at']
        : null;
    if (!url || !linkRef || !account || !expiresRaw) {
      throw new Error('Bachs returned an incomplete account link.');
    }
    if (account !== input.accountRef) {
      throw new Error(
        'Bachs returned an account link for a different connected account.',
      );
    }
    const expiresAt = new Date(expiresRaw);
    if (Number.isNaN(expiresAt.getTime())) {
      throw new Error('Bachs returned an unparsable account link expiry.');
    }
    return { providerLinkRef: linkRef, url, expiresAt };
  }

  /**
   * Reads one connected account. The stored reference is the only thing
   * Kyron keeps, so before any verdict is attributed to a creator the
   * account is fetched and its identity checked against the reference the
   * platform holds.
   */
  async fetchAccount(input: {
    accountRef: string;
  }): Promise<BachsConnectedAccount | null> {
    const key = bachsSecretKey();
    if (!bachsConnectEnabled() || !key) return null;
    try {
      const { status, payload } = await bachsRequest({
        method: 'GET',
        path: `/v1/accounts/${encodeURIComponent(input.accountRef)}`,
        key,
      });
      if (status < 200 || status >= 300) return null;
      const ref = typeof payload?.['id'] === 'string' ? payload['id'] : null;
      if (ref !== input.accountRef) return null;
      const country =
        typeof payload?.['country'] === 'string' &&
        payload['country'].length === 2
          ? payload['country'].toUpperCase()
          : null;
      if (!country) return null;
      const capabilities =
        payload?.['capabilities'] &&
        typeof payload['capabilities'] === 'object' &&
        !Array.isArray(payload['capabilities'])
          ? (payload['capabilities'] as Record<string, unknown>)
          : null;
      return { providerAccountRef: ref, countryCode: country, capabilities };
    } catch {
      return null;
    }
  }

  /**
   * Reads one payout destination as the connected account, to enrich a
   * verdict event with the destination's recorded shape (rail, currency,
   * last four). The account reference always comes from Kyron's own stored
   * row, never from anything the provider event or a caller supplied.
   */
  async fetchDestination(input: {
    accountRef: string;
    destinationRef: string;
  }): Promise<Record<string, unknown> | null> {
    const key = bachsSecretKey();
    if (!bachsConnectEnabled() || !key) return null;
    try {
      const { status, payload } = await bachsRequest({
        method: 'GET',
        path: `/v1/payouts/destinations/${encodeURIComponent(input.destinationRef)}`,
        key,
        accountRef: input.accountRef,
      });
      if (status < 200 || status >= 300) return null;
      const ref = typeof payload?.['id'] === 'string' ? payload['id'] : null;
      if (ref !== input.destinationRef) return null;
      return payload;
    } catch {
      return null;
    }
  }

  private refusal(
    what: string,
    status: number,
    payload: Record<string, unknown> | null,
  ): Error {
    if (status === 408 || status === 429 || status === 409) {
      return new Error(`Bachs ${what} outcome is unknown (HTTP ${status}).`);
    }
    if (status >= 400 && status < 500) {
      const code = bachsErrorCode(payload);
      return new Error(`Bachs refused ${what}: ${code}`);
    }
    return new Error(`Bachs ${what} outcome is unknown (HTTP ${status}).`);
  }
}

@Injectable()
export class BachsPayoutWebhookProvider extends PayoutWebhookProvider {
  readonly providerCode = BACHS_PROVIDER_CODE;

  isConfigured(): boolean {
    return (
      bachsPayoutMode() &&
      bachsSecretKey() !== null &&
      bachsWebhookSecret() !== null
    );
  }

  verifyAndParse(
    rawBody: Uint8Array,
    headers: Record<string, string | string[] | undefined>,
  ): Promise<NormalizedPayoutWebhookEvent> {
    const secret = bachsWebhookSecret();
    const given = headers['x-bachs-signature-v2'];
    const signature = Array.isArray(given) ? given[0] : given;
    if (!bachsPayoutMode() || !secret || !signature) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook signature rejected.'),
      );
    }
    if (!verifyBachsSignature(rawBody, signature, secret)) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook signature rejected.'),
      );
    }
    let body: {
      id?: unknown;
      type?: unknown;
      created_at?: unknown;
      account?: unknown;
      data?: Record<string, unknown> | null;
    };
    try {
      body = JSON.parse(Buffer.from(rawBody).toString('utf8')) as typeof body;
    } catch {
      return Promise.reject(
        new UnauthorizedException('Payout webhook event rejected.'),
      );
    }
    const eventType = typeof body.type === 'string' ? body.type : '';
    const eventId = typeof body.id === 'string' ? body.id : '';
    const data = body.data ?? {};
    const withdrawalId =
      typeof data['withdrawal_id'] === 'string'
        ? data['withdrawal_id']
        : undefined;
    // Connect events name the account they happened on in the envelope, and
    // destination verdicts name the destination in their data. Both are
    // kept on the stored event so a verdict can be correlated to the
    // connected account — and therefore the creator — without the payload,
    // which the durable inbox deliberately does not retain.
    const accountRef =
      typeof body.account === 'string' && body.account.startsWith('acct_')
        ? body.account
        : undefined;
    const destinationRef =
      typeof data['destination_id'] === 'string'
        ? data['destination_id']
        : undefined;
    if (!eventType || !eventId) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook event rejected.'),
      );
    }
    const reference =
      typeof data['reference'] === 'string' ? data['reference'] : '';
    // On a cross-currency payout the webhook's `amount` is denominated in the
    // funding balance's currency, while `to_amount` is what the destination
    // actually received. The withdrawal snapshot records the destination
    // side, so reconciliation must compare against `to_amount` when the
    // delivery carries one.
    const toCurrencyRaw = data['to_currency'];
    const toAmountRaw = data['to_amount'];
    const usesConversion =
      typeof toCurrencyRaw === 'string' &&
      typeof toAmountRaw === 'string' &&
      toAmountRaw !== '';
    const amountRaw = usesConversion ? toAmountRaw : data['amount'];
    const currencyRaw = usesConversion ? toCurrencyRaw : data['currency'];
    const currency =
      typeof currencyRaw === 'string' ? currencyRaw.toUpperCase() : '';
    // Terminal payout deliveries carry an amount; other events — a
    // destination approval, an account change — name no money, and rejecting
    // them for it would strand the provider's own evidence outside the
    // inbox. An event that does name an amount is parsed strictly.
    const amountMinor =
      typeof amountRaw === 'string'
        ? decimalStringToMinorUnits(amountRaw, currency)
        : null;
    if (amountRaw !== undefined && amountMinor === null) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook event rejected.'),
      );
    }
    const occurredAtRaw = body.created_at;
    const occurredAt =
      typeof occurredAtRaw === 'string' && occurredAtRaw
        ? new Date(occurredAtRaw)
        : new Date();
    return Promise.resolve({
      providerEventId: eventId,
      eventType,
      outcome:
        BACHS_TERMINAL_OUTCOMES[eventType] ??
        PayoutProviderEventOutcome.PENDING,
      ...(withdrawalId ? { providerTransferRef: withdrawalId } : {}),
      ...(accountRef ? { providerAccountRef: accountRef } : {}),
      ...(destinationRef ? { providerDestinationRef: destinationRef } : {}),
      ...(reference
        ? { idempotencyKey: referenceToIdempotencyKey(reference) }
        : {}),
      amountMinor: amountMinor,
      currency: currency || null,
      occurredAt,
    });
  }
}
