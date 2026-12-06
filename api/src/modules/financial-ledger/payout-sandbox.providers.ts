import { UnauthorizedException, Injectable } from '@nestjs/common';
import { timingSafeEqual } from 'node:crypto';
import {
  BankPayoutProvider,
  FxQuoteProvider,
  type FxQuoteResult,
} from './creator-withdrawals.service';
import {
  type NormalizedPayoutWebhookEvent,
  PayoutWebhookProvider,
} from './payout-reconciliation.service';

export const SANDBOX_PROVIDER_CODE = 'sandbox';

const SANDBOX_OUTCOMES = ['PENDING', 'SUCCEEDED', 'FAILED'] as const;

function readString(value: unknown): string {
  return typeof value === 'string' ? value : '';
}

/**
 * Sandbox payout providers. They make the whole withdrawal loop executable
 * in a test environment without touching a real bank: the FX adapter uses a
 * fixed coins-to-minor-units ratio from the environment, the bank adapter
 * accepts every transfer idempotently, and the webhook adapter authenticates
 * deliveries with a shared secret. Nothing here is enabled unless
 * PAYOUT_PROVIDER_MODE is exactly 'sandbox'; production providers replace
 * these behind the same abstract interfaces.
 */
export function sandboxPayoutMode(): boolean {
  return process.env.PAYOUT_PROVIDER_MODE === 'sandbox';
}

/** A decimal like "8.5" becomes the exact ratio 85/10. */
export function sandboxMinorPerCoin(): {
  numerator: bigint;
  denominator: bigint;
} | null {
  const raw = process.env.PAYOUT_SANDBOX_MINOR_PER_COIN?.trim() ?? '';
  const match = /^(\d{1,9})(?:\.(\d{1,4}))?$/.exec(raw);
  if (!match) return null;
  const fraction = match[2] ?? '';
  const denominator = 10n ** BigInt(fraction.length);
  const numerator = BigInt(match[1] + fraction);
  return numerator > 0n ? { numerator, denominator } : null;
}

function sandboxWebhookSecret(): string | null {
  const secret = process.env.PAYOUT_SANDBOX_WEBHOOK_SECRET?.trim() ?? '';
  return secret.length >= 16 && secret.length <= 255 ? secret : null;
}

function secretMatches(given: string | undefined, expected: string) {
  if (!given) return false;
  const a = Buffer.from(given, 'utf8');
  const b = Buffer.from(expected, 'utf8');
  return a.length === b.length && timingSafeEqual(a, b);
}

@Injectable()
export class SandboxFxQuoteProvider extends FxQuoteProvider {
  isConfigured(): boolean {
    return sandboxPayoutMode() && sandboxMinorPerCoin() !== null;
  }

  quote(input: {
    creatorId: string;
    coinAmount: number;
    targetCurrency: string;
  }): Promise<FxQuoteResult> {
    const ratio = sandboxMinorPerCoin();
    if (!sandboxPayoutMode() || !ratio) {
      return Promise.reject(
        new Error('The sandbox FX provider is not configured.'),
      );
    }
    return Promise.resolve({
      providerCode: SANDBOX_PROVIDER_CODE,
      providerQuoteRef: `sandbox_quote_${input.coinAmount}`,
      currency: input.targetCurrency,
      targetAmountMinor:
        (BigInt(input.coinAmount) * ratio.numerator) / ratio.denominator,
      rateNumerator: ratio.numerator,
      rateDenominator: ratio.denominator,
      expiresAt: new Date(Date.now() + 10 * 60_000),
    });
  }
}

@Injectable()
export class SandboxBankPayoutProvider extends BankPayoutProvider {
  isConfigured(): boolean {
    return sandboxPayoutMode();
  }

  submit(input: {
    providerCode: string;
    providerRecipientRef: string;
    currency: string;
    amountMinor: bigint;
    idempotencyKey: string;
  }): Promise<{ accepted: boolean; providerTransferRef?: string }> {
    if (!sandboxPayoutMode()) {
      return Promise.reject(
        new Error('The sandbox bank provider is not configured.'),
      );
    }
    return Promise.resolve({
      accepted: true,
      providerTransferRef: `sandbox_transfer_${input.idempotencyKey}`,
    });
  }
}

@Injectable()
export class SandboxPayoutWebhookProvider extends PayoutWebhookProvider {
  readonly providerCode = SANDBOX_PROVIDER_CODE;

  isConfigured(): boolean {
    return sandboxPayoutMode() && sandboxWebhookSecret() !== null;
  }

  verifyAndParse(
    _rawBody: Uint8Array,
    headers: Record<string, string | string[] | undefined>,
  ): Promise<NormalizedPayoutWebhookEvent> {
    const secret = sandboxWebhookSecret();
    const given = headers['x-payout-webhook-secret'];
    const header = Array.isArray(given) ? given[0] : given;
    if (!sandboxPayoutMode() || !secret || !secretMatches(header, secret)) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook secret rejected.'),
      );
    }
    const body = JSON.parse(Buffer.from(_rawBody).toString('utf8')) as Record<
      string,
      unknown
    >;
    const rawOutcome = readString(body.outcome);
    const outcome = SANDBOX_OUTCOMES.find((value) => value === rawOutcome);
    if (!outcome) {
      return Promise.reject(
        new UnauthorizedException('Payout webhook event rejected.'),
      );
    }
    const occurredAtRaw = body.occurredAt;
    const occurredAt =
      typeof occurredAtRaw === 'number'
        ? new Date(occurredAtRaw)
        : new Date(readString(occurredAtRaw));
    return Promise.resolve({
      providerEventId: readString(body.providerEventId),
      eventType: readString(body.eventType),
      outcome,
      providerTransferRef: body.providerTransferRef
        ? readString(body.providerTransferRef)
        : undefined,
      idempotencyKey: body.idempotencyKey
        ? readString(body.idempotencyKey)
        : undefined,
      amountMinor: BigInt(
        typeof body.amountMinor === 'string' ||
          typeof body.amountMinor === 'number'
          ? body.amountMinor
          : '0',
      ),
      currency: readString(body.currency),
      occurredAt,
    });
  }
}
