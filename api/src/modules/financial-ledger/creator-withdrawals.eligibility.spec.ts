import {
  BadRequestException,
  ForbiddenException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { PayoutDestinationStatus } from '@prisma/client';
import {
  completedYearsAt,
  CreatorWithdrawalsService,
  readPayoutMinimumAge,
  readPayoutSupportedCountries,
} from './creator-withdrawals.service';

describe('payout age policy', () => {
  it('defaults to eighteen and never goes below the platform age', () => {
    expect(readPayoutMinimumAge({})).toBe(18);
    expect(readPayoutMinimumAge({ PAYOUT_MINIMUM_AGE: '21' })).toBe(21);
    expect(readPayoutMinimumAge({ PAYOUT_MINIMUM_AGE: '12' })).toBeNull();
    expect(readPayoutMinimumAge({ PAYOUT_MINIMUM_AGE: 'abc' })).toBeNull();
    expect(readPayoutMinimumAge({ PAYOUT_MINIMUM_AGE: '' })).toBe(18);
  });

  it('disables payouts entirely for a configured floor below adulthood', () => {
    expect(readPayoutMinimumAge({ PAYOUT_MINIMUM_AGE: '13' })).toBeNull();
    expect(readPayoutMinimumAge({ PAYOUT_MINIMUM_AGE: '16' })).toBeNull();
    expect(readPayoutMinimumAge({ PAYOUT_MINIMUM_AGE: '17' })).toBeNull();
    expect(readPayoutMinimumAge({ PAYOUT_MINIMUM_AGE: '18' })).toBe(18);
  });

  it('counts completed years from a date-only birth date', () => {
    const at = (iso: string) => new Date(iso);
    expect(completedYearsAt(at('2008-06-15'), at('2026-06-15'))).toBe(18);
    expect(completedYearsAt(at('2008-06-15'), at('2026-06-14'))).toBe(17);
    expect(completedYearsAt(at('2008-12-31'), at('2026-01-01'))).toBe(17);
    expect(completedYearsAt(at('2008-01-01'), at('2026-12-31'))).toBe(18);
  });
});

describe('payout country policy', () => {
  it('defaults to the verified Ghana corridor and widens only explicitly', () => {
    expect(readPayoutSupportedCountries({})).toEqual(['GH']);
    expect(
      readPayoutSupportedCountries({ PAYOUT_SUPPORTED_COUNTRIES: 'GH' }),
    ).toEqual(['GH']);
    expect(
      readPayoutSupportedCountries({ PAYOUT_SUPPORTED_COUNTRIES: 'us, gh,US' }),
    ).toEqual(['US', 'GH']);
    expect(
      readPayoutSupportedCountries({ PAYOUT_SUPPORTED_COUNTRIES: '???' }),
    ).toBeNull();
  });
});

const withdrawalId = '33333333-3333-4333-8333-333333333333';

const buildHarness = ({
  dateOfBirth = new Date('2000-01-01T00:00:00Z') as Date | null,
  env = {} as Record<string, string | undefined>,
} = {}) => {
  for (const key of ['PAYOUT_MINIMUM_AGE', 'PAYOUT_SUPPORTED_COUNTRIES']) {
    delete process.env[key];
  }
  Object.assign(process.env, env);
  process.env.CREATOR_WITHDRAWALS_ENABLED = 'true';
  process.env.CREATOR_WITHDRAWAL_MIN_COINS = '10';

  const tx = {
    $queryRaw: jest.fn(),
    payoutDestination: {
      create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ id: 'destination-1', ...data }),
      ),
      findUnique: jest.fn().mockResolvedValue(null),
    },
    payoutRecipientIntent: {
      findUnique: jest.fn().mockResolvedValue(null),
      create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ id: 'intent-1', ...data }),
      ),
      update: jest.fn().mockResolvedValue({}),
    },
    fxQuote: {
      create: jest.fn().mockResolvedValue({ id: 'quote-1' }),
      update: jest.fn(),
    },
    creatorWithdrawal: {
      findUnique: jest.fn().mockResolvedValue(null),
      create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ id: withdrawalId, ...data }),
      ),
      update: jest.fn(),
    },
    payoutAttempt: {
      create: jest.fn().mockResolvedValue({ id: 'attempt-1' }),
      findUnique: jest.fn(),
      update: jest.fn(),
    },
    creatorEarningReservation: {
      findUnique: jest.fn(),
      update: jest.fn(),
    },
    financialAuditEvent: {
      create: jest.fn().mockResolvedValue({}),
    },
  };
  const prisma = {
    $transaction: jest.fn((callback: (transaction: typeof tx) => unknown) =>
      Promise.resolve(callback(tx)),
    ),
    creatorWithdrawal: {
      findUnique: jest.fn().mockResolvedValue(null),
      count: jest.fn().mockResolvedValue(0),
      update: jest.fn(),
    },
    payoutDestination: {
      findFirst: jest.fn().mockResolvedValue({
        id: 'destination-1',
        creatorId: 'creator-1',
        providerCode: 'sandbox',
        providerRecipientRef: 'acct_test_1',
        currency: 'GHS',
        status: PayoutDestinationStatus.ACTIVE,
        createdAt: new Date(Date.now() - 86_400_000),
      }),
      findUnique: jest.fn().mockResolvedValue(null),
      create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ id: 'destination-1', ...data }),
      ),
    },
    userProfile: {
      findUnique: jest
        .fn()
        .mockResolvedValue(dateOfBirth ? { dateOfBirth } : null),
    },
    user: {
      findUnique: jest.fn().mockResolvedValue({
        createdAt: new Date('2024-01-01T00:00:00Z'),
      }),
    },
    fxQuote: {
      update: jest.fn(),
    },
    payoutAttempt: {
      update: jest.fn(),
    },
    financialAuditEvent: {
      create: jest.fn().mockResolvedValue({}),
    },
  };
  const earnings = {
    reserve: jest.fn().mockResolvedValue({
      id: 'reservation-1',
      status: 'ACTIVE',
      expiresAt: new Date(Date.now() + 3_600_000),
    }),
  };
  const fxProvider = {
    isConfigured: () => true,
    quote: jest.fn().mockResolvedValue({
      providerCode: 'sandbox',
      providerQuoteRef: 'quote-ref-1',
      currency: 'GHS',
      targetAmountMinor: 850n,
      rateNumerator: 85n,
      rateDenominator: 1000n,
      expiresAt: new Date(Date.now() + 600_000),
    }),
  };
  const payoutProvider = {
    isConfigured: () => true,
    providerCode: 'sandbox',
    createRecipient: jest.fn(),
    listDestinations: jest.fn().mockResolvedValue(null),
    fetchPayoutStatus: jest.fn(),
    submit: jest.fn().mockResolvedValue({
      accepted: true,
      providerTransferRef: 'transfer-ref-1',
    }),
  };
  const service = new CreatorWithdrawalsService(
    prisma as never,
    earnings as never,
    fxProvider,
    payoutProvider,
  );
  return { service, prisma, earnings, fxProvider, payoutProvider, tx };
};

