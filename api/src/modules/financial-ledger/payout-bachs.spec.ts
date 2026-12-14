import { BadRequestException, UnauthorizedException } from '@nestjs/common';
import { createHmac } from 'node:crypto';
import { PayoutProviderEventOutcome } from '@prisma/client';
import { readCreatorWithdrawalPolicy } from './creator-withdrawals.service';
import {
  BACHS_PROVIDER_CODE,
  BachsBankPayoutProvider,
  BachsFxQuoteProvider,
  BachsPayoutWebhookProvider,
  bachsApiBaseUrl,
  bachsBalanceCurrency,
  bachsEnvironment,
  bachsPayoutCurrency,
  decimalStringToMinorUnits,
  decimalStringToRatio,
  idempotencyKeyToReference,
  minorUnitsToDecimalString,
  normalizeMobilePhoneNumber,
  referenceToIdempotencyKey,
  roundedQuoteSource,
  verifyBachsSignature,
} from './payout-bachs.providers';

const SECRET_KEY = 'sk_sandbox_bachs_spec_key_0000000000000';
const WEBHOOK_SECRET = 'whsec_bachs_spec_signing_secret_00000000';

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

function sign(secret: string, timestamp: number, body: string): string {
  return createHmac('sha256', secret)
    .update(`${timestamp}.${body}`)
    .digest('hex');
}

function signatureHeader(
  secret: string,
  timestamp: number,
  body: string,
  extraVersions: string[] = [],
): string {
  return [
    `t=${timestamp}`,
    ...extraVersions.map((value) => `v1=${value}`),
    `v1=${sign(secret, timestamp, body)}`,
  ].join(',');
}

describe('bachs provider selection', () => {
  it('runs only in bachs mode with a prefixed secret key', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
        BACHS_WEBHOOK_SECRET: WEBHOOK_SECRET,
        PAYOUT_BACHS_MINOR_PER_COIN: '8.5',
      },
      () => {
        expect(new BachsFxQuoteProvider().isConfigured()).toBe(true);
        expect(new BachsBankPayoutProvider().isConfigured()).toBe(true);
        expect(new BachsPayoutWebhookProvider().isConfigured()).toBe(true);
        expect(bachsPayoutCurrency()).toBe('GHS');
        expect(bachsApiBaseUrl()).toBe('https://sandbox-api.bachs.io');
        expect(bachsEnvironment()).toBe('sandbox');
      },
    );
  });

  it('stays unconfigured outside bachs mode', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'sandbox',
        BACHS_SECRET_KEY: SECRET_KEY,
        BACHS_WEBHOOK_SECRET: WEBHOOK_SECRET,
        PAYOUT_BACHS_MINOR_PER_COIN: '8.5',
      },
      () => {
        expect(new BachsFxQuoteProvider().isConfigured()).toBe(false);
        expect(new BachsBankPayoutProvider().isConfigured()).toBe(false);
        expect(new BachsPayoutWebhookProvider().isConfigured()).toBe(false);
      },
    );
  });

  it('stays unconfigured without a key or with a malformed one', async () => {
    await withEnv({ PAYOUT_PROVIDER_MODE: 'bachs' }, () => {
      expect(new BachsBankPayoutProvider().isConfigured()).toBe(false);
      expect(new BachsPayoutWebhookProvider().isConfigured()).toBe(false);
    });
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
        BACHS_WEBHOOK_SECRET: 'not-a-whsec-secret',
      },
      () => {
        expect(new BachsPayoutWebhookProvider().isConfigured()).toBe(false);
      },
    );
    await withEnv(
      { PAYOUT_PROVIDER_MODE: 'bachs', BACHS_SECRET_KEY: 'not-a-bachs-key' },
      () => {
        expect(new BachsBankPayoutProvider().isConfigured()).toBe(false);
        expect(bachsApiBaseUrl()).toBeNull();
      },
    );
  });

  it('derives the live base url only from a live key the deployment allows', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: 'sk_live_bachs_spec_key_000000000000000',
        PAYOUT_BACHS_ALLOW_LIVE: 'true',
      },
      () => {
        expect(bachsApiBaseUrl()).toBe('https://api.bachs.io');
        expect(bachsEnvironment()).toBe('live');
      },
    );
  });

  it('treats a live key as unconfigured without the deployment-level allowance', async () => {
    const liveEnv = {
      PAYOUT_PROVIDER_MODE: 'bachs',
      BACHS_SECRET_KEY: 'sk_live_bachs_spec_key_000000000000000',
    };
    await withEnv(liveEnv, () => {
      expect(new BachsBankPayoutProvider().isConfigured()).toBe(false);
      expect(new BachsFxQuoteProvider().isConfigured()).toBe(false);
      expect(new BachsPayoutWebhookProvider().isConfigured()).toBe(false);
      expect(bachsApiBaseUrl()).toBeNull();
      expect(bachsEnvironment()).toBeNull();
    });
    await withEnv({ ...liveEnv, PAYOUT_BACHS_ALLOW_LIVE: 'TRUE' }, () => {
      expect(new BachsBankPayoutProvider().isConfigured()).toBe(false);
    });
    await withEnv({ ...liveEnv, PAYOUT_BACHS_ALLOW_LIVE: '1' }, () => {
      expect(new BachsBankPayoutProvider().isConfigured()).toBe(false);
    });
    await withEnv({ ...liveEnv, PAYOUT_BACHS_ALLOW_LIVE: 'true ' }, () => {
      expect(bachsApiBaseUrl()).toBe('https://api.bachs.io');
    });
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

describe('bachs FX quotes', () => {
  it('quotes the configured corridor at the configured ratio', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
        PAYOUT_BACHS_MINOR_PER_COIN: '8.5',
        PAYOUT_BACHS_BALANCE_CURRENCY: 'GHS',
      },
      async () => {
        const quote = await new BachsFxQuoteProvider().quote({
          creatorId: 'creator-1',
          coinAmount: 100,
          targetCurrency: 'GHS',
        });
        expect(quote.providerCode).toBe(BACHS_PROVIDER_CODE);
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
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
        PAYOUT_BACHS_MINOR_PER_COIN: '8.5',
        PAYOUT_BACHS_CURRENCY: 'GHS',
      },
      async () => {
        await expect(
          new BachsFxQuoteProvider().quote({
            creatorId: 'creator-1',
            coinAmount: 100,
            targetCurrency: 'NGN',
          }),
        ).rejects.toThrow(BadRequestException);
      },
    );
  });

  it('refuses to quote while unconfigured', async () => {
    await withEnv({ PAYOUT_PROVIDER_MODE: undefined }, async () => {
      await expect(
        new BachsFxQuoteProvider().quote({
          creatorId: 'creator-1',
          coinAmount: 100,
          targetCurrency: 'GHS',
        }),
      ).rejects.toThrow('not configured');
    });
  });
});

