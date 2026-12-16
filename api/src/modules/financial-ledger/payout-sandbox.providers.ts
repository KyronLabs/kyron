import { UnauthorizedException, Injectable } from '@nestjs/common';
import { createHash, timingSafeEqual } from 'node:crypto';
import { PayoutProviderEventOutcome } from '@prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import {
  BankPayoutProvider,
  FxQuoteProvider,
  PayoutSettlementSink,
  type FxQuoteResult,
} from './creator-withdrawals.service';
import {
  PayoutReconciliationService,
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
  readonly providerCode = SANDBOX_PROVIDER_CODE;

  isConfigured(): boolean {
    return sandboxPayoutMode();
  }

  /**
   * Answers with a stable stand-in recipient reference derived from the
   * account details, so recording the same destination twice is idempotent
   * and the capture flow is exercisable end to end without a provider.
   */
  createRecipient(input: {
    providerCode: string;
    kind: string;
    currency: string;
    countryCode: string;
    accountNumber: string;
    bankCode: string;
    accountName: string;
  }): Promise<{ providerRecipientRef: string; accountLast4: string }> {
    if (!sandboxPayoutMode()) {
      return Promise.reject(
        new Error('The sandbox bank provider is not configured.'),
      );
    }
    const fingerprint = createHash('sha256')
      .update(
        JSON.stringify([
          input.kind,
          input.currency,
          input.countryCode,
          input.accountNumber,
          input.bankCode,
          input.accountName,
        ]),
      )
      .digest('hex');
    return Promise.resolve({
      providerRecipientRef: `acct_test_${fingerprint.slice(0, 16)}`,
      accountLast4: input.accountNumber.replace(/\D/g, '').slice(-4),
    });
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

/**
 * Settles sandbox transfers internally right after they are submitted, so the
 * test loop runs without hand-delivered webhooks. It writes the same provider
 * event a webhook delivery would produce and reconciles it through the normal
 * path, so every ledger semantic stays identical. Enabled only when
 * PAYOUT_PROVIDER_MODE is 'sandbox' and PAYOUT_SANDBOX_AUTO_SETTLE is 'true'.
 */
@Injectable()
export class SandboxAutoSettlement extends PayoutSettlementSink {
  constructor(
    private readonly prisma: PrismaService,
    private readonly reconciliation: PayoutReconciliationService,
  ) {
    super();
  }

  private enabled(): boolean {
    return (
      sandboxPayoutMode() && process.env.PAYOUT_SANDBOX_AUTO_SETTLE === 'true'
    );
  }

  async settle(input: {
    withdrawalId: string;
    idempotencyKey: string;
    providerTransferRef: string;
    amountMinor: bigint;
    currency: string;
  }): Promise<void> {
    if (!this.enabled()) return;
    const providerEventId = `sandbox_auto_${input.withdrawalId}`;
    const payload = JSON.stringify({
      providerEventId,
      eventType: 'transfer.settled',
      outcome: 'SUCCEEDED',
      providerTransferRef: input.providerTransferRef,
      idempotencyKey: input.idempotencyKey,
      amountMinor: input.amountMinor.toString(),
      currency: input.currency,
    });
    const created = await this.prisma.payoutProviderEvent.create({
      data: {
        providerCode: SANDBOX_PROVIDER_CODE,
        providerEventId,
        eventType: 'transfer.settled',
        payloadHash: createHash('sha256').update(payload).digest('hex'),
        outcome: PayoutProviderEventOutcome.SUCCEEDED,
        providerTransferRef: input.providerTransferRef,
        providerIdempotencyKey: input.idempotencyKey,
        amountMinor: input.amountMinor,
        currency: input.currency,
        providerOccurredAt: new Date(),
      },
      select: { id: true },
    });
    await this.reconciliation.reconcile(created.id);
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
