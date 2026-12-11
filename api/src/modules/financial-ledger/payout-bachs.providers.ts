import {
  BadRequestException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { createHmac, timingSafeEqual } from 'node:crypto';
import { PayoutProviderEventOutcome } from '@prisma/client';
import {
  BankPayoutProvider,
  FxQuoteProvider,
  type FxQuoteResult,
  type PayoutRecipientResult,
} from './creator-withdrawals.service';
import {
  type NormalizedPayoutWebhookEvent,
  PayoutWebhookProvider,
} from './payout-reconciliation.service';

export const BACHS_PROVIDER_CODE = 'bachs';

/** Webhook signature freshness, in seconds, per the Bachs verification guide. */
const BACHS_SIGNATURE_TOLERANCE_SECONDS = 300;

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

function readBachsSecretKey(): {
  key: string;
  environment: BachsEnvironment;
} | null {
  const key = process.env.BACHS_SECRET_KEY?.trim() ?? '';
  const match = /^(sk_sandbox_|sk_live_)\S+$/.exec(key);
  if (!match || key.length < 32 || key.length > 255) return null;
  return {
    key,
    environment: key.startsWith('sk_sandbox_') ? 'sandbox' : 'live',
  };
}

/**
 * The environment follows the key prefix, never a separate switch, so a
 * sandbox key can never call the production API and a live key can never
 * call the sandbox. The two environments share nothing: not balances, not
 * destinations, not webhook endpoints.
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

/** The one currency whose payout corridor the business has opened. */
export function bachsPayoutCurrency(): string {
  const currency = process.env.PAYOUT_BACHS_CURRENCY?.trim() ?? '';
  return /^[A-Z]{3}$/.test(currency) ? currency : 'GHS';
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
 * Bachs amounts are decimal strings at the currency's precision, never minor
 * units. Every fiat corridor Kyron pays out uses two decimal places, so the
 * conversion is exact and no floating-point arithmetic is involved.
 */
export function minorUnitsToDecimalString(amountMinor: bigint): string {
  if (amountMinor <= 0n) {
    throw new Error('The payout amount must be a positive minor-unit value.');
  }
  const whole = amountMinor / 100n;
  const remainder = amountMinor % 100n;
  return `${whole}.${remainder.toString().padStart(2, '0')}`;
}

/** The exact inverse, rejecting anything that is not a two-decimal amount. */
export function decimalStringToMinorUnits(amount: string): bigint | null {
  const match = /^(\d+)(?:\.(\d{1,2}))?$/.exec(amount.trim());
  if (!match) return null;
  const fraction = (match[2] ?? '').padEnd(2, '0');
  return BigInt(match[1] + fraction);
}

async function bachsRequest(input: {
  method: 'POST' | 'GET';
  path: string;
  key: string;
  body?: unknown;
  idempotencyKey?: string;
}): Promise<{ status: number; payload: Record<string, unknown> | null }> {
  let response: Response;
  try {
    response = await fetch(`${bachsApiBaseUrl()}${input.path}`, {
      method: input.method,
      headers: {
        Authorization: `Bearer ${input.key}`,
        Accept: 'application/json',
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

  quote(input: {
    creatorId: string;
    coinAmount: number;
    targetCurrency: string;
  }): Promise<FxQuoteResult> {
    const ratio = minorPerCoin();
    if (!bachsPayoutMode() || !bachsSecretKey() || !ratio) {
      return Promise.reject(
        new Error('The Bachs FX provider is not configured.'),
      );
    }
    const currency = bachsPayoutCurrency();
    if (input.targetCurrency !== currency) {
      return Promise.reject(
        new BadRequestException(
          'Payouts in this currency are not offered yet.',
        ),
      );
    }
    return Promise.resolve({
      providerCode: BACHS_PROVIDER_CODE,
      providerQuoteRef: `bachs_quote_${input.coinAmount}`,
      currency,
      targetAmountMinor:
        (BigInt(input.coinAmount) * ratio.numerator) / ratio.denominator,
      rateNumerator: ratio.numerator,
      rateDenominator: ratio.denominator,
      expiresAt: new Date(Date.now() + 10 * 60_000),
    });
  }
}

@Injectable()
export class BachsBankPayoutProvider extends BankPayoutProvider {
  isConfigured(): boolean {
    return bachsPayoutMode() && bachsSecretKey() !== null;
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
    const { status, payload } = await bachsRequest({
      method: 'POST',
      path: '/v1/payouts/destinations',
      key,
      body: {
        name: input.accountName,
        type,
        currency: input.currency,
        account_number: input.accountNumber,
        bank_code: input.bankCode,
      },
    });
    if (status >= 200 && status < 300) {
      const id = typeof payload?.['id'] === 'string' ? payload['id'] : null;
      if (!id) {
        throw new Error('Bachs returned no payout destination id.');
      }
      const recorded =
        typeof payload?.['account_number'] === 'string'
          ? payload['account_number']
          : input.accountNumber;
      const last4 = recorded.replace(/\D/g, '').slice(-4);
      return {
        providerRecipientRef: id,
        ...(last4.length === 4 ? { accountLast4: last4 } : {}),
      };
    }
    if (status >= 400 && status < 500) {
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
  }): Promise<{
    accepted: boolean;
    providerTransferRef?: string;
    errorCode?: string;
  }> {
    const key = bachsSecretKey();
    if (!bachsPayoutMode() || !key) {
      throw new Error('The Bachs bank payout provider is not configured.');
    }
    const amount = minorUnitsToDecimalString(input.amountMinor);
    const { status, payload } = await bachsRequest({
      method: 'POST',
      path: '/v1/payouts',
      key,
      body: {
        destination: input.providerRecipientRef,
        amount,
        reference: input.idempotencyKey,
      },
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
    if (!eventType || !eventId) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook event rejected.'),
      );
    }
    const reference =
      typeof data['reference'] === 'string' ? data['reference'] : '';
    const amountRaw = data['amount'];
    const amountMinor =
      typeof amountRaw === 'string'
        ? decimalStringToMinorUnits(amountRaw)
        : null;
    if (amountMinor === null) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook event rejected.'),
      );
    }
    const currencyRaw = data['currency'];
    const currency =
      typeof currencyRaw === 'string' ? currencyRaw.toUpperCase() : '';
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
      ...(reference ? { idempotencyKey: reference } : {}),
      amountMinor,
      currency,
      occurredAt,
    });
  }
}
