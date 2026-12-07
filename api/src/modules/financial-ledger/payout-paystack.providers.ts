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
} from './creator-withdrawals.service';
import {
  type NormalizedPayoutWebhookEvent,
  PayoutWebhookProvider,
} from './payout-reconciliation.service';

export const PAYSTACK_PROVIDER_CODE = 'paystack';

const PAYSTACK_API_BASE = 'https://api.paystack.co';

/**
 * Paystack payout providers. Paystack moves real money: transfers land in
 * Ghanaian bank accounts and mobile money wallets (MTN MoMo, Telecel Cash,
 * AirtelTigo Cash) today, with more corridors as the business verifies them.
 * These adapters sit behind the same abstract interfaces the sandbox fills,
 * so the withdrawal pipeline, the reconciliation semantics and the operator
 * surfaces do not change with the provider. Nothing here runs unless
 * PAYOUT_PROVIDER_MODE is exactly 'paystack' and a secret key is present.
 */
export function paystackPayoutMode(): boolean {
  return process.env.PAYOUT_PROVIDER_MODE === 'paystack';
}

function paystackSecretKey(): string | null {
  const key = process.env.PAYSTACK_SECRET_KEY?.trim() ?? '';
  return key.startsWith('sk_') && key.length >= 32 && key.length <= 255
    ? key
    : null;
}

/** The one currency whose payout corridor the business has opened. */
export function paystackPayoutCurrency(): string {
  const currency = process.env.PAYOUT_PAYSTACK_CURRENCY?.trim() ?? '';
  return /^[A-Z]{3}$/.test(currency) ? currency : 'GHS';
}

/** A decimal like "8.5" becomes the exact ratio 85/10. */
function minorPerCoin(): { numerator: bigint; denominator: bigint } | null {
  const raw = process.env.PAYOUT_PAYSTACK_MINOR_PER_COIN?.trim() ?? '';
  const match = /^(\d{1,9})(?:\.(\d{1,4}))?$/.exec(raw);
  if (!match) return null;
  const fraction = match[2] ?? '';
  const denominator = 10n ** BigInt(fraction.length);
  const numerator = BigInt(match[1] + fraction);
  return numerator > 0n ? { numerator, denominator } : null;
}

@Injectable()
export class PaystackFxQuoteProvider extends FxQuoteProvider {
  isConfigured(): boolean {
    return (
      paystackPayoutMode() &&
      paystackSecretKey() !== null &&
      minorPerCoin() !== null
    );
  }

  quote(input: {
    creatorId: string;
    coinAmount: number;
    targetCurrency: string;
  }): Promise<FxQuoteResult> {
    const ratio = minorPerCoin();
    if (!paystackPayoutMode() || !paystackSecretKey() || !ratio) {
      return Promise.reject(
        new Error('The Paystack FX provider is not configured.'),
      );
    }
    const currency = paystackPayoutCurrency();
    if (input.targetCurrency !== currency) {
      return Promise.reject(
        new BadRequestException(
          'Payouts in this currency are not offered yet.',
        ),
      );
    }
    return Promise.resolve({
      providerCode: PAYSTACK_PROVIDER_CODE,
      providerQuoteRef: `paystack_quote_${input.coinAmount}`,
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
export class PaystackBankPayoutProvider extends BankPayoutProvider {
  isConfigured(): boolean {
    return paystackPayoutMode() && paystackSecretKey() !== null;
  }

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
    const secret = paystackSecretKey();
    if (!paystackPayoutMode() || !secret) {
      throw new Error('The Paystack bank payout provider is not configured.');
    }
    const amount = Number(input.amountMinor);
    if (!Number.isSafeInteger(amount) || amount <= 0) {
      throw new Error('The payout amount is outside the supported range.');
    }
    let response: Response;
    try {
      response = await fetch(`${PAYSTACK_API_BASE}/transfer`, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${secret}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          source: 'balance',
          amount,
          recipient: input.providerRecipientRef,
          // Paystack deduplicates transfers by reference, so a retry of the
          // same attempt can never pay out twice.
          reference: input.idempotencyKey,
          currency: input.currency,
        }),
      });
    } catch (error) {
      // A network failure says nothing about whether the transfer exists;
      // the attempt must stay UNKNOWN for reconciliation, not FAILED.
      throw error instanceof Error ? error : new Error(String(error));
    }
    const payload = (await response.json().catch(() => null)) as {
      status?: boolean;
      message?: string;
      data?: { transfer_code?: string } | null;
    } | null;
    if (response.ok && payload?.status === true) {
      const transferCode = payload.data?.transfer_code;
      return {
        accepted: true,
        ...(transferCode ? { providerTransferRef: transferCode } : {}),
      };
    }
    if (response.status >= 400 && response.status < 500) {
      // Paystack refused the transfer outright: no money moved, so the
      // attempt can close as a provider-confirmed failure.
      return { accepted: false, errorCode: 'PAYSTACK_REJECTED' };
    }
    throw new Error(
      `Paystack transfer outcome is unknown (HTTP ${response.status}).`,
    );
  }
}