describe('bachs cross-currency FX quote validation', () => {
  const quotePayload = (overrides: Record<string, unknown> = {}) => ({
    quote_id: 'pqt_1a2b3c4d5e6f',
    from_currency: 'USD',
    to_currency: 'GHS',
    from_amount: '0.64',
    to_amount: '8.63',
    exchange_rate: '13.4875',
    expires_at: new Date(Date.now() + 20_000).toISOString(),
    ...overrides,
  });

  const quoteWithResponses = async (
    responses: Array<Record<string, unknown>>,
    envOverrides: Record<string, string> = {},
  ) => {
    const original = globalThis.fetch;
    const bodies: Array<Record<string, unknown>> = [];
    let call = 0;
    globalThis.fetch = ((
      _url: string | URL,
      init?: { headers?: unknown; body?: unknown },
    ) => {
      bodies.push(JSON.parse(String(init?.body)) as Record<string, unknown>);
      const payload = responses[Math.min(call, responses.length - 1)];
      call += 1;
      return Promise.resolve(
        new Response(JSON.stringify(payload), {
          status: 201,
          headers: { 'Content-Type': 'application/json' },
        }),
      );
    }) as typeof fetch;
    let result: Awaited<ReturnType<BachsFxQuoteProvider['quote']>> | undefined;
    const targetCurrency = envOverrides.PAYOUT_BACHS_CURRENCY ?? 'GHS';
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
          PAYOUT_BACHS_MINOR_PER_COIN: '8.5',
          PAYOUT_BACHS_CURRENCY: 'GHS',
          ...envOverrides,
        },
        async () => {
          result = await new BachsFxQuoteProvider().quote({
            creatorId: 'creator-1',
            coinAmount: 100,
            targetCurrency,
          });
        },
      );
    } finally {
      globalThis.fetch = original;
    }
    return { bodies, result };
  };

  it('prices a USD-funded GHS payout from the documented quote fields', async () => {
    const { bodies, result } = await quoteWithResponses([
      quotePayload({ quote_id: 'pqt_probe' }),
      quotePayload({ quote_id: 'pqt_real' }),
    ]);
    expect(bodies[1]).toEqual({
      from_currency: 'USD',
      to_currency: 'GHS',
      amount: '0.64',
    });
    expect(result?.providerQuoteRef).toBe('pqt_real');
    expect(result?.targetAmountMinor).toBe(863n);
  });

  it('sizes a mixed-precision corridor across both minor units', async () => {
    const { bodies, result } = await quoteWithResponses(
      [
        quotePayload({
          quote_id: 'pqt_probe',
          from_currency: 'USD',
          to_currency: 'UGX',
          from_amount: '1.00',
          to_amount: '3700',
          exchange_rate: '3700',
        }),
        quotePayload({
          quote_id: 'pqt_real',
          from_currency: 'USD',
          to_currency: 'UGX',
          from_amount: '1.00',
          to_amount: '3700',
          exchange_rate: '3700',
        }),
      ],
      {
        PAYOUT_BACHS_CURRENCY: 'UGX',
        PAYOUT_BACHS_MINOR_PER_COIN: '37',
      },
    );
    // 100 coins price at 3700 UGX (zero-decimal). At 3700 UGX per USD the
    // source is exactly 1.00 USD, not 0.01: the rate converts whole units,
    // so the sizing carries the precisions of both currencies.
    expect(bodies[1]['amount']).toBe('1.00');
    expect(result?.providerQuoteRef).toBe('pqt_real');
    expect(result?.targetAmountMinor).toBe(3700n);
  });

  it('refuses a quote that prices a different currency pair', async () => {
    await expect(
      quoteWithResponses([
        quotePayload({ quote_id: 'pqt_probe' }),
        quotePayload({ from_currency: 'EUR' }),
      ]),
    ).rejects.toThrow('incomplete payout quote');
  });

  it('refuses a quote that does not state the amount it debits', async () => {
    await expect(
      quoteWithResponses([
        quotePayload({ quote_id: 'pqt_probe' }),
        quotePayload({ from_amount: undefined }),
      ]),
    ).rejects.toThrow('incomplete payout quote');
  });

  it('refuses a quote that over-delivers against its own exchange rate', async () => {
    await expect(
      quoteWithResponses([
        quotePayload({ quote_id: 'pqt_probe' }),
        quotePayload({ to_amount: '9.00' }),
      ]),
    ).rejects.toThrow('over-delivers');
  });

  it('stops sizing the source when the corridor fee doubles the cost', async () => {
    const expensive = (source: string) =>
      quotePayload({
        from_amount: source,
        to_amount: '0.85',
        exchange_rate: '1',
      });
    await expect(
      quoteWithResponses([
        expensive('1.00'),
        expensive('8.50'),
        expensive('16.16'),
        expensive('23.06'),
      ]),
    ).rejects.toThrow('treasury cost limit');
  });
});

describe('bachs monetary precision', () => {
  it('converts minor units to an exact two-decimal amount string', () => {
    expect(minorUnitsToDecimalString(1n, 'GHS')).toBe('0.01');
    expect(minorUnitsToDecimalString(850n, 'GHS')).toBe('8.50');
    expect(minorUnitsToDecimalString(123456789n, 'USD')).toBe('1234567.89');
  });

  it('renders zero-decimal currencies without any fraction', () => {
    expect(minorUnitsToDecimalString(850n, 'UGX')).toBe('850');
    expect(minorUnitsToDecimalString(1234567n, 'XOF')).toBe('1234567');
    expect(decimalStringToMinorUnits('850', 'UGX')).toBe(850n);
    expect(decimalStringToMinorUnits('850.00', 'UGX')).toBeNull();
    expect(decimalStringToMinorUnits('850.5', 'RWF')).toBeNull();
  });

  it('refuses a currency whose minor unit is not documented', () => {
    expect(() => minorUnitsToDecimalString(850n, 'JPY')).toThrow(
      'not a known payout currency',
    );
    expect(decimalStringToMinorUnits('8.50', 'JPY')).toBeNull();
    expect(decimalStringToMinorUnits('8.50', 'ghs')).toBeNull();
    expect(decimalStringToMinorUnits('8.50', 'XXX')).toBeNull();
  });

  it('refuses zero and negative amounts', () => {
    expect(() => minorUnitsToDecimalString(0n, 'GHS')).toThrow();
    expect(() => minorUnitsToDecimalString(-5n, 'GHS')).toThrow();
  });

  it('parses decimal strings exactly and rejects anything else', () => {
    expect(decimalStringToMinorUnits('8.50', 'GHS')).toBe(850n);
    expect(decimalStringToMinorUnits('8.5', 'GHS')).toBe(850n);
    expect(decimalStringToMinorUnits('8', 'GHS')).toBe(800n);
    expect(decimalStringToMinorUnits('0.01', 'GHS')).toBe(1n);
    expect(decimalStringToMinorUnits('8.505', 'GHS')).toBeNull();
    expect(decimalStringToMinorUnits('-8.50', 'GHS')).toBeNull();
    expect(decimalStringToMinorUnits('', 'GHS')).toBeNull();
    expect(decimalStringToMinorUnits('abc', 'GHS')).toBeNull();
  });
});

