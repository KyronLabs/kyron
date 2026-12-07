import { UnauthorizedException } from '@nestjs/common';
import {
  SandboxBankPayoutProvider,
  SandboxFxQuoteProvider,
  SandboxPayoutWebhookProvider,
  sandboxMinorPerCoin,
} from './payout-sandbox.providers';
import { PayoutWebhooksController } from './payout-webhooks.controller';
import type { PayoutReconciliationService } from './payout-reconciliation.service';

const originalEnv = { ...process.env };

afterAll(() => {
  process.env = originalEnv;
});

describe('sandbox payout providers', () => {
  describe('sandboxMinorPerCoin', () => {
    it('parses a decimal into an exact ratio', () => {
      process.env.PAYOUT_SANDBOX_MINOR_PER_COIN = '8.5';
      expect(sandboxMinorPerCoin()).toEqual({
        numerator: 85n,
        denominator: 10n,
      });
      process.env.PAYOUT_SANDBOX_MINOR_PER_COIN = '9';
      expect(sandboxMinorPerCoin()).toEqual({ numerator: 9n, denominator: 1n });
      process.env.PAYOUT_SANDBOX_MINOR_PER_COIN = 'fast';
      expect(sandboxMinorPerCoin()).toBeNull();
      process.env.PAYOUT_SANDBOX_MINOR_PER_COIN = '0.0000';
      expect(sandboxMinorPerCoin()).toBeNull();
    });
  });

  describe('fx quotes', () => {
    const provider = new SandboxFxQuoteProvider();

    it('is unconfigured outside sandbox mode or without a ratio', () => {
      delete process.env.PAYOUT_PROVIDER_MODE;
      process.env.PAYOUT_SANDBOX_MINOR_PER_COIN = '8.5';
      expect(provider.isConfigured()).toBe(false);
      process.env.PAYOUT_PROVIDER_MODE = 'sandbox';
      expect(provider.isConfigured()).toBe(true);
      delete process.env.PAYOUT_SANDBOX_MINOR_PER_COIN;
      expect(provider.isConfigured()).toBe(false);
      process.env.PAYOUT_SANDBOX_MINOR_PER_COIN = '8.5';
    });

    it('floors the converted amount and bounds the quote in time', async () => {
      process.env.PAYOUT_PROVIDER_MODE = 'sandbox';
      process.env.PAYOUT_SANDBOX_MINOR_PER_COIN = '8.5';
      const quote = await provider.quote({
        creatorId: 'creator-1',
        coinAmount: 505,
        targetCurrency: 'USD',
      });
      expect(quote.targetAmountMinor).toBe(4292n);
      expect(quote.rateNumerator).toBe(85n);
      expect(quote.rateDenominator).toBe(10n);
      expect(quote.currency).toBe('USD');
      expect(quote.expiresAt.getTime()).toBeGreaterThan(Date.now());
    });
  });

  describe('bank submission', () => {
    it('accepts idempotently inside sandbox mode', async () => {
      const provider = new SandboxBankPayoutProvider();
      delete process.env.PAYOUT_PROVIDER_MODE;
      expect(provider.isConfigured()).toBe(false);
      process.env.PAYOUT_PROVIDER_MODE = 'sandbox';
      const result = await provider.submit({
        providerCode: 'sandbox',
        providerRecipientRef: 'recipient-1',
        currency: 'USD',
        amountMinor: 4250n,
        idempotencyKey: 'payout:abc',
      });
      expect(result.accepted).toBe(true);
      expect(result.providerTransferRef).toBe('sandbox_transfer_payout:abc');
    });

    it('derives a stable stand-in recipient from the account details', async () => {
      const provider = new SandboxBankPayoutProvider();
      process.env.PAYOUT_PROVIDER_MODE = 'sandbox';
      const input = {
        providerCode: 'sandbox',
        kind: 'mobile_money' as const,
        currency: 'GHS',
        countryCode: 'GH',
        accountNumber: '0244000123',
        bankCode: 'MTN',
        accountName: 'Ama Mensah',
      };
      const first = await provider.createRecipient(input);
      const second = await provider.createRecipient(input);
      expect(first.providerRecipientRef).toMatch(/^acct_test_[0-9a-f]{16}$/);
      expect(first.providerRecipientRef).toBe(second.providerRecipientRef);
      expect(first.accountLast4).toBe('0123');
    });
  });

  describe('webhook verification', () => {
    const provider = new SandboxPayoutWebhookProvider();
    const event = {
      providerEventId: 'evt-1',
      eventType: 'transfer.settled',
      outcome: 'SUCCEEDED',
      providerTransferRef: 'sandbox_transfer_payout:abc',
      idempotencyKey: 'payout:abc',
      amountMinor: '4250',
      currency: 'USD',
      occurredAt: new Date('2026-12-06T12:00:00Z').toISOString(),
    };

    it('rejects deliveries without the shared secret', async () => {
      process.env.PAYOUT_PROVIDER_MODE = 'sandbox';
      process.env.PAYOUT_SANDBOX_WEBHOOK_SECRET = 'a-sufficient-secret-01';
      expect(provider.isConfigured()).toBe(true);
      const raw = new TextEncoder().encode(JSON.stringify(event));
      await expect(provider.verifyAndParse(raw, {})).rejects.toBeInstanceOf(
        UnauthorizedException,
      );
    });

    it('accepts an authenticated delivery and normalizes it', async () => {
      const raw = new TextEncoder().encode(JSON.stringify(event));
      const parsed = await provider.verifyAndParse(raw, {
        'x-payout-webhook-secret': 'a-sufficient-secret-01',
      });
      expect(parsed.providerEventId).toBe('evt-1');
      expect(parsed.outcome).toBe('SUCCEEDED');
      expect(parsed.amountMinor).toBe(4250n);
      expect(parsed.occurredAt.toISOString()).toBe('2026-12-06T12:00:00.000Z');
    });

    it('rejects an unknown outcome', async () => {
      const raw = new TextEncoder().encode(
        JSON.stringify({ ...event, outcome: 'MAYBE' }),
      );
      await expect(
        provider.verifyAndParse(raw, {
          'x-payout-webhook-secret': 'a-sufficient-secret-01',
        }),
      ).rejects.toBeInstanceOf(UnauthorizedException);
    });

    it('is unconfigured without a strong secret', () => {
      process.env.PAYOUT_PROVIDER_MODE = 'sandbox';
      process.env.PAYOUT_SANDBOX_WEBHOOK_SECRET = 'short';
      expect(provider.isConfigured()).toBe(false);
    });
  });
});

describe('payout webhook ingress', () => {
  function controller(result: {
    status: string;
    eventId?: string;
    outcome?: string;
  }) {
    const reconciliation = {
      ingest: jest.fn(() => result),
      reconcile: jest.fn(() => ({ status: 'APPLIED' })),
    };
    return new PayoutWebhooksController(
      reconciliation as unknown as PayoutReconciliationService,
    );
  }

  it('reconciles immediately after a fresh delivery', async () => {
    const outcome = await controller({
      status: 'RECEIVED',
      eventId: 'evt-id-1',
    }).ingest(
      'sandbox',
      {} as never,
      { 'x-payout-webhook-secret': 'x' },
      { ok: true },
    );
    expect(outcome).toEqual({
      status: 'RECEIVED',
      eventId: 'evt-id-1',
      outcome: { status: 'APPLIED' },
    });
  });

  it('returns duplicates without reconciling', async () => {
    const outcome = await controller({ status: 'DUPLICATE' }).ingest(
      'sandbox',
      {} as never,
      {},
      { ok: true },
    );
    expect(outcome).toEqual({ status: 'DUPLICATE' });
  });
});
