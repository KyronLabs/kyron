import { BadRequestException, UnauthorizedException } from '@nestjs/common';
import { createHmac } from 'node:crypto';
import { PayoutProviderEventOutcome } from '@prisma/client';
import {
  MOBILE_MONEY_CARRIER_CODES,
  readCreatorWithdrawalPolicy,
} from './creator-withdrawals.service';
import {
  PAYSTACK_PROVIDER_CODE,
  PaystackBankPayoutProvider,
  PaystackFxQuoteProvider,
  PaystackPayoutWebhookProvider,
  paystackPayoutCurrency,
} from './payout-paystack.providers';

const SECRET_KEY = 'sk_paystack_spec_key_0000000000000';

function withEnv(
  values: Record<string, string | undefined>,
  run: () => void | Promise<void>,
): Promise<void> {
  const saved: Record<string, string | undefined> = {};
  for (const [key, value] of Object.entries(values)) {
    saved[key] = process.env[key];
    if (value === undefined) {
      delete process.env[key];
    } else {
      process.env[key] = value;
    }
  }
  return (async () => {
    try {
      await run();
    } finally {
      for (const [key, value] of Object.entries(saved)) {
        if (value === undefined) {
          delete process.env[key];
        } else {
          process.env[key] = value;
        }
      }
    }
  })();
}

describe('paystack provider selection', () => {
  it('runs only in paystack mode with a secret key', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'paystack',
        PAYSTACK_SECRET_KEY: SECRET_KEY,
        PAYOUT_PAYSTACK_MINOR_PER_COIN: '8.5',
      },
      () => {
        expect(new PaystackFxQuoteProvider().isConfigured()).toBe(true);
        expect(new PaystackBankPayoutProvider().isConfigured()).toBe(true);
        expect(new PaystackPayoutWebhookProvider().isConfigured()).toBe(true);
        expect(paystackPayoutCurrency()).toBe('GHS');
      },
    );
  });

  it('stays unconfigured outside paystack mode', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'sandbox',
        PAYSTACK_SECRET_KEY: SECRET_KEY,
        PAYOUT_PAYSTACK_MINOR_PER_COIN: '8.5',
      },
      () => {
        expect(new PaystackFxQuoteProvider().isConfigured()).toBe(false);
        expect(new PaystackBankPayoutProvider().isConfigured()).toBe(false);
        expect(new PaystackPayoutWebhookProvider().isConfigured()).toBe(false);
      },
    );
  });

  it('keeps the withdrawal policy reader untouched', () => {
    expect(
      readCreatorWithdrawalPolicy({
        CREATOR_WITHDRAWALS_ENABLED: 'true',
        CREATOR_WITHDRAWAL_MIN_COINS: '100',
      }),
    ).toEqual({ enabled: true, minimumCoins: 100 });
  });
});

describe('paystack FX quotes', () => {
  it('quotes the configured corridor at the configured ratio', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'paystack',
        PAYSTACK_SECRET_KEY: SECRET_KEY,
        PAYOUT_PAYSTACK_MINOR_PER_COIN: '8.5',
      },
      async () => {
        const quote = await new PaystackFxQuoteProvider().quote({
          creatorId: 'creator-1',
          coinAmount: 100,
          targetCurrency: 'GHS',
        });
        expect(quote.providerCode).toBe(PAYSTACK_PROVIDER_CODE);
        expect(quote.currency).toBe('GHS');
        expect(quote.targetAmountMinor).toBe(850n);
        expect(quote.rateNumerator).toBe(85n);
        expect(quote.rateDenominator).toBe(10n);
      },
    );
  });

  it('refuses a corridor the business has not opened', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'paystack',
        PAYSTACK_SECRET_KEY: SECRET_KEY,
        PAYOUT_PAYSTACK_MINOR_PER_COIN: '8.5',
      },
      async () => {
        await expect(
          new PaystackFxQuoteProvider().quote({
            creatorId: 'creator-1',
            coinAmount: 100,
            targetCurrency: 'USD',
          }),
        ).rejects.toBeInstanceOf(BadRequestException);
      },
    );
  });
});