describe('bachs webhook signature verification', () => {
  const signingKey = WEBHOOK_SECRET;
  const body = JSON.stringify({
    id: 'evt_1a2b3c4d5e6f7g8h',
    type: 'payout.paid',
    created_at: '2026-12-11T12:00:00.000000+00:00',
    data: {
      withdrawal_id: 'pay_4Xr9dLc0mNv7Kq2B',
      reference: 'payout:withdrawal-1',
      status: 'completed',
      amount: '500.00',
      currency: 'GHS',
    },
  });
  const rawBody = new TextEncoder().encode(body);
  const now = 1_800_000_000;

  it('accepts a current, correctly signed delivery', () => {
    expect(
      verifyBachsSignature(
        rawBody,
        signatureHeader(signingKey, now, body),
        signingKey,
        now,
      ),
    ).toBe(true);
  });

  it('rejects a body that was re-serialised after signing', () => {
    const mutated = new TextEncoder().encode(`${body} `);
    expect(
      verifyBachsSignature(
        mutated,
        signatureHeader(signingKey, now, body),
        signingKey,
        now,
      ),
    ).toBe(false);
  });

  it('rejects a delivery outside the freshness window', () => {
    expect(
      verifyBachsSignature(
        rawBody,
        signatureHeader(signingKey, now - 301, body),
        signingKey,
        now,
      ),
    ).toBe(false);
  });

  it('accepts a delivery at the edge of the freshness window', () => {
    expect(
      verifyBachsSignature(
        rawBody,
        signatureHeader(signingKey, now - 300, body),
        signingKey,
        now,
      ),
    ).toBe(true);
  });

  it('rejects an unknown signature and a missing header', () => {
    expect(
      verifyBachsSignature(
        rawBody,
        signatureHeader('sk_sandbox_attacker_key_0000000000', now, body),
        signingKey,
        now,
      ),
    ).toBe(false);
    expect(verifyBachsSignature(rawBody, undefined, signingKey, now)).toBe(
      false,
    );
  });

  it('rejects a delivery signed with the API key instead of the signing secret', () => {
    expect(
      verifyBachsSignature(
        rawBody,
        signatureHeader('sk_sandbox_bachs_spec_key_0000000000000', now, body),
        signingKey,
        now,
      ),
    ).toBe(false);
  });

  it('rejects a header without a timestamp or without signatures', () => {
    expect(verifyBachsSignature(rawBody, 'v1=abc', signingKey, now)).toBe(
      false,
    );
    expect(verifyBachsSignature(rawBody, `t=${now}`, signingKey, now)).toBe(
      false,
    );
    expect(
      verifyBachsSignature(rawBody, 'not-a-signature-header', signingKey, now),
    ).toBe(false);
  });

  it('accepts any v1 entry signed by a still-valid rotated secret', () => {
    const previous = 'sk_sandbox_previous_secret_000000000';
    const header = `t=${now},v1=${sign(previous, now, body)},v1=${sign(
      signingKey,
      now,
      body,
    )}`;
    expect(verifyBachsSignature(rawBody, header, signingKey, now)).toBe(true);
    expect(verifyBachsSignature(rawBody, header, previous, now)).toBe(true);
  });

  it('compares signatures in constant time over equal-length inputs', () => {
    const wrong = sign(signingKey, now, `${body}x`);
    expect(
      verifyBachsSignature(rawBody, `t=${now},v1=${wrong}`, signingKey, now),
    ).toBe(false);
  });
});

