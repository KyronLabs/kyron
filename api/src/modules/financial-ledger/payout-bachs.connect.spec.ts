import { PayoutProviderEventOutcome } from '@prisma/client';
import { createHmac } from 'node:crypto';

import {
  BachsConnectProvider,
  BachsPayoutWebhookProvider,
  bachsConnectEnabled,
  bachsConnectFlowUrls,
} from './payout-bachs.providers';
import { CreatorConnectService } from './creator-connect.service';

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

async function withFetchSequence(
  responses: Array<{ status: number; payload: unknown }>,
  run: () => Promise<void>,
): Promise<{
  urls: string[];
  calls: Array<{ url: string; init: RequestInit }>;
}> {
  const urls: string[] = [];
  const calls: Array<{ url: string; init: RequestInit }> = [];
  const original = globalThis.fetch;
  let index = 0;
  globalThis.fetch = ((input: unknown, init?: RequestInit) => {
    const url = String(input);
    urls.push(url);
    calls.push({ url, init: init ?? {} });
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
  return { urls, calls };
}

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as Record<string, unknown>;

const connectEnv = {
  PAYOUT_PROVIDER_MODE: 'bachs',
  BACHS_SECRET_KEY: SECRET_KEY,
  PAYOUT_CONNECT_ENABLED: 'true',
  PAYOUT_CONNECT_RETURN_URL: 'https://app.kyron.test/payouts/return',
  PAYOUT_CONNECT_REFRESH_URL: 'https://app.kyron.test/payouts/refresh',
};

describe('bachs connect gating', () => {
  it('is off unless the payout mode, the key and the explicit switch all agree', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
      },
      () => {
        expect(bachsConnectEnabled()).toBe(false);
        expect(new BachsConnectProvider().isConfigured()).toBe(false);
      },
    );
    await withEnv(connectEnv, () => {
      expect(bachsConnectEnabled()).toBe(true);
      expect(new BachsConnectProvider().isConfigured()).toBe(true);
    });
  });

  it('fails closed without an HTTPS return and refresh pair', async () => {
    await withEnv(
      {
        PAYOUT_PROVIDER_MODE: 'bachs',
        BACHS_SECRET_KEY: SECRET_KEY,
        PAYOUT_CONNECT_ENABLED: 'true',
        PAYOUT_CONNECT_RETURN_URL: 'http://app.kyron.test/return',
        PAYOUT_CONNECT_REFRESH_URL: 'https://app.kyron.test/refresh',
      },
      () => {
        expect(bachsConnectFlowUrls()).toBeNull();
      },
    );
    await withEnv(connectEnv, () => {
      expect(bachsConnectFlowUrls()).toEqual({
        returnUrl: 'https://app.kyron.test/payouts/return',
        refreshUrl: 'https://app.kyron.test/payouts/refresh',
      });
    });
  });
});