describe('paystack transfer submission', () => {
  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('submits a transfer keyed by the withdrawal idempotency key', async () => {
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'paystack', PAYSTACK_SECRET_KEY: SECRET_KEY },
      async () => {
        const fetchMock = jest.fn().mockResolvedValue(
          new Response(
            JSON.stringify({
              status: true,
              message: 'Transfer created',
              data: { transfer_code: 'TRF_abc123' },
            }),
            { status: 200 },
          ),
        );
        jest.spyOn(global, 'fetch').mockImplementation(fetchMock);

        const result = await new PaystackBankPayoutProvider().submit({
          providerCode: PAYSTACK_PROVIDER_CODE,
          providerRecipientRef: 'RCP_recipient',
          currency: 'GHS',
          amountMinor: 850n,
          idempotencyKey: 'payout:withdrawal-1',
        });

        expect(result).toEqual({
          accepted: true,
          providerTransferRef: 'TRF_abc123',
        });
        const [url, init] = fetchMock.mock.calls[0] as [
          string,
          { body?: string; headers?: Record<string, string> },
        ];
        expect(url).toBe('https://api.paystack.co/transfer');
        const body = JSON.parse(String(init?.body)) as Record<string, unknown>;
        expect(body).toMatchObject({
          source: 'balance',
          amount: 850,
          recipient: 'RCP_recipient',
          reference: 'payout:withdrawal-1',
          currency: 'GHS',
        });
        expect(String(init?.headers?.Authorization)).toBe(
          `Bearer ${SECRET_KEY}`,
        );
      },
    );
  });

  it('closes the attempt as rejected when Paystack refuses the transfer', async () => {
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'paystack', PAYSTACK_SECRET_KEY: SECRET_KEY },
      async () => {
        jest
          .spyOn(global, 'fetch')
          .mockResolvedValue(
            new Response(
              JSON.stringify({ status: false, message: 'Not found' }),
              { status: 404 },
            ),
          );

        const result = await new PaystackBankPayoutProvider().submit({
          providerCode: PAYSTACK_PROVIDER_CODE,
          providerRecipientRef: 'RCP_recipient',
          currency: 'GHS',
          amountMinor: 850n,
          idempotencyKey: 'payout:withdrawal-1',
        });
        expect(result).toEqual({
          accepted: false,
          errorCode: 'PAYSTACK_REJECTED',
        });
      },
    );
  });

  it('leaves the outcome unknown on a server failure', async () => {
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'paystack', PAYSTACK_SECRET_KEY: SECRET_KEY },
      async () => {
        jest
          .spyOn(global, 'fetch')
          .mockResolvedValue(
            new Response(JSON.stringify({ status: false }), { status: 503 }),
          );

        await expect(
          new PaystackBankPayoutProvider().submit({
            providerCode: PAYSTACK_PROVIDER_CODE,
            providerRecipientRef: 'RCP_recipient',
            currency: 'GHS',
            amountMinor: 850n,
            idempotencyKey: 'payout:withdrawal-1',
          }),
        ).rejects.toThrow('unknown');
      },
    );
  });
});

describe('paystack recipient creation', () => {
  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('creates a mobile money recipient for a Ghanaian wallet', async () => {
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'paystack', PAYSTACK_SECRET_KEY: SECRET_KEY },
      async () => {
        const fetchMock = jest.fn().mockResolvedValue(
          new Response(
            JSON.stringify({
              status: true,
              message: 'Recipient created',
              data: {
                recipient_code: 'RCP_new_1',
                details: { account_number: '0244000123' },
              },
            }),
            { status: 200 },
          ),
        );
        jest.spyOn(global, 'fetch').mockImplementation(fetchMock);

        const result = await new PaystackBankPayoutProvider().createRecipient({
          providerCode: PAYSTACK_PROVIDER_CODE,
          kind: 'mobile_money',
          currency: 'GHS',
          countryCode: 'GH',
          accountNumber: '0244000123',
          bankCode: 'MTN',
          accountName: 'Ama Mensah',
        });

        expect(result).toEqual({
          providerRecipientRef: 'RCP_new_1',
          accountLast4: '0123',
        });
        const [url, init] = fetchMock.mock.calls[0] as [
          string,
          { body?: string },
        ];
        expect(url).toBe('https://api.paystack.co/transferrecipient');
        expect(JSON.parse(String(init?.body))).toMatchObject({
          type: 'mobile_money',
          name: 'Ama Mensah',
          account_number: '0244000123',
          bank_code: 'MTN',
          currency: 'GHS',
        });
      },
    );
  });

  it('creates a bank recipient of the nuban kind', async () => {
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'paystack', PAYSTACK_SECRET_KEY: SECRET_KEY },
      async () => {
        const fetchMock = jest.fn().mockResolvedValue(
          new Response(
            JSON.stringify({
              status: true,
              data: { recipient_code: 'RCP_bank_1' },
            }),
            { status: 200 },
          ),
        );
        jest.spyOn(global, 'fetch').mockImplementation(fetchMock);

        const result = await new PaystackBankPayoutProvider().createRecipient({
          providerCode: PAYSTACK_PROVIDER_CODE,
          kind: 'bank',
          currency: 'GHS',
          countryCode: 'GH',
          accountNumber: '1234567890123',
          bankCode: 'ALG',
          accountName: 'Ama Mensah',
        });

        expect(result.providerRecipientRef).toBe('RCP_bank_1');
        const [, init] = fetchMock.mock.calls[0] as [string, { body?: string }];
        expect(JSON.parse(String(init?.body))).toMatchObject({
          type: 'nuban',
          bank_code: 'ALG',
        });
      },
    );
  });

  it("surfaces a refusal as the provider's own message", async () => {
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'paystack', PAYSTACK_SECRET_KEY: SECRET_KEY },
      async () => {
        jest
          .spyOn(global, 'fetch')
          .mockResolvedValue(
            new Response(
              JSON.stringify({ status: false, message: 'Invalid bank code' }),
              { status: 400 },
            ),
          );

        await expect(
          new PaystackBankPayoutProvider().createRecipient({
            providerCode: PAYSTACK_PROVIDER_CODE,
            kind: 'mobile_money',
            currency: 'GHS',
            countryCode: 'GH',
            accountNumber: '0244000123',
            bankCode: 'MTN',
            accountName: 'Ama Mensah',
          }),
        ).rejects.toThrow('Invalid bank code');
      },
    );
  });
});