describe('bachs webhook event parsing', () => {
  // The freshness window runs against the real clock, so deliveries are
  // signed at the current time in these tests.
  const now = () => Math.floor(Date.now() / 1000);

  function signedEvent(body: unknown): {
    rawBody: Uint8Array;
    headers: Record<string, string | string[] | undefined>;
  } {
    const serialized = JSON.stringify(body);
    const rawBody = new TextEncoder().encode(serialized);
    return {
      rawBody,
      headers: {
        'x-bachs-signature-v2': signatureHeader(
          WEBHOOK_SECRET,
          now(),
          serialized,
        ),
      },
    };
  }

  async function parse(
    event: unknown,
    env: Record<string, string | undefined> = {
      PAYOUT_PROVIDER_MODE: 'bachs',
      BACHS_SECRET_KEY: SECRET_KEY,
      BACHS_WEBHOOK_SECRET: WEBHOOK_SECRET,
    },
  ): Promise<ReturnType<BachsPayoutWebhookProvider['verifyAndParse']>> {
    const provider = new BachsPayoutWebhookProvider();
    const { rawBody, headers } = signedEvent(event);
    let parsed!: Awaited<
      ReturnType<BachsPayoutWebhookProvider['verifyAndParse']>
    >;
    await withEnv(env, async () => {
      parsed = await provider.verifyAndParse(rawBody, headers);
    });
    return parsed;
  }

  it('normalises a payout.paid event to a succeeded outcome', async () => {
    const event = await parse({
      id: 'evt_paid_1',
      type: 'payout.paid',
      created_at: '2026-12-11T12:00:00.000000+00:00',
      organization_id: 'acct_7KpQ2mNv4XbR9dLc',
      data: {
        withdrawal_id: 'pay_4Xr9dLc0mNv7Kq2B',
        reference: 'payout:withdrawal-1',
        status: 'completed',
        amount: '500.00',
        currency: 'GHS',
      },
    });
    expect(event.providerEventId).toBe('evt_paid_1');
    expect(event.eventType).toBe('payout.paid');
    expect(event.outcome).toBe(PayoutProviderEventOutcome.SUCCEEDED);
    expect(event.providerTransferRef).toBe('pay_4Xr9dLc0mNv7Kq2B');
    expect(event.idempotencyKey).toBe('payout:withdrawal-1');
    expect(event.amountMinor).toBe(50000n);
    expect(event.currency).toBe('GHS');
  });

  it('normalises a payout.failed event to a failed outcome', async () => {
    const event = await parse({
      id: 'evt_failed_1',
      type: 'payout.failed',
      created_at: '2026-12-11T12:00:00.000000+00:00',
      data: {
        withdrawal_id: 'pay_4Xr9dLc0mNv7Kq2B',
        reference: 'payout:withdrawal-1',
        status: 'failed',
        amount: '500.00',
        currency: 'GHS',
      },
    });
    expect(event.outcome).toBe(PayoutProviderEventOutcome.FAILED);
  });

  it('keeps an unknown event type pending for reconciliation', async () => {
    const event = await parse({
      id: 'evt_other_1',
      type: 'payout.processing',
      data: {
        withdrawal_id: 'pay_4Xr9dLc0mNv7Kq2B',
        amount: '500.00',
        currency: 'GHS',
      },
    });
    expect(event.outcome).toBe(PayoutProviderEventOutcome.PENDING);
  });

  it('normalises a destination approval that names no amount', async () => {
    const event = await parse({
      id: 'evt_dest_1',
      type: 'payout_destination.approved',
      created_at: '2026-12-14T01:43:29.133673+00:00',
      organization_id: 'acct_7KpQ2mNv4XbR9dLc',
      data: {
        destination_id: 'pd_ovtJvs51Pp08vQkt',
        type: 'bank_account',
        currency: 'NGN',
        status: 'approved',
        status_reason: null,
        is_usable: true,
        is_default: false,
        reviewed_at: '2026-12-14T01:43:28.685870+00:00',
      },
    });
    expect(event.providerEventId).toBe('evt_dest_1');
    expect(event.eventType).toBe('payout_destination.approved');
    expect(event.outcome).toBe(PayoutProviderEventOutcome.PENDING);
    expect(event.amountMinor).toBeNull();
    expect(event.currency).toBe('NGN');
    expect(event.providerTransferRef).toBeUndefined();
    expect(event.idempotencyKey).toBeUndefined();
  });

  it('normalises an account change that names no amount or currency', async () => {
    const event = await parse({
      id: 'evt_acct_1',
      type: 'account.updated',
      created_at: '2026-12-14T01:43:29.133673+00:00',
      organization_id: 'acct_7KpQ2mNv4XbR9dLc',
      data: { country: 'GH' },
    });
    expect(event.outcome).toBe(PayoutProviderEventOutcome.PENDING);
    expect(event.amountMinor).toBeNull();
    expect(event.currency).toBeNull();
  });

  it('rejects a delivery whose signature does not verify', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
        BACHS_WEBHOOK_SECRET: WEBHOOK_SECRET,
      },
      async () => {
        const provider = new BachsPayoutWebhookProvider();
        const rawBody = new TextEncoder().encode(
          JSON.stringify({ id: 'evt_x', type: 'payout.paid', data: {} }),
        );
        await expect(
          provider.verifyAndParse(rawBody, {
            'x-bachs-signature-v2': 't=1,v1=deadbeef',
          }),
        ).rejects.toThrow(UnauthorizedException);
        await expect(provider.verifyAndParse(rawBody, {})).rejects.toThrow(
          UnauthorizedException,
        );
      },
    );
  });

  it('rejects an event with no id, no type, or a malformed amount', async () => {
    const base = {
      type: 'payout.paid',
      data: { withdrawal_id: 'pay_1', amount: '500.00', currency: 'GHS' },
    };
    await expect(parse({ ...base })).rejects.toThrow(UnauthorizedException);
    await expect(
      parse({
        id: 'evt_2',
        data: { withdrawal_id: 'pay_1', amount: '500.00' },
      }),
    ).rejects.toThrow(UnauthorizedException);
    await expect(
      parse({
        id: 'evt_3',
        type: 'payout.paid',
        data: { withdrawal_id: 'pay_1', amount: '500.005' },
      }),
    ).rejects.toThrow(UnauthorizedException);
    await expect(
      parse({
        id: 'evt_4',
        type: 'payout.paid',
        data: { withdrawal_id: 'pay_1', amount: 'not-a-number' },
      }),
    ).rejects.toThrow(UnauthorizedException);
  });

  it('rejects an undecodable body even when signed', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
        BACHS_WEBHOOK_SECRET: WEBHOOK_SECRET,
      },
      async () => {
        const provider = new BachsPayoutWebhookProvider();
        const rawBody = new TextEncoder().encode('{not json');
        await expect(
          provider.verifyAndParse(rawBody, {
            'x-bachs-signature-v2': signatureHeader(
              WEBHOOK_SECRET,
              now(),
              '{not json',
            ),
          }),
        ).rejects.toThrow(UnauthorizedException);
      },
    );
  });

  it('rejects everything while unconfigured', async () => {
    await withEnv({ PAYOUT_PROVIDER_MODE: undefined }, async () => {
      const provider = new BachsPayoutWebhookProvider();
      const { rawBody, headers } = signedEvent({
        id: 'evt_5',
        type: 'payout.paid',
        data: {},
      });
      await expect(provider.verifyAndParse(rawBody, headers)).rejects.toThrow(
        UnauthorizedException,
      );
    });
  });
});