describe('bachs connect provider', () => {
  it('opens a marketplace account with the fixed shape and an idempotency key', async () => {
    const { urls, calls } = await withFetchSequence(
      [
        {
          status: 200,
          payload: {
            id: 'acct_new1',
            country: 'GH',
            capabilities: { payouts: 'active' },
          },
        },
      ],
      () =>
        withEnv(connectEnv, async () => {
          const opened = await new BachsConnectProvider().createAccount({
            contactEmail: 'creator@example.com',
            countryCode: 'gh',
            idempotencyKey: 'connect-account:creator-1',
          });
          expect(opened).toEqual({
            providerAccountRef: 'acct_new1',
            countryCode: 'GH',
            capabilities: { payouts: 'active' },
          });
        }),
    );
    expect(urls).toEqual(['https://sandbox-api.bachs.io/v1/accounts']);
    const body = JSON.parse(calls[0].init.body as string) as Record<
      string,
      unknown
    >;
    expect(body).toEqual({
      contact_email: 'creator@example.com',
      country: 'GH',
      entity_type: 'individual',
      capabilities: { payouts: { requested: true } },
      responsibilities: { losses: { collector: 'platform' } },
      dashboard: 'none',
    });
    expect(calls[0].init.headers).toMatchObject({
      'Idempotency-Key': 'connect-account:creator-1',
    });
  });

  it('refuses an account response without a connected account id', async () => {
    await withFetchSequence(
      [{ status: 200, payload: { object: 'account' } }],
      () =>
        withEnv(connectEnv, async () => {
          await expect(
            new BachsConnectProvider().createAccount({
              contactEmail: 'creator@example.com',
              countryCode: 'GH',
              idempotencyKey: 'connect-account:creator-1',
            }),
          ).rejects.toThrow('Bachs returned no connected account id.');
        }),
    );
  });

  it('mints a payout destination link only for the exact account', async () => {
    const expires = new Date(Date.now() + 5 * 60_000).toISOString();
    const { urls, calls } = await withFetchSequence(
      [
        {
          status: 200,
          payload: {
            id: 'alnk_1',
            account: 'acct_new1',
            type: 'payout_destination',
            url: 'https://connect.bachs.io/setup/c/acct_new1/al_1',
            expires_at: expires,
          },
        },
      ],
      () =>
        withEnv(connectEnv, async () => {
          const link = await new BachsConnectProvider().createAccountLink({
            accountRef: 'acct_new1',
            returnUrl: 'https://app.kyron.test/return',
            refreshUrl: 'https://app.kyron.test/refresh',
          });
          expect(link.providerLinkRef).toBe('alnk_1');
          expect(link.url).toContain('connect.bachs.io');
          expect(link.expiresAt.toISOString()).toBe(expires);
        }),
    );
    expect(urls[0]).toContain('/v1/accounts/acct_new1/account-links');
    expect(JSON.parse(calls[0].init.body as string)).toEqual({
      type: 'payout_destination',
      return_url: 'https://app.kyron.test/return',
      refresh_url: 'https://app.kyron.test/refresh',
    });
  });

  it('rejects a link the provider names for a different account', async () => {
    await withFetchSequence(
      [
        {
          status: 200,
          payload: {
            id: 'alnk_1',
            account: 'acct_other',
            url: 'https://connect.bachs.io/setup/c/acct_other/al_1',
            expires_at: new Date().toISOString(),
          },
        },
      ],
      () =>
        withEnv(connectEnv, async () => {
          await expect(
            new BachsConnectProvider().createAccountLink({
              accountRef: 'acct_new1',
              returnUrl: 'https://app.kyron.test/return',
              refreshUrl: 'https://app.kyron.test/refresh',
            }),
          ).rejects.toThrow('a different connected account');
        }),
    );
  });

  it('reads a destination as the account and validates the echoed id', async () => {
    const { calls } = await withFetchSequence(
      [{ status: 200, payload: { id: 'pd_1', currency: 'GHS' } }],
      () =>
        withEnv(connectEnv, async () => {
          const destination = await new BachsConnectProvider().fetchDestination(
            {
              accountRef: 'acct_new1',
              destinationRef: 'pd_1',
            },
          );
          expect(destination).toMatchObject({ id: 'pd_1' });
        }),
    );
    expect(calls[0].init.headers).toMatchObject({
      'X-Account-Id': 'acct_new1',
    });
    await withFetchSequence(
      [{ status: 200, payload: { id: 'pd_other' } }],
      () =>
        withEnv(connectEnv, async () => {
          await expect(
            new BachsConnectProvider().fetchDestination({
              accountRef: 'acct_new1',
              destinationRef: 'pd_1',
            }),
          ).resolves.toBeNull();
        }),
    );
  });

  it('distinguishes an unknown-outcome retry from a confirmed 4xx refusal', async () => {
    await withFetchSequence([{ status: 429, payload: {} }], () =>
      withEnv(connectEnv, async () => {
        await expect(
          new BachsConnectProvider().createAccount({
            contactEmail: 'creator@example.com',
            countryCode: 'GH',
            idempotencyKey: 'k',
          }),
        ).rejects.toThrow('unknown (HTTP 429)');
      }),
    );
    await withFetchSequence(
      [
        {
          status: 403,
          payload: { error_code: 'CONNECT_CAPABILITY_NOT_ENABLED' },
        },
      ],
      () =>
        withEnv(connectEnv, async () => {
          await expect(
            new BachsConnectProvider().createAccount({
              contactEmail: 'creator@example.com',
              countryCode: 'GH',
              idempotencyKey: 'k',
            }),
          ).rejects.toThrow('CONNECT_CAPABILITY_NOT_ENABLED');
        }),
    );
  });
});