const PAYSTACK_TERMINAL_OUTCOMES: Record<string, PayoutProviderEventOutcome> = {
  'transfer.success': PayoutProviderEventOutcome.SUCCEEDED,
  'transfer.failed': PayoutProviderEventOutcome.FAILED,
  'transfer.reversed': PayoutProviderEventOutcome.FAILED,
};

@Injectable()
export class PaystackPayoutWebhookProvider extends PayoutWebhookProvider {
  readonly providerCode = PAYSTACK_PROVIDER_CODE;

  isConfigured(): boolean {
    return paystackPayoutMode() && paystackSecretKey() !== null;
  }

  verifyAndParse(
    rawBody: Uint8Array,
    headers: Record<string, string | string[] | undefined>,
  ): Promise<NormalizedPayoutWebhookEvent> {
    const secret = paystackSecretKey();
    const given = headers['x-paystack-signature'];
    const signature = Array.isArray(given) ? given[0] : given;
    if (!paystackPayoutMode() || !secret || !signature) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook signature rejected.'),
      );
    }
    // Paystack signs the exact bytes it sent with HMAC-SHA512 keyed by the
    // secret key; anything else never reaches the parser.
    const expected = createHmac('sha512', secret)
      .update(Buffer.from(rawBody))
      .digest('hex');
    const a = Buffer.from(signature, 'utf8');
    const b = Buffer.from(expected, 'utf8');
    if (a.length !== b.length || !timingSafeEqual(a, b)) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook signature rejected.'),
      );
    }
    let body: { event?: unknown; data?: Record<string, unknown> | null };
    try {
      body = JSON.parse(Buffer.from(rawBody).toString('utf8')) as typeof body;
    } catch {
      return Promise.reject(
        new UnauthorizedException('Payout webhook event rejected.'),
      );
    }
    const eventName = typeof body.event === 'string' ? body.event : '';
    const data = body.data ?? {};
    const transferCode =
      typeof data.transfer_code === 'string' ? data.transfer_code : undefined;
    const reference = typeof data.reference === 'string' ? data.reference : '';
    const eventKey =
      typeof data.id === 'number' || typeof data.id === 'string'
        ? String(data.id)
        : reference;
    if (!eventName || !eventKey) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook event rejected.'),
      );
    }
    const amount = data.amount;
    const amountMinor = BigInt(
      typeof amount === 'number' || typeof amount === 'string' ? amount : '0',
    );
    const currency =
      typeof data.currency === 'string' ? data.currency.toUpperCase() : '';
    const occurredAtRaw = data.created_at;
    const occurredAt =
      typeof occurredAtRaw === 'string' && occurredAtRaw
        ? new Date(occurredAtRaw)
        : new Date();
    return Promise.resolve({
      providerEventId: `${eventName}:${eventKey}`,
      eventType: eventName,
      outcome:
        PAYSTACK_TERMINAL_OUTCOMES[eventName] ??
        PayoutProviderEventOutcome.PENDING,
      ...(transferCode ? { providerTransferRef: transferCode } : {}),
      ...(reference ? { idempotencyKey: reference } : {}),
      amountMinor,
      currency,
      occurredAt,
    });
  }
}