describe('bachs payout submission error mapping', () => {
  async function withFetch(
    status: number,
    payload: unknown,
    run: () => Promise<void>,
  ): Promise<void> {
    const original = globalThis.fetch;
    globalThis.fetch = (() =>
      Promise.resolve(
        new Response(JSON.stringify(payload), {
          status,
          headers: { 'Content-Type': 'application/json' },
        }),
      )) as typeof fetch;
    try {
      await run();
    } finally {
      globalThis.fetch = original;
    }
  }

  const env = {
    PAYOUT_PROVIDER_MODE: 'bachs',
    BACHS_SECRET_KEY: SECRET_KEY,
    PAYOUT_BACHS_BALANCE_CURRENCY: 'GHS',
  };

  it('maps a confirmed 4xx refusal to a rejected result', async () => {
    await withFetch(400, { error_code: 'PAYOUT_RECIPIENT_INCOMPLETE' }, () =>
      withEnv(env, async () => {
        const result = await new BachsBankPayoutProvider().submit({
          providerCode: BACHS_PROVIDER_CODE,
          providerRecipientRef: 'pd_7Kq2mNv4XbR9dLc0',
          currency: 'GHS',
          amountMinor: 50000n,
          idempotencyKey: 'payout:withdrawal-1',
        });
        expect(result.accepted).toBe(false);
        expect(result.errorCode).toBe('PAYOUT_RECIPIENT_INCOMPLETE');
      }),
    );
  });

  it('keeps a timeout, a rate limit and an idempotency conflict unknown', async () => {
    for (const status of [408, 409, 429]) {
      await withFetch(
        status,
        { error_code: status === 409 ? 'IDEMPOTENCY_CONFLICT' : 'RETRY_LATER' },
        () =>
          withEnv(env, async () => {
            await expect(
              new BachsBankPayoutProvider().submit({
                providerCode: BACHS_PROVIDER_CODE,
                providerRecipientRef: 'pd_7Kq2mNv4XbR9dLc0',
                currency: 'GHS',
                amountMinor: 50000n,
                idempotencyKey: 'payout:withdrawal-1',
              }),
            ).rejects.toThrow('unknown');
          }),
      );
    }
  });

  it('keeps a 5xx outcome unknown instead of failed', async () => {
    await withFetch(502, { error_code: 'UPSTREAM_FAILURE' }, () =>
      withEnv(env, async () => {
        await expect(
          new BachsBankPayoutProvider().submit({
            providerCode: BACHS_PROVIDER_CODE,
            providerRecipientRef: 'pd_7Kq2mNv4XbR9dLc0',
            currency: 'GHS',
            amountMinor: 50000n,
            idempotencyKey: 'payout:withdrawal-1',
          }),
        ).rejects.toThrow('unknown');
      }),
    );
  });

  it('sends the documented payout request shape', async () => {
    let captured: {
      url: string;
      init: { headers?: unknown; body?: unknown };
    } | null = null;
    const original = globalThis.fetch;
    globalThis.fetch = ((
      url: string | URL,
      init?: { headers?: unknown; body?: unknown },
    ) => {
      captured = {
        url: String(url),
        init: { headers: init?.headers, body: init?.body },
      };
      return Promise.resolve(
        new Response(
          JSON.stringify({
            id: 'pay_4Xr9dLc0mNv7Kq2B',
            status: 'pending',
            amount: '500.00',
            currency: 'GHS',
          }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        ),
      );
    }) as typeof fetch;
    try {
      await withEnv(env, async () => {
        const result = await new BachsBankPayoutProvider().submit({
          providerCode: BACHS_PROVIDER_CODE,
          providerRecipientRef: 'pd_7Kq2mNv4XbR9dLc0',
          currency: 'GHS',
          amountMinor: 50000n,
          idempotencyKey: 'payout:withdrawal-1',
        });
        expect(result.accepted).toBe(true);
        expect(result.providerTransferRef).toBe('pay_4Xr9dLc0mNv7Kq2B');
      });
    } finally {
      globalThis.fetch = original;
    }
    expect(captured).not.toBeNull();
    const url = String(captured!.url);
    expect(url).toBe('https://sandbox-api.bachs.io/v1/payouts');
    const headers = captured!.init.headers as Record<string, string>;
    expect(headers['Authorization']).toBe(`Bearer ${SECRET_KEY}`);
    expect(headers['Idempotency-Key']).toBe('payout:withdrawal-1');
    expect(JSON.parse(String(captured!.init.body))).toEqual({
      destination: 'pd_7Kq2mNv4XbR9dLc0',
      amount: '500.00',
      reference: 'payout-withdrawal-1',
    });
  });

  it('records the destination reference Bachs returns', async () => {
    const original = globalThis.fetch;
    globalThis.fetch = (() =>
      Promise.resolve(
        new Response(
          JSON.stringify({
            id: 'pd_7Kq2mNv4XbR9dLc0',
            type: 'bank_account',
            currency: 'GHS',
            status: 'pending_review',
            is_usable: false,
            account_number: '0123456789',
          }),
          { status: 201, headers: { 'Content-Type': 'application/json' } },
        ),
      )) as typeof fetch;
    try {
      await withEnv(env, async () => {
        const recipient = await new BachsBankPayoutProvider().createRecipient({
          providerCode: BACHS_PROVIDER_CODE,
          kind: 'bank',
          currency: 'GHS',
          countryCode: 'GH',
          accountNumber: '0123456789',
          bankCode: '058',
          accountName: 'Kwame Mensah',
        });
        expect(recipient.providerRecipientRef).toBe('pd_7Kq2mNv4XbR9dLc0');
        expect(recipient.accountLast4).toBe('6789');
        expect(recipient.providerStatus).toBe('pending_review');
        expect(recipient.providerUsable).toBe(false);
      });
    } finally {
      globalThis.fetch = original;
    }
  });

  it('keeps a destination creation timeout, rate limit and idempotency conflict unknown', async () => {
    const original = globalThis.fetch;
    for (const status of [408, 409, 429]) {
      globalThis.fetch = (() =>
        Promise.resolve(
          new Response(JSON.stringify({ error_code: 'RETRY_LATER' }), {
            status,
            headers: { 'Content-Type': 'application/json' },
          }),
        )) as typeof fetch;
      try {
        await withEnv(env, async () => {
          await expect(
            new BachsBankPayoutProvider().createRecipient({
              providerCode: BACHS_PROVIDER_CODE,
              kind: 'bank',
              currency: 'GHS',
              countryCode: 'GH',
              accountNumber: '0123456789',
              bankCode: '058',
              accountName: 'Kwame Mensah',
            }),
          ).rejects.toThrow('unknown');
        });
      } finally {
        globalThis.fetch = original;
      }
    }
  });

  it('funds a cross-currency payout from its provider quote', async () => {
    const calls: Array<{ url: string; body: unknown }> = [];
    const original = globalThis.fetch;
    globalThis.fetch = ((
      url: string | URL,
      init?: { headers?: unknown; body?: unknown },
    ) => {
      const body = JSON.parse(String(init?.body)) as Record<string, unknown>;
      calls.push({ url: String(url), body });
      const payload = String(url).endsWith('/v1/payouts')
        ? {
            id: 'pay_4Xr9dLc0mNv7Kq2B',
            status: 'pending',
            amount: '8.50',
            currency: 'GHS',
          }
        : {
            quote_id: 'pqt_probe',
            from_currency: 'USD',
            to_currency: 'GHS',
            from_amount: '1.00',
            to_amount: '13.49',
            exchange_rate: '13.4875',
            expires_at: '2026-12-11T18:40:00.000Z',
          };
      return Promise.resolve(
        new Response(JSON.stringify(payload), {
          status: 201,
          headers: { 'Content-Type': 'application/json' },
        }),
      );
    }) as typeof fetch;
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
        },
        async () => {
          const result = await new BachsBankPayoutProvider().submit({
            providerCode: BACHS_PROVIDER_CODE,
            providerRecipientRef: 'pd_7Kq2mNv4XbR9dLc0',
            currency: 'GHS',
            amountMinor: 50000n,
            idempotencyKey: 'payout:withdrawal-1',
            providerQuoteRef: 'pqt_real',
          });
          expect(result.accepted).toBe(true);
          expect(result.providerTransferRef).toBe('pay_4Xr9dLc0mNv7Kq2B');
        },
      );
    } finally {
      globalThis.fetch = original;
    }
    expect(calls[0].url).toBe('https://sandbox-api.bachs.io/v1/payouts');
    expect(calls[0].body).toEqual({
      destination: 'pd_7Kq2mNv4XbR9dLc0',
      reference: 'payout-withdrawal-1',
      quote_id: 'pqt_real',
    });
  });

  it('refuses a cross-currency payout without its provider quote', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
      },
      async () => {
        await expect(
          new BachsBankPayoutProvider().submit({
            providerCode: BACHS_PROVIDER_CODE,
            providerRecipientRef: 'pd_7Kq2mNv4XbR9dLc0',
            currency: 'GHS',
            amountMinor: 50000n,
            idempotencyKey: 'payout:withdrawal-1',
          }),
        ).rejects.toThrow('provider quote reference');
      },
    );
  });

  it('retrieves a payout by id from the documented endpoint', async () => {
    const urls: string[] = [];
    const original = globalThis.fetch;
    globalThis.fetch = ((url: string | URL) => {
      urls.push(String(url));
      return Promise.resolve(
        new Response(
          JSON.stringify({
            id: 'pay_4Xr9dLc0mNv7Kq2B',
            status: 'completed',
            amount: '8.50',
            currency: 'GHS',
            source_currency: 'USD',
            fee: '0.01',
            total_debited: '0.65',
            destination: 'pd_7Kq2mNv4XbR9dLc0',
            reference: 'payout-withdrawal-1',
            failure_reason: null,
            created_at: '2026-12-11T18:00:00.000Z',
            completed_at: '2026-12-11T19:00:00.000Z',
          }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        ),
      );
    }) as typeof fetch;
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
        },
        async () => {
          const lookup = await new BachsBankPayoutProvider().fetchPayoutStatus({
            providerCode: BACHS_PROVIDER_CODE,
            idempotencyKey: 'payout:withdrawal-1',
            providerTransferRef: 'pay_4Xr9dLc0mNv7Kq2B',
          });
          expect(lookup).toMatchObject({
            kind: 'FOUND',
            providerTransferRef: 'pay_4Xr9dLc0mNv7Kq2B',
            status: 'completed',
            amountMinor: 850n,
            currency: 'GHS',
          });
        },
      );
    } finally {
      globalThis.fetch = original;
    }
    expect(urls[0]).toBe(
      'https://sandbox-api.bachs.io/v1/payouts/pay_4Xr9dLc0mNv7Kq2B',
    );
  });

  it('looks an unknown outcome up by the exact submission reference', async () => {
    const urls: string[] = [];
    const original = globalThis.fetch;
    globalThis.fetch = ((url: string | URL) => {
      urls.push(String(url));
      return Promise.resolve(
        new Response(
          JSON.stringify({
            total: 0,
            items: [],
          }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        ),
      );
    }) as typeof fetch;
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
        },
        async () => {
          const lookup = await new BachsBankPayoutProvider().fetchPayoutStatus({
            providerCode: BACHS_PROVIDER_CODE,
            idempotencyKey: 'payout:0b7f8c1e-2a4d-4c6e-8f10-9a2b3c4d5e6f',
            providerTransferRef: null,
          });
          expect(lookup).toEqual({ kind: 'NOT_FOUND' });
        },
      );
    } finally {
      globalThis.fetch = original;
    }
    expect(urls[0]).toBe(
      'https://sandbox-api.bachs.io/v1/payouts?reference=payout-0b7f8c1e-2a4d-4c6e-8f10-9a2b3c4d5e6f',
    );
  });

  it('refuses a reference lookup whose payout echoes a different reference', async () => {
    const original = globalThis.fetch;
    globalThis.fetch = ((url: string | URL) => {
      void url;
      return Promise.resolve(
        new Response(
          JSON.stringify({
            total: 1,
            items: [
              {
                id: 'pay_other1',
                status: 'completed',
                amount: '8.50',
                currency: 'GHS',
                reference: 'payout-someone-else',
              },
            ],
          }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        ),
      );
    }) as typeof fetch;
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
        },
        async () => {
          const lookup = await new BachsBankPayoutProvider().fetchPayoutStatus({
            providerCode: BACHS_PROVIDER_CODE,
            idempotencyKey: 'payout:0b7f8c1e-2a4d-4c6e-8f10-9a2b3c4d5e6f',
            providerTransferRef: null,
          });
          expect(lookup).toEqual({ kind: 'UNAVAILABLE' });
        },
      );
    } finally {
      globalThis.fetch = original;
    }
  });

  it('treats a malformed payout response as unavailable', async () => {
    const original = globalThis.fetch;
    globalThis.fetch = (() =>
      Promise.resolve(
        new Response(
          JSON.stringify({
            id: 'pay_4Xr9dLc0mNv7Kq2B',
            status: 'mysteriously_finished',
            amount: '8.50',
            currency: 'GHS',
          }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        ),
      )) as typeof fetch;
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
        },
        async () => {
          const lookup = await new BachsBankPayoutProvider().fetchPayoutStatus({
            providerCode: BACHS_PROVIDER_CODE,
            idempotencyKey: 'payout:withdrawal-1',
            providerTransferRef: 'pay_4Xr9dLc0mNv7Kq2B',
          });
          expect(lookup).toEqual({ kind: 'UNAVAILABLE' });
        },
      );
    } finally {
      globalThis.fetch = original;
    }
  });

  it('answers unavailable for another provider or an unreachable API', async () => {
    const original = globalThis.fetch;
    globalThis.fetch = (() =>
      Promise.reject(new Error('connection reset'))) as typeof fetch;
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
        },
        async () => {
          const provider = new BachsBankPayoutProvider();
          const foreign = await provider.fetchPayoutStatus({
            providerCode: 'sandbox',
            idempotencyKey: 'payout:withdrawal-1',
            providerTransferRef: 'tr_1',
          });
          expect(foreign).toEqual({ kind: 'UNAVAILABLE' });
          const unreachable = await provider.fetchPayoutStatus({
            providerCode: BACHS_PROVIDER_CODE,
            idempotencyKey: 'payout:withdrawal-1',
            providerTransferRef: 'pay_4Xr9dLc0mNv7Kq2B',
          });
          expect(unreachable).toEqual({ kind: 'UNAVAILABLE' });
        },
      );
    } finally {
      globalThis.fetch = original;
    }
  });

  it('sends the documented mobile money destination fields', async () => {
    let captured: { url: string; body: unknown } | null = null;
    const original = globalThis.fetch;
    globalThis.fetch = ((
      url: string | URL,
      init?: { headers?: unknown; body?: unknown },
    ) => {
      captured = {
        url: String(url),
        body: JSON.parse(String(init?.body)) as Record<string, unknown>,
      };
      return Promise.resolve(
        new Response(
          JSON.stringify({
            id: 'pd_mobile_1',
            type: 'mobile_money',
            currency: 'GHS',
            status: 'pending_review',
            is_usable: false,
            phone_number: '233240000000',
            mobile_provider: 'MTN',
          }),
          { status: 201, headers: { 'Content-Type': 'application/json' } },
        ),
      );
    }) as typeof fetch;
    try {
      await withEnv(env, async () => {
        const recipient = await new BachsBankPayoutProvider().createRecipient({
          providerCode: BACHS_PROVIDER_CODE,
          kind: 'mobile_money',
          currency: 'GHS',
          countryCode: 'GH',
          accountNumber: '0240000000',
          bankCode: 'MTN',
          accountName: 'Kwame Mensah',
        });
        expect(recipient.providerRecipientRef).toBe('pd_mobile_1');
        expect(recipient.accountLast4).toBe('0000');
      });
    } finally {
      globalThis.fetch = original;
    }
    expect(captured!.body).toEqual({
      name: 'Kwame Mensah',
      type: 'mobile_money',
      currency: 'GHS',
      phone_number: '233240000000',
      mobile_provider: 'MTN',
    });
  });

  it('refuses a mobile money carrier Bachs does not name', async () => {
    await withEnv(env, async () => {
      await expect(
        new BachsBankPayoutProvider().createRecipient({
          providerCode: BACHS_PROVIDER_CODE,
          kind: 'mobile_money',
          currency: 'GHS',
          countryCode: 'GH',
          accountNumber: '0240000000',
          bankCode: '999',
          accountName: 'Kwame Mensah',
        }),
      ).rejects.toThrow(BadRequestException);
    });
  });

  it('refuses destination details Bachs rejects with a 4xx', async () => {
    await withFetch(
      400,
      { error_code: 'INVALID_BANK_CODE', detail: 'Unknown bank code.' },
      () =>
        withEnv(env, async () => {
          await expect(
            new BachsBankPayoutProvider().createRecipient({
              providerCode: BACHS_PROVIDER_CODE,
              kind: 'bank',
              currency: 'GHS',
              countryCode: 'GH',
              accountNumber: '0123456789',
              bankCode: '999',
              accountName: 'Kwame Mensah',
            }),
          ).rejects.toThrow(BadRequestException);
        }),
    );
  });
});