describe('bachs connect webhook envelope parsing', () => {
  const now = () => Math.floor(Date.now() / 1000);

  function signedEvent(body: unknown): {
    rawBody: Uint8Array;
    headers: Record<string, string | string[] | undefined>;
  } {
    const serialized = JSON.stringify(body);
    const rawBody = new TextEncoder().encode(serialized);
    const timestamp = now();
    const signature = createHmac('sha256', WEBHOOK_SECRET)
      .update(`${timestamp}.${serialized}`)
      .digest('hex');
    return {
      rawBody,
      headers: {
        'x-bachs-signature-v2': `t=${timestamp},v1=${signature}`,
      },
    };
  }

  async function parse(event: unknown) {
    const provider = new BachsPayoutWebhookProvider();
    const { rawBody, headers } = signedEvent(event);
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
        parsed = await provider.verifyAndParse(rawBody, headers);
      },
    );
    return parsed;
  }

  it('keeps the envelope account and destination reference of a verdict event', async () => {
    const event = await parse({
      id: 'evt_dest_1',
      type: 'payout_destination.approved',
      created_at: '2026-12-14T12:00:00.000000+00:00',
      organization_id: 'acct_platform',
      account: 'acct_creator1',
      data: {
        destination_id: 'pd_creator1',
        type: 'mobile_money',
        currency: 'GHS',
        status: 'approved',
        is_usable: true,
        is_default: true,
        reviewed_at: '2026-12-14T12:00:00.000000+00:00',
      },
    });
    expect(event.eventType).toBe('payout_destination.approved');
    expect(event.outcome).toBe(PayoutProviderEventOutcome.PENDING);
    expect(event.providerAccountRef).toBe('acct_creator1');
    expect(event.providerDestinationRef).toBe('pd_creator1');
    expect(event.amountMinor).toBeNull();
    expect(event.currency).toBe('GHS');
  });

  it('leaves the platform events without an account reference untouched', async () => {
    const event = await parse({
      id: 'evt_platform_1',
      type: 'payout_destination.approved',
      created_at: '2026-12-14T12:00:00.000000+00:00',
      data: { destination_id: 'pd_platform', currency: 'NGN' },
    });
    expect(event.providerAccountRef).toBeUndefined();
    expect(event.providerDestinationRef).toBe('pd_platform');
  });
});