describe('paystack webhook verification', () => {
  const provider = new PaystackPayoutWebhookProvider();
  const payload = JSON.stringify({
    event: 'transfer.success',
    data: {
      id: 4_013_927,
      transfer_code: 'TRF_abc123',
      reference: 'payout:withdrawal-1',
      amount: 850,
      currency: 'GHS',
      created_at: '2026-12-07T12:00:00.000Z',
    },
  });
  const raw = new Uint8Array(Buffer.from(payload, 'utf8'));
  const sign = (body: Uint8Array, key: string) =>
    createHmac('sha512', key).update(Buffer.from(body)).digest('hex');

  it('accepts a delivery signed with the secret key', async () => {
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'paystack', PAYSTACK_SECRET_KEY: SECRET_KEY },
      async () => {
        const event = await provider.verifyAndParse(raw, {
          'x-paystack-signature': sign(raw, SECRET_KEY),
        });
        expect(event.providerEventId).toBe('transfer.success:4013927');
        expect(event.eventType).toBe('transfer.success');
        expect(event.outcome).toBe(PayoutProviderEventOutcome.SUCCEEDED);
        expect(event.providerTransferRef).toBe('TRF_abc123');
        expect(event.idempotencyKey).toBe('payout:withdrawal-1');
        expect(event.amountMinor).toBe(850n);
        expect(event.currency).toBe('GHS');
        expect(event.occurredAt.toISOString()).toBe('2026-12-07T12:00:00.000Z');
      },
    );
  });

  it('rejects a forged or missing signature', async () => {
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'paystack', PAYSTACK_SECRET_KEY: SECRET_KEY },
      async () => {
        await expect(
          provider.verifyAndParse(raw, { 'x-paystack-signature': 'deadbeef' }),
        ).rejects.toBeInstanceOf(UnauthorizedException);
        await expect(provider.verifyAndParse(raw, {})).rejects.toBeInstanceOf(
          UnauthorizedException,
        );
      },
    );
  });

  it('maps failures and reversals to FAILED and other events to PENDING', async () => {
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'paystack', PAYSTACK_SECRET_KEY: SECRET_KEY },
      async () => {
        const parse = async (event: string) => {
          const body = new Uint8Array(
            Buffer.from(
              JSON.stringify({ event, data: { id: 1, amount: 850 } }),
              'utf8',
            ),
          );
          return provider.verifyAndParse(body, {
            'x-paystack-signature': sign(body, SECRET_KEY),
          });
        };
        expect((await parse('transfer.failed')).outcome).toBe(
          PayoutProviderEventOutcome.FAILED,
        );
        expect((await parse('transfer.reversed')).outcome).toBe(
          PayoutProviderEventOutcome.FAILED,
        );
        expect((await parse('transfer.pending')).outcome).toBe(
          PayoutProviderEventOutcome.PENDING,
        );
      },
    );
  });
});

describe('mobile money destination rules', () => {
  it('recognises exactly the three Ghanaian carriers', () => {
    expect([...MOBILE_MONEY_CARRIER_CODES].sort()).toEqual([
      'ATL',
      'MTN',
      'VOD',
    ]);
  });
});