describe('bachs reference translation and cross-currency helpers', () => {
  it('translates the attempt key into a Bachs-safe reference and back', () => {
    const uuid = '0b7f8c1e-2a4d-4c6e-8f10-9a2b3c4d5e6f';
    const key = `payout:${uuid}`;
    const reference = idempotencyKeyToReference(key);
    expect(reference).toBe(`payout-${uuid}`);
    expect(reference).toMatch(/^[A-Za-z0-9._-]+$/);
    expect(referenceToIdempotencyKey(reference)).toBe(key);
  });

  it('leaves already-safe keys and foreign references alone', () => {
    expect(idempotencyKeyToReference('payout-withdrawal-1')).toBe(
      'payout-withdrawal-1',
    );
    expect(referenceToIdempotencyKey('payout-2026-08-07-001')).toBe(
      'payout-2026-08-07-001',
    );
    expect(referenceToIdempotencyKey('not-a-payout-ref')).toBe(
      'not-a-payout-ref',
    );
  });

  it('lifts local Ghanaian wallet numbers to dial-code form', () => {
    expect(normalizeMobilePhoneNumber('0240000000', 'GH')).toBe('233240000000');
    expect(normalizeMobilePhoneNumber('233240000000', 'GH')).toBe(
      '233240000000',
    );
    expect(normalizeMobilePhoneNumber('233 24 000 0000', 'GH')).toBe(
      '233240000000',
    );
    expect(normalizeMobilePhoneNumber('+233240000000', 'GH')).toBe(
      '233240000000',
    );
    expect(normalizeMobilePhoneNumber('0240000000', 'ZZ')).toBe('0240000000');
  });

  it('parses exchange rates into exact ratios', () => {
    expect(decimalStringToRatio('13.4875')).toEqual({
      numerator: 134875n,
      denominator: 10000n,
    });
    expect(decimalStringToRatio('1500')).toEqual({
      numerator: 1500n,
      denominator: 1n,
    });
    expect(decimalStringToRatio('0')).toBeNull();
    expect(decimalStringToRatio('abc')).toBeNull();
  });

  it('rounds the quote source amount up onto whole cents', () => {
    expect(roundedQuoteSource(850n, 134875n, 10000n)).toBe(64n);
    expect(roundedQuoteSource(857n, 134875n, 10000n)).toBe(64n);
    expect(roundedQuoteSource(5n, 2n, 1n)).toBe(3n);
    expect(roundedQuoteSource(4n, 2n, 1n)).toBe(2n);
  });

  it('normalises a cross-currency delivery against the destination snapshot', async () => {
    const now = Math.floor(Date.now() / 1000);
    const serialized = JSON.stringify({
      id: 'evt_cross_1',
      type: 'payout.paid',
      created_at: '2026-12-11T18:00:00.000000+00:00',
      data: {
        withdrawal_id: 'pay_4Xr9dLc0mNv7Kq2B',
        reference: `payout-0b7f8c1e-2a4d-4c6e-8f10-9a2b3c4d5e6f`,
        status: 'completed',
        amount: '0.63',
        currency: 'USD',
        from_currency: 'USD',
        to_currency: 'GHS',
        exchange_rate: '13.4875',
        to_amount: '8.50',
      },
    });
    const rawBody = new TextEncoder().encode(serialized);
    let parsed!: Awaited<
      ReturnType<BachsPayoutWebhookProvider['verifyAndParse']>
    >;
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
        BACHS_WEBHOOK_SECRET: WEBHOOK_SECRET,
      },
      async () => {
        parsed = await new BachsPayoutWebhookProvider().verifyAndParse(
          rawBody,
          {
            'x-bachs-signature-v2': signatureHeader(
              WEBHOOK_SECRET,
              now,
              serialized,
            ),
          },
        );
      },
    );
    expect(parsed.amountMinor).toBe(850n);
    expect(parsed.currency).toBe('GHS');
    expect(parsed.idempotencyKey).toBe(
      'payout:0b7f8c1e-2a4d-4c6e-8f10-9a2b3c4d5e6f',
    );
  });

  it('quotes a cross-currency corridor from a probe and a priced quote', async () => {
    const bodies: Array<Record<string, unknown>> = [];
    const original = globalThis.fetch;
    globalThis.fetch = ((
      _url: string | URL,
      init?: { headers?: unknown; body?: unknown },
    ) => {
      const body = JSON.parse(String(init?.body)) as Record<string, unknown>;
      bodies.push(body);
      const payload =
        body['amount'] === '1.00'
          ? {
              quote_id: 'pqt_probe',
              from_currency: 'USD',
              to_currency: 'GHS',
              from_amount: '1.00',
              to_amount: '13.49',
              exchange_rate: '13.4875',
              expires_at: '2026-12-11T18:40:00.000Z',
            }
          : {
              quote_id: 'pqt_real',
              from_currency: 'USD',
              to_currency: 'GHS',
              from_amount: String(body['amount']),
              to_amount: '8.50',
              exchange_rate: '13.4875',
              expires_at: '2026-12-11T18:40:00.000Z',
            };
      return Promise.resolve(
        new Response(JSON.stringify(payload), {
          status: 201,
          headers: { 'Content-Type': 'application/json' },
        }),
      );
    }) as typeof fetch;
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
          PAYOUT_BACHS_MINOR_PER_COIN: '8.5',
        },
        async () => {
          const quote = await new BachsFxQuoteProvider().quote({
            creatorId: 'creator-1',
            coinAmount: 100,
            targetCurrency: 'GHS',
          });
          expect(quote.providerQuoteRef).toBe('pqt_real');
          expect(quote.targetAmountMinor).toBe(850n);
          expect(quote.rateNumerator).toBe(134875n);
          expect(quote.rateDenominator).toBe(10000n);
          expect(bachsBalanceCurrency()).toBe('USD');
        },
      );
    } finally {
      globalThis.fetch = original;
    }
    expect(bodies[0]['amount']).toBe('1.00');
    expect(bodies[1]['amount']).toBe('0.64');
  });

  it('re-quotes until the net-of-fee delivery covers the policy target', async () => {
    const bodies: Array<Record<string, unknown>> = [];
    const original = globalThis.fetch;
    globalThis.fetch = ((_url: string | URL, init?: { body?: unknown }) => {
      const body = JSON.parse(String(init?.body)) as Record<string, unknown>;
      bodies.push(body);
      const amount = String(body['amount']);
      const payload =
        amount === '1.00'
          ? {
              quote_id: 'pqt_probe',
              from_currency: 'USD',
              to_currency: 'GHS',
              from_amount: '1.00',
              to_amount: '13.49',
              exchange_rate: '13.4875',
              expires_at: '2026-12-11T18:40:00.000Z',
            }
          : {
              quote_id: `pqt_real_${bodies.length}`,
              from_currency: 'USD',
              to_currency: 'GHS',
              from_amount: amount,
              to_amount: amount === '0.65' ? '8.63' : '8.90',
              exchange_rate: '13.4875',
              expires_at: '2026-12-11T18:40:00.000Z',
            };
      return Promise.resolve(
        new Response(JSON.stringify(payload), {
          status: 201,
          headers: { 'Content-Type': 'application/json' },
        }),
      );
    }) as typeof fetch;
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
          PAYOUT_BACHS_MINOR_PER_COIN: '8.5',
        },
        async () => {
          const quote = await new BachsFxQuoteProvider().quote({
            creatorId: 'creator-1',
            coinAmount: 102,
            targetCurrency: 'GHS',
          });
          expect(quote.providerQuoteRef).toBe('pqt_real_3');
          expect(quote.targetAmountMinor).toBe(890n);
        },
      );
    } finally {
      globalThis.fetch = original;
    }
    expect(bodies[1]['amount']).toBe('0.65');
    expect(bodies[2]['amount']).toBe('0.67');
  });

  it('fails the withdrawal when no quote delivers the policy target', async () => {
    const bodies: Array<Record<string, unknown>> = [];
    const original = globalThis.fetch;
    globalThis.fetch = ((_url: string | URL, init?: { body?: unknown }) => {
      const body = JSON.parse(String(init?.body)) as Record<string, unknown>;
      bodies.push(body);
      const payload =
        String(body['amount']) === '1.00'
          ? {
              quote_id: 'pqt_probe',
              from_currency: 'USD',
              to_currency: 'GHS',
              from_amount: '1.00',
              to_amount: '13.49',
              exchange_rate: '13.4875',
              expires_at: '2026-12-11T18:40:00.000Z',
            }
          : {
              quote_id: `pqt_short_${bodies.length}`,
              from_currency: 'USD',
              to_currency: 'GHS',
              from_amount: String(body['amount']),
              to_amount: '0.01',
              exchange_rate: '13.4875',
              expires_at: '2026-12-11T18:40:00.000Z',
            };
      return Promise.resolve(
        new Response(JSON.stringify(payload), {
          status: 201,
          headers: { 'Content-Type': 'application/json' },
        }),
      );
    }) as typeof fetch;
    try {
      await withEnv(
        {
          PAYOUT_PROVIDER_MODE: 'bachs',
          BACHS_SECRET_KEY: SECRET_KEY,
          PAYOUT_BACHS_MINOR_PER_COIN: '8.5',
        },
        async () => {
          await expect(
            new BachsFxQuoteProvider().quote({
              creatorId: 'creator-1',
              coinAmount: 100,
              targetCurrency: 'GHS',
            }),
          ).rejects.toThrow('treasury cost limit');
        },
      );
    } finally {
      globalThis.fetch = original;
    }
    expect(bodies).toHaveLength(3);
  });
});