describe('creator connect service', () => {
  const buildService = (
    connectOverrides: Partial<Record<string, unknown>> = {},
    user: { email: string; emailVerifiedAt: Date | null } | null = {
      email: 'creator@example.com',
      emailVerifiedAt: new Date(),
    },
  ) => {
    const existingAccount = {
      id: 'account-row-1',
      creatorId: 'creator-1',
      providerCode: 'bachs',
      providerAccountRef: 'acct_existing',
      countryCode: 'GH',
      status: 'PENDING',
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      creatorConnectedAccount: {
        findUnique: jest.fn().mockResolvedValue(null),
        create: jest.fn(({ data }: { data: object }) =>
          Promise.resolve({ id: 'account-row-1', ...data }),
        ),
      },
      financialAuditEvent: { create: jest.fn().mockResolvedValue({}) },
    };
    const connect = {
      isConfigured: () => true,
      createAccount: jest.fn().mockResolvedValue({
        providerAccountRef: 'acct_new1',
        countryCode: 'GH',
        capabilities: null,
      }),
      createAccountLink: jest.fn().mockResolvedValue({
        providerLinkRef: 'alnk_1',
        url: 'https://connect.bachs.io/setup/c/acct_new1/al_1',
        expiresAt: new Date(Date.now() + 300_000),
      }),
      ...connectOverrides,
    };
    const service = new CreatorConnectService(
      prisma as never,
      connect as never,
    );
    return { service, prisma, connect, existingAccount };
  };

  const input = {
    creatorId: 'creator-1',
    requestId: 'setup-request-1',
    countryCode: 'GH',
  };

  it('fails closed when connect is not configured', async () => {
    const { service } = buildService({ isConfigured: () => false });
    await withEnv(
      { ...connectEnv, PAYOUT_SUPPORTED_COUNTRIES: 'GH' },
      async () => {
        await expect(service.startPayoutMethodSetup(input)).rejects.toThrow(
          'not available yet',
        );
      },
    );
  });

  it('refuses a country outside the supported list', async () => {
    const { service } = buildService();
    await withEnv(
      { ...connectEnv, PAYOUT_SUPPORTED_COUNTRIES: 'NG' },
      async () => {
        await expect(service.startPayoutMethodSetup(input)).rejects.toThrow(
          'not supported in this country',
        );
      },
    );
  });

  it('refuses an unverified email', async () => {
    const { service } = buildService(
      {},
      {
        email: 'creator@example.com',
        emailVerifiedAt: null,
      },
    );
    await withEnv(
      { ...connectEnv, PAYOUT_SUPPORTED_COUNTRIES: 'GH' },
      async () => {
        await expect(service.startPayoutMethodSetup(input)).rejects.toThrow(
          'Verify your email',
        );
      },
    );
  });

  it('reuses the creator connected account and mints a fresh link', async () => {
    const { service, prisma, connect } = buildService();
    prisma.creatorConnectedAccount.findUnique.mockResolvedValue({
      id: 'account-row-1',
      creatorId: 'creator-1',
      providerCode: 'bachs',
      providerAccountRef: 'acct_existing',
      countryCode: 'GH',
      status: 'PENDING',
    });
    await withEnv(
      { ...connectEnv, PAYOUT_SUPPORTED_COUNTRIES: 'GH' },
      async () => {
        const setup = await service.startPayoutMethodSetup(input);
        expect(setup.url).toContain('connect.bachs.io');
        expect(setup.accountStatus).toBe('PENDING');
      },
    );
    expect(connect.createAccount).not.toHaveBeenCalled();
    expect(connect.createAccountLink).toHaveBeenCalledWith(
      expect.objectContaining({ accountRef: 'acct_existing' }),
    );
    expect(prisma.financialAuditEvent.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: partial({
          eventType: 'CREATOR_PAYOUT_METHOD_SETUP_STARTED',
        }),
      }),
    );
  });

  it('opens the connected account when none exists yet', async () => {
    const { service, prisma, connect } = buildService();
    await withEnv(
      { ...connectEnv, PAYOUT_SUPPORTED_COUNTRIES: 'GH' },
      async () => {
        await service.startPayoutMethodSetup(input);
      },
    );
    expect(connect.createAccount).toHaveBeenCalledWith({
      contactEmail: 'creator@example.com',
      countryCode: 'GH',
      idempotencyKey: 'connect-account:creator-1',
    });
    expect(prisma.creatorConnectedAccount.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: partial({
          providerAccountRef: 'acct_new1',
          dashboardMode: 'none',
          lossesCollector: 'platform',
        }),
      }),
    );
  });
});
