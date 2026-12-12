import {
  CreatorWithdrawalStatus,
  PayoutDestinationStatus,
} from '@prisma/client';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';

const withdrawalId = '33333333-3333-4333-8333-333333333333';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;
const anyDate = (): unknown => expect.any(Date) as unknown;

const buildHarness = () => {
  const tx = {
    $queryRaw: jest.fn(),
    $executeRaw: jest.fn().mockResolvedValue([]),
    fxQuote: {
      create: jest.fn().mockResolvedValue({ id: 'quote-1' }),
      update: jest.fn(),
    },
    creatorWithdrawal: {
      findUnique: jest.fn().mockResolvedValue(null),
      count: jest.fn().mockResolvedValue(0),
      create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ id: withdrawalId, ...data }),
      ),
      update: jest.fn(),
    },
    user: {
      findUnique: jest.fn().mockResolvedValue({
        createdAt: new Date('2025-01-01T00:00:00Z'),
      }),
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
        currency: 'USD',
        status: PayoutDestinationStatus.ACTIVE,
        createdAt: new Date(Date.now() - 86_400_000),
      }),
    },
    user: {
      findUnique: jest.fn().mockResolvedValue({
        createdAt: new Date('2025-01-01T00:00:00Z'),
      }),
    },
    userProfile: {
      findUnique: jest.fn().mockResolvedValue({
        dateOfBirth: new Date('2000-01-01T00:00:00Z'),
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
      currency: 'USD',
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
  return { service, prisma, tx, payoutProvider };
};

const withAutoApprovalEnv = (
  overrides: Record<string, string | undefined> = {},
) => {
  process.env.CREATOR_WITHDRAWALS_ENABLED = 'true';
  process.env.CREATOR_WITHDRAWAL_MIN_COINS = '10';
  process.env.CREATOR_WITHDRAWAL_AUTO_APPROVAL_ENABLED = 'true';
  for (const [key, value] of Object.entries(overrides)) {
    if (value === undefined) {
      delete process.env[key];
    } else {
      process.env[key] = value;
    }
  }
};

afterEach(() => {
  for (const key of [
    'CREATOR_WITHDRAWALS_ENABLED',
    'CREATOR_WITHDRAWAL_MIN_COINS',
    'CREATOR_WITHDRAWAL_AUTO_APPROVAL_ENABLED',
    'CREATOR_WITHDRAWAL_REVIEW_MAX_COINS',
    'CREATOR_WITHDRAWAL_REVIEW_NEW_DESTINATION_MINUTES',
    'CREATOR_WITHDRAWAL_REVIEW_WINDOW_HOURS',
    'CREATOR_WITHDRAWAL_REVIEW_MAX_PER_WINDOW',
    'CREATOR_WITHDRAWAL_REVIEW_MIN_ACCOUNT_AGE_DAYS',
    'CREATOR_PAYOUT_SUBMISSIONS_ENABLED',
  ]) {
    delete process.env[key];
  }
});

const requestInput = {
  creatorId: 'creator-1',
  destinationId: 'destination-1',
  coinAmount: 100,
  idempotencyKey: 'wd-test-01',
};

describe('CreatorWithdrawalsService auto-approval', () => {
  it('auto-approves a clean withdrawal and audits the decision', async () => {
    withAutoApprovalEnv();
    const { service, tx } = buildHarness();

    const withdrawal = await service.request(requestInput);

    expect(tx.creatorWithdrawal.create).toHaveBeenCalledWith({
      data: partial({
        status: CreatorWithdrawalStatus.APPROVED,
        autoApprovedAt: anyDate(),
        riskCodes: null,
      }),
    });
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith({
      data: partial({
        eventType: 'CREATOR_WITHDRAWAL_AUTO_APPROVED',
        subjectId: withdrawalId,
      }),
    });
    expect(withdrawal.status).toBe(CreatorWithdrawalStatus.APPROVED);
  });

  it('flags a withdrawal above the review cap instead of approving it', async () => {
    withAutoApprovalEnv({ CREATOR_WITHDRAWAL_REVIEW_MAX_COINS: '50' });
    const { service, tx } = buildHarness();

    const withdrawal = await service.request(requestInput);

    const created = tx.creatorWithdrawal.create.mock.calls[0][0].data;
    expect(created.status).toBeUndefined();
    expect(created.autoApprovedAt).toBeNull();
    expect(created.riskCodes).toBe('AMOUNT_ABOVE_REVIEW_CAP');
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith({
      data: partial({
        eventType: 'CREATOR_WITHDRAWAL_FLAGGED_FOR_REVIEW',
        metadata: partial({ riskCodes: ['AMOUNT_ABOVE_REVIEW_CAP'] }),
      }),
    });
    expect(withdrawal.status).toBeUndefined();
  });

  it('flags a payout destination created inside the review window', async () => {
    withAutoApprovalEnv({
      CREATOR_WITHDRAWAL_REVIEW_NEW_DESTINATION_MINUTES: '60',
    });
    const { service, tx, prisma } = buildHarness();
    prisma.payoutDestination.findFirst.mockResolvedValue({
      id: 'destination-1',
      creatorId: 'creator-1',
      currency: 'USD',
      status: PayoutDestinationStatus.ACTIVE,
      createdAt: new Date(Date.now() - 60_000),
    });

    await service.request(requestInput);

    const created = tx.creatorWithdrawal.create.mock.calls[0][0].data;
    expect(created.riskCodes).toBe('NEW_PAYOUT_DESTINATION');
    expect(created.status).toBeUndefined();
  });

  it('flags a young creator account when the minimum age is configured', async () => {
    withAutoApprovalEnv({
      CREATOR_WITHDRAWAL_REVIEW_MIN_ACCOUNT_AGE_DAYS: '30',
    });
    const { service, tx } = buildHarness();
    tx.user.findUnique.mockResolvedValue({
      createdAt: new Date(Date.now() - 5 * 86_400_000),
    });

    await service.request(requestInput);

    const created = tx.creatorWithdrawal.create.mock.calls[0][0].data;
    expect(created.riskCodes).toBe('YOUNG_CREATOR_ACCOUNT');
  });

  it('serializes the risk decision behind a per-creator advisory lock', async () => {
    withAutoApprovalEnv({
      CREATOR_WITHDRAWAL_REVIEW_WINDOW_HOURS: '24',
      CREATOR_WITHDRAWAL_REVIEW_MAX_PER_WINDOW: '2',
    });
    const { service, tx } = buildHarness();

    await service.request(requestInput);

    expect(tx.$executeRaw).toHaveBeenCalledTimes(1);
    const [query, lockKey] = tx.$executeRaw.mock.calls[0] as [
      TemplateStringsArray,
      string,
    ];
    expect(String(query)).toContain('pg_advisory_xact_lock');
    expect(lockKey).toBe('creator-withdrawal-auto-approval:creator-1');
    expect(tx.$executeRaw.mock.invocationCallOrder[0]).toBeLessThan(
      tx.creatorWithdrawal.count.mock.invocationCallOrder[0],
    );
    expect(tx.$executeRaw.mock.invocationCallOrder[0]).toBeLessThan(
      tx.creatorWithdrawal.create.mock.invocationCallOrder[0],
    );
  });

  it('counts the velocity signal inside the creation transaction', async () => {
    withAutoApprovalEnv({
      CREATOR_WITHDRAWAL_REVIEW_WINDOW_HOURS: '24',
      CREATOR_WITHDRAWAL_REVIEW_MAX_PER_WINDOW: '2',
    });
    const { service, tx, prisma } = buildHarness();

    await service.request(requestInput);

    expect(tx.creatorWithdrawal.count).toHaveBeenCalledTimes(1);
    expect(prisma.creatorWithdrawal.count).not.toHaveBeenCalled();
  });

  it('flags a withdrawal when the velocity limit is exceeded', async () => {
    withAutoApprovalEnv({
      CREATOR_WITHDRAWAL_REVIEW_WINDOW_HOURS: '24',
      CREATOR_WITHDRAWAL_REVIEW_MAX_PER_WINDOW: '2',
    });
    const { service, tx } = buildHarness();
    tx.creatorWithdrawal.count.mockResolvedValue(2);

    await service.request(requestInput);

    const created = tx.creatorWithdrawal.create.mock.calls[0][0].data;
    expect(created.riskCodes).toBe('WITHDRAWAL_VELOCITY');
  });

  it('leaves withdrawals untouched when auto-approval is disabled', async () => {
    process.env.CREATOR_WITHDRAWALS_ENABLED = 'true';
    process.env.CREATOR_WITHDRAWAL_MIN_COINS = '10';
    delete process.env.CREATOR_WITHDRAWAL_AUTO_APPROVAL_ENABLED;
    const { service, tx } = buildHarness();

    await service.request(requestInput);

    const created = tx.creatorWithdrawal.create.mock.calls[0][0].data;
    expect(created.status).toBeUndefined();
    expect(created.autoApprovedAt).toBeNull();
    expect(created.riskCodes).toBeNull();
    const eventTypes = tx.financialAuditEvent.create.mock.calls.map(
      (call: [{ data: { eventType: string } }]) => call[0].data.eventType,
    );
    expect(eventTypes).not.toContain('CREATOR_WITHDRAWAL_AUTO_APPROVED');
    expect(eventTypes).not.toContain('CREATOR_WITHDRAWAL_FLAGGED_FOR_REVIEW');
  });

  it('submits an auto-approved withdrawal without dual-control approval', async () => {
    withAutoApprovalEnv();
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, tx, payoutProvider } = buildHarness();
    tx.creatorWithdrawal.findUnique.mockResolvedValue({
      id: withdrawalId,
      creatorId: 'creator-1',
      reservationId: 'reservation-1',
      fxQuoteId: 'quote-1',
      coinAmount: 100,
      currency: 'USD',
      fiatAmountMinor: 850n,
      status: CreatorWithdrawalStatus.APPROVED,
      autoApprovedAt: new Date(),
      approvalRequestId: null,
      approvalRequestedById: null,
      approvalRequestedAt: null,
      approvedById: null,
      approvedAt: null,
      reservation: { status: 'ACTIVE', id: 'reservation-1' },
      destination: {
        providerCode: 'sandbox',
        providerRecipientRef: 'acct_test_1',
        creatorId: 'creator-1',
        status: PayoutDestinationStatus.ACTIVE,
        currency: 'USD',
        countryCode: 'GH',
      },
      fxQuote: {
        creatorId: 'creator-1',
        coinAmount: 100,
        targetCurrency: 'USD',
        targetAmountMinor: 850n,
        status: 'ACTIVE',
        expiresAt: new Date(Date.now() + 600_000),
      },
      attempts: [],
    });

    await service.request(requestInput);

    expect(payoutProvider.submit).toHaveBeenCalled();
    expect(tx.payoutAttempt.create).toHaveBeenCalledWith({
      data: partial({ idempotencyKey: `payout:${withdrawalId}` }),
    });
  });

  it('still refuses an approved withdrawal that has no approval records', async () => {
    withAutoApprovalEnv();
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, tx, payoutProvider } = buildHarness();
    tx.creatorWithdrawal.findUnique.mockResolvedValue({
      id: withdrawalId,
      creatorId: 'creator-1',
      reservationId: 'reservation-1',
      fxQuoteId: 'quote-1',
      coinAmount: 100,
      currency: 'USD',
      fiatAmountMinor: 850n,
      status: CreatorWithdrawalStatus.APPROVED,
      autoApprovedAt: null,
      approvalRequestId: null,
      approvalRequestedById: null,
      approvalRequestedAt: null,
      approvedById: null,
      approvedAt: null,
      reservation: { status: 'ACTIVE' },
      destination: {
        providerCode: 'sandbox',
        providerRecipientRef: 'acct_test_1',
        creatorId: 'creator-1',
        status: PayoutDestinationStatus.ACTIVE,
        currency: 'USD',
        countryCode: 'GH',
      },
      fxQuote: {
        creatorId: 'creator-1',
        coinAmount: 100,
        targetCurrency: 'USD',
        targetAmountMinor: 850n,
        status: 'ACTIVE',
        expiresAt: new Date(Date.now() + 600_000),
      },
      attempts: [],
    });

    await expect(service.submitApproved(withdrawalId)).rejects.toThrow(
      'A complete dual-control approval',
    );
    expect(payoutProvider.submit).not.toHaveBeenCalled();
  });
});