describe('bachs payout destination listing', () => {
  async function withFetchSequence(
    responses: Array<{ status: number; payload: unknown }>,
    run: () => Promise<void>,
  ): Promise<string[]> {
    const urls: string[] = [];
    const original = globalThis.fetch;
    let index = 0;
    globalThis.fetch = ((input: unknown) => {
      urls.push(String(input));
      const response = responses[Math.min(index, responses.length - 1)];
      index += 1;
      return Promise.resolve(
        new Response(JSON.stringify(response.payload), {
          status: response.status,
          headers: { 'Content-Type': 'application/json' },
        }),
      );
    }) as typeof fetch;
    try {
      await run();
    } finally {
      globalThis.fetch = original;
    }
    return urls;
  }

  const env = {
    PAYOUT_PROVIDER_MODE: 'bachs',
    BACHS_SECRET_KEY: SECRET_KEY,
  };

  it('pages through the documented destinations envelope', async () => {
    const urls = await withFetchSequence(
      [
        {
          status: 200,
          payload: {
            destinations: [
              {
                id: 'pd_bank_1',
                type: 'bank_account',
                currency: 'GHS',
                status: 'active',
                is_usable: true,
                account_number: '1234567890123',
                account_name: 'Ama Mensah',
                bank_code: 'GCB',
              },
            ],
            total: 2,
            limit: 100,
            offset: 0,
          },
        },
        {
          status: 200,
          payload: {
            destinations: [
              {
                id: 'pd_momo_1',
                type: 'mobile_money',
                currency: 'GHS',
                status: 'pending',
                is_usable: false,
                phone_number: '233244000123',
                mobile_provider: 'MTN',
              },
            ],
            total: 2,
            limit: 100,
            offset: 100,
          },
        },
      ],
      () =>
        withEnv(env, async () => {
          const listed = await new BachsBankPayoutProvider().listDestinations();
          expect(listed).toEqual([
            {
              providerRecipientRef: 'pd_bank_1',
              type: 'bank_account',
              currency: 'GHS',
              providerStatus: 'active',
              providerUsable: true,
              accountNumber: '1234567890123',
              bankCode: 'GCB',
            },
            {
              providerRecipientRef: 'pd_momo_1',
              type: 'mobile_money',
              currency: 'GHS',
              providerStatus: 'pending',
              providerUsable: false,
              phoneNumber: '233244000123',
              mobileProvider: 'MTN',
            },
          ]);
        }),
    );
    expect(urls).toHaveLength(2);
    expect(urls[0]).toContain('limit=100&offset=0');
    expect(urls[1]).toContain('limit=100&offset=100');
  });

  it('returns null for a malformed envelope, not an empty list', async () => {
    await withFetchSequence(
      [{ status: 200, payload: { data: [{ id: 'pd_1' }] } }],
      () =>
        withEnv(env, async () => {
          const listed = await new BachsBankPayoutProvider().listDestinations();
          expect(listed).toBeNull();
        }),
    );
  });

  it('returns null when the provider listing fails', async () => {
    await withFetchSequence(
      [{ status: 500, payload: { detail: 'internal error' } }],
      () =>
        withEnv(env, async () => {
          const listed = await new BachsBankPayoutProvider().listDestinations();
          expect(listed).toBeNull();
        }),
    );
  });
});