const withdrawalInput = {
  creatorId: 'creator-1',
  destinationId: 'destination-1',
  coinAmount: 100,
  idempotencyKey: 'idem-1',
};

describe('payout age gate', () => {
  it.each([
    ['an under-age creator', new Date('2012-06-15T00:00:00Z')],
    ['a creator with no date of birth', null],
  ])('refuses %s', async (_name, dateOfBirth) => {
    const h = buildHarness({ dateOfBirth });
    await expect(h.service.request(withdrawalInput)).rejects.toBeInstanceOf(
      ForbiddenException,
    );
    expect(h.fxProvider.quote).not.toHaveBeenCalled();
    expect(h.earnings.reserve).not.toHaveBeenCalled();
  });

  it('pays a creator whose completed age reaches the floor', async () => {
    const h = buildHarness({ dateOfBirth: new Date('2008-06-15T00:00:00Z') });
    const withdrawal = await h.service.request(withdrawalInput);
    expect(withdrawal.id).toBe(withdrawalId);
    expect(h.earnings.reserve).toHaveBeenCalled();
  });

  it('fails closed when the age floor is unparseable', async () => {
    const h = buildHarness({ env: { PAYOUT_MINIMUM_AGE: 'soon' } });
    await expect(h.service.request(withdrawalInput)).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );
    expect(h.earnings.reserve).not.toHaveBeenCalled();
  });

  it('raises the floor when operations configure it', async () => {
    const h = buildHarness({
      dateOfBirth: new Date('2008-06-15T00:00:00Z'),
      env: { PAYOUT_MINIMUM_AGE: '21' },
    });
    await expect(h.service.request(withdrawalInput)).rejects.toBeInstanceOf(
      ForbiddenException,
    );
  });
});

describe('payout country gate', () => {
  const destinationInput = {
    creatorId: 'creator-1',
    actorId: 'staff-1',
    requestId: 'req-1',
    providerCode: 'sandbox',
    currency: 'GHS',
  };

  it('refuses a destination outside the supported countries', async () => {
    const h = buildHarness();
    await expect(
      h.service.recordDestination({
        ...destinationInput,
        countryCode: 'NG',
        bankCode: '058',
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(h.payoutProvider.createRecipient).not.toHaveBeenCalled();
  });

  it('accepts a destination in a listed country without asking the provider', async () => {
    const h = buildHarness({
      env: { PAYOUT_SUPPORTED_COUNTRIES: 'GH,NG' },
    });
    h.payoutProvider.createRecipient.mockResolvedValue({
      providerRecipientRef: 'acct_test_1',
      accountLast4: '0123',
    });
    await h.service.recordDestination({
      ...destinationInput,
      countryCode: 'NG',
      bankCode: '058',
      recipient: {
        kind: 'bank',
        accountNumber: '0123456789',
        bankCode: '058',
        accountName: 'Chidi Okonkwo',
      },
    });
    expect(h.payoutProvider.createRecipient).toHaveBeenCalled();
  });

  it('fails closed when the country list is unparseable', async () => {
    const h = buildHarness({
      env: { PAYOUT_SUPPORTED_COUNTRIES: 'everywhere' },
    });
    await expect(
      h.service.recordDestination({
        ...destinationInput,
        countryCode: 'GH',
        bankCode: '058',
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
  });
});
