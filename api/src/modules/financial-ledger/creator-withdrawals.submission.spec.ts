import { ConflictException, ServiceUnavailableException } from '@nestjs/common';
import {
  CreatorEarningReservationStatus,
  CreatorWithdrawalStatus,
  FxQuoteStatus,
  PayoutAttemptStatus,
  PayoutDestinationStatus,
} from '@prisma/client';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;
const anyDate = (): unknown => expect.any(Date) as unknown;

describe('creator payout submission safety boundary', () => {
  const originalEnv = {
    submissions: process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED,
    withdrawals: process.env.CREATOR_WITHDRAWALS_ENABLED,
    minimum: process.env.CREATOR_WITHDRAWAL_MIN_COINS,
    countries: process.env.PAYOUT_SUPPORTED_COUNTRIES,
  };

  beforeEach(() => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'false';
    process.env.CREATOR_WITHDRAWALS_ENABLED = 'true';
    process.env.CREATOR_WITHDRAWAL_MIN_COINS = '1';
    process.env.PAYOUT_SUPPORTED_COUNTRIES = 'US';
  });

  afterAll(() => {
    const restore = (key: string, value: string | undefined): void => {
      if (value === undefined) {
        delete process.env[key];
      } else {
        process.env[key] = value;
      }
    };

    restore('CREATOR_PAYOUT_SUBMISSIONS_ENABLED', originalEnv.submissions);
    restore('CREATOR_WITHDRAWALS_ENABLED', originalEnv.withdrawals);
    restore('CREATOR_WITHDRAWAL_MIN_COINS', originalEnv.minimum);
    restore('PAYOUT_SUPPORTED_COUNTRIES', originalEnv.countries);
  });

  const createHarness = (overrides: Record<string, unknown> = {}) => {
    const withdrawal = {
      id: '33333333-3333-4333-8333-333333333333',
      creatorId: 'creator-1',
      reservationId: '44444444-4444-4444-8444-444444444444',
      fxQuoteId: '55555555-5555-4555-8555-555555555555',
      coinAmount: 100,
      currency: 'USD',
      fiatAmountMinor: 1000n,
      status: CreatorWithdrawalStatus.APPROVED,
      approvalRequestId: 'withdrawal-approval-01',
      approvalRequestedById: 'admin-requester',
      approvalRequestedAt: new Date(),
      approvedById: 'admin-approver',
      approvedAt: new Date(),
      destination: {
        creatorId: 'creator-1',
        providerCode: 'PROVIDER',
        providerRecipientRef: 'recipient-token',
        status: PayoutDestinationStatus.ACTIVE,
        currency: 'USD',
        countryCode: 'US',
      },
      fxQuote: {
        creatorId: 'creator-1',
        coinAmount: 100,
        targetCurrency: 'USD',
        targetAmountMinor: 1000n,
        status: FxQuoteStatus.ACTIVE,
        expiresAt: new Date(Date.now() + 60_000),
      },
      reservation: {
        id: '44444444-4444-4444-8444-444444444444',
        status: CreatorEarningReservationStatus.ACTIVE,
        amount: 100,
      },
      attempts: [],
      ...overrides,
    };
    const tx = {
      $queryRaw: jest.fn(),
      creatorWithdrawal: {
        findUnique: jest.fn().mockResolvedValue(withdrawal),
        update: jest.fn(),
      },
      payoutAttempt: {
        create: jest.fn().mockResolvedValue({
          id: 'attempt-1',
          idempotencyKey: 'payout:33333333-3333-4333-8333-333333333333',
        }),
        findUnique: jest
          .fn()
          .mockResolvedValue({ status: PayoutAttemptStatus.CREATED }),
        update: jest.fn(),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      fxQuote: {
        update: jest.fn(),
      },
      creatorEarningReservation: {
        findUnique: jest.fn().mockResolvedValue(withdrawal.reservation),
        update: jest.fn(),
      },
      financialAuditEvent: {
        create: jest.fn(),
      },
    };
    const prisma = {
      $transaction: jest.fn((callback: (transaction: typeof tx) => unknown) =>
        callback(tx),
      ),
      payoutAttempt: {
        update: jest.fn(),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        findUnique: jest.fn().mockResolvedValue(null),
      },
    };
    const payoutProvider = {
      isConfigured: jest.fn().mockReturnValue(true),
      submit: jest.fn(),
      providerCode: withdrawal.destination.providerCode,
    };
    const service = new CreatorWithdrawalsService(
      prisma as never,
      {} as never,
      {} as never,
      payoutProvider as never,
    );

    return { service, prisma, tx, payoutProvider, withdrawal };
  };

  it('keeps the submission kill switch closed by default', async () => {
    const { service, prisma, payoutProvider } = createHarness();

    await expect(
      service.submitApproved('33333333-3333-4333-8333-333333333333'),
    ).rejects.toBeInstanceOf(ServiceUnavailableException);

    expect(prisma.$transaction).not.toHaveBeenCalled();
    expect(payoutProvider.isConfigured).not.toHaveBeenCalled();
    expect(payoutProvider.submit).not.toHaveBeenCalled();
  });

  it('requires persisted dual-control approval metadata before preparing a payout', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, tx, payoutProvider } = createHarness({
      approvalRequestId: null,
      approvalRequestedById: null,
      approvalRequestedAt: null,
      approvedById: null,
      approvedAt: null,
    });

    await expect(
      service.submitApproved('33333333-3333-4333-8333-333333333333'),
    ).rejects.toBeInstanceOf(ConflictException);

    expect(tx.payoutAttempt.create).not.toHaveBeenCalled();
    expect(payoutProvider.submit).not.toHaveBeenCalled();
  });

  it('rejects a withdrawal approved by the same administrator who requested it', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, tx, payoutProvider } = createHarness({
      approvedById: 'admin-requester',
    });

    await expect(
      service.submitApproved('33333333-3333-4333-8333-333333333333'),
    ).rejects.toBeInstanceOf(ConflictException);

    expect(tx.payoutAttempt.create).not.toHaveBeenCalled();
    expect(payoutProvider.submit).not.toHaveBeenCalled();
  });

  it('requires an active earnings reservation before creating a payout attempt', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, tx, payoutProvider } = createHarness({
      reservation: {
        id: '44444444-4444-4444-8444-444444444444',
        status: CreatorEarningReservationStatus.SETTLED,
        amount: 100,
      },
    });

    await expect(
      service.submitApproved('33333333-3333-4333-8333-333333333333'),
    ).rejects.toBeInstanceOf(ConflictException);

    expect(tx.payoutAttempt.create).not.toHaveBeenCalled();
    expect(payoutProvider.submit).not.toHaveBeenCalled();
  });

  it('atomically records a provider rejection and releases the earnings reservation', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, prisma, tx, payoutProvider, withdrawal } = createHarness();
    payoutProvider.submit.mockResolvedValue({
      accepted: false,
      errorCode: 'BANK_ACCOUNT_CLOSED',
    });

    await expect(service.submitApproved(withdrawal.id)).resolves.toEqual({
      status: 'FAILED',
    });

    expect(prisma.$transaction).toHaveBeenCalledTimes(2);
    expect(tx.payoutAttempt.update).toHaveBeenCalledWith(
      partial({
        where: { id: 'attempt-1' },
        data: partial({
          status: PayoutAttemptStatus.FAILED,
          providerErrorCode: 'BANK_ACCOUNT_CLOSED',
          completedAt: anyDate(),
        }),
      }),
    );
    expect(tx.creatorWithdrawal.update).toHaveBeenLastCalledWith(
      partial({
        where: { id: withdrawal.id },
        data: partial({
          status: CreatorWithdrawalStatus.FAILED,
          failureCode: 'BANK_ACCOUNT_CLOSED',
          completedAt: anyDate(),
        }),
      }),
    );
    expect(tx.creatorEarningReservation.update).toHaveBeenCalledWith(
      partial({
        where: { id: withdrawal.reservationId },
        data: partial({
          status: CreatorEarningReservationStatus.RELEASED,
          finalizedAt: anyDate(),
        }),
      }),
    );
    expect(tx.financialAuditEvent.create).toHaveBeenCalledTimes(2);
    expect(tx.financialAuditEvent.create).toHaveBeenNthCalledWith(
      1,
      partial({
        data: partial({
          eventType: 'CREATOR_PAYOUT_REJECTED',
          subjectId: withdrawal.id,
        }),
      }),
    );
    expect(tx.financialAuditEvent.create).toHaveBeenNthCalledWith(
      2,
      partial({
        data: partial({
          eventType: 'CREATOR_EARNINGS_RESERVATION_RELEASED',
          subjectId: withdrawal.reservationId,
        }),
      }),
    );
    expect(prisma.payoutAttempt.update).not.toHaveBeenCalled();
    expect(tx.$queryRaw).toHaveBeenCalledTimes(3);
    expect(
      tx.payoutAttempt.findUnique.mock.invocationCallOrder[0],
    ).toBeGreaterThan(tx.$queryRaw.mock.invocationCallOrder[1]);
    expect(tx.$queryRaw.mock.invocationCallOrder[2]).toBeGreaterThan(
      tx.payoutAttempt.findUnique.mock.invocationCallOrder[0],
    );
  });

  it('blocks submission to a Bachs destination the provider has not cleared', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, tx, payoutProvider } = createHarness({
      destination: {
        creatorId: 'creator-1',
        providerCode: 'bachs',
        providerRecipientRef: 'pd_7Kq2mNv4XbR9dLc0',
        status: PayoutDestinationStatus.ACTIVE,
        providerStatus: 'pending_review',
        providerUsable: false,
        currency: 'USD',
        countryCode: 'US',
      },
    });

    await expect(
      service.submitApproved('33333333-3333-4333-8333-333333333333'),
    ).rejects.toThrow(/not been cleared/);

    expect(tx.payoutAttempt.create).not.toHaveBeenCalled();
    expect(payoutProvider.submit).not.toHaveBeenCalled();
  });

  it('blocks a Bachs destination that carries no provider verdict at all', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, payoutProvider } = createHarness({
      destination: {
        creatorId: 'creator-1',
        providerCode: 'bachs',
        providerRecipientRef: 'pd_7Kq2mNv4XbR9dLc0',
        status: PayoutDestinationStatus.ACTIVE,
        providerStatus: null,
        providerUsable: null,
        currency: 'USD',
        countryCode: 'US',
      },
    });

    await expect(
      service.submitApproved('33333333-3333-4333-8333-333333333333'),
    ).rejects.toThrow(/not been cleared/);

    expect(payoutProvider.submit).not.toHaveBeenCalled();
  });

  it('submits once a Bachs destination carries a positive provider verdict', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, payoutProvider, withdrawal } = createHarness({
      destination: {
        creatorId: 'creator-1',
        providerCode: 'bachs',
        providerRecipientRef: 'pd_7Kq2mNv4XbR9dLc0',
        status: PayoutDestinationStatus.ACTIVE,
        providerStatus: 'approved',
        providerUsable: true,
        currency: 'USD',
        countryCode: 'US',
      },
    });
    payoutProvider.submit.mockResolvedValue({
      accepted: false,
      errorCode: 'BANK_ACCOUNT_CLOSED',
    });

    await expect(service.submitApproved(withdrawal.id)).resolves.toEqual({
      status: 'FAILED',
    });

    expect(payoutProvider.submit).toHaveBeenCalledTimes(1);
  });

  it('does not overwrite an attempt already finalized by a competing provider event', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, tx, payoutProvider, withdrawal } = createHarness();
    payoutProvider.submit.mockResolvedValue({
      accepted: false,
      errorCode: 'BANK_ACCOUNT_CLOSED',
    });
    tx.payoutAttempt.findUnique.mockResolvedValue({
      status: PayoutAttemptStatus.SUCCEEDED,
    });

    await expect(service.submitApproved(withdrawal.id)).rejects.toBeInstanceOf(
      ConflictException,
    );

    expect(tx.creatorEarningReservation.findUnique).not.toHaveBeenCalled();
    expect(tx.payoutAttempt.update).not.toHaveBeenCalled();
    expect(tx.creatorWithdrawal.update).toHaveBeenCalledTimes(1);
  });

  it('does not relabel a known provider rejection as UNKNOWN when finalization fails', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, prisma, tx, payoutProvider, withdrawal } = createHarness();
    payoutProvider.submit.mockResolvedValue({
      accepted: false,
      errorCode: 'BANK_ACCOUNT_CLOSED',
    });
    tx.creatorEarningReservation.update.mockRejectedValue(
      new Error('reservation write failed'),
    );

    await expect(service.submitApproved(withdrawal.id)).rejects.toThrow(
      'reservation write failed',
    );

    expect(prisma.payoutAttempt.update).not.toHaveBeenCalled();
  });

  it('marks an ambiguous provider exception as UNKNOWN', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, prisma, payoutProvider, withdrawal } = createHarness();
    payoutProvider.submit.mockRejectedValue(new Error('provider timeout'));

    await expect(service.submitApproved(withdrawal.id)).rejects.toThrow(
      'provider timeout',
    );

    expect(prisma.payoutAttempt.update).toHaveBeenCalledWith({
      where: { id: 'attempt-1' },
      data: {
        status: PayoutAttemptStatus.UNKNOWN,
        providerErrorCode: 'PROVIDER_OUTCOME_UNKNOWN',
      },
    });
  });
  it('keeps an attempt the poller settled during the submission call settled', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, tx, prisma, payoutProvider, withdrawal } = createHarness();
    payoutProvider.submit.mockResolvedValue({
      accepted: true,
      providerTransferRef: 'tr_settled_1',
    });
    tx.payoutAttempt.updateMany.mockResolvedValue({ count: 0 });
    tx.payoutAttempt.findUnique.mockResolvedValue({
      status: PayoutAttemptStatus.SUCCEEDED,
      providerTransferRef: 'tr_settled_1',
    });

    await expect(service.submitApproved(withdrawal.id)).resolves.toEqual({
      status: 'SUBMITTED',
    });

    expect(tx.payoutAttempt.updateMany).toHaveBeenCalledWith(
      partial({
        where: { id: 'attempt-1', status: PayoutAttemptStatus.CREATED },
      }),
    );
    expect(tx.financialAuditEvent.create).not.toHaveBeenCalledWith(
      partial({
        data: partial({
          eventType: 'CREATOR_PAYOUT_SUBMITTED',
        }),
      }),
    );
    expect(prisma.payoutAttempt.updateMany).not.toHaveBeenCalled();
  });

  it('records the submission only on a still-created attempt', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, tx, payoutProvider, withdrawal } = createHarness();
    payoutProvider.submit.mockResolvedValue({
      accepted: true,
      providerTransferRef: 'tr_new_1',
    });

    await expect(service.submitApproved(withdrawal.id)).resolves.toEqual({
      status: 'SUBMITTED',
    });

    expect(tx.payoutAttempt.updateMany).toHaveBeenCalledWith(
      partial({
        where: { id: 'attempt-1', status: PayoutAttemptStatus.CREATED },
        data: partial({
          status: PayoutAttemptStatus.SUBMITTED,
          providerTransferRef: 'tr_new_1',
        }),
      }),
    );
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith(
      partial({
        data: partial({
          eventType: 'CREATOR_PAYOUT_SUBMITTED',
        }),
      }),
    );
  });

  it('marks persistence that fails on a still-created attempt as UNKNOWN', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, prisma, tx, payoutProvider, withdrawal } = createHarness();
    payoutProvider.submit.mockResolvedValue({
      accepted: true,
      providerTransferRef: 'tr_lost_1',
    });
    tx.payoutAttempt.updateMany.mockRejectedValue(new Error('db write failed'));
    prisma.payoutAttempt.findUnique.mockResolvedValue({
      status: PayoutAttemptStatus.CREATED,
    });

    await expect(service.submitApproved(withdrawal.id)).rejects.toThrow(
      'db write failed',
    );

    expect(prisma.payoutAttempt.updateMany).toHaveBeenCalledWith(
      partial({
        where: { id: 'attempt-1', status: PayoutAttemptStatus.CREATED },
        data: partial({
          status: PayoutAttemptStatus.UNKNOWN,
          providerErrorCode: 'PROVIDER_OUTCOME_PERSISTENCE_UNKNOWN',
        }),
      }),
    );
  });

  it('does not downgrade a finalized attempt when persistence fails', async () => {
    process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
    const { service, prisma, tx, payoutProvider, withdrawal } = createHarness();
    payoutProvider.submit.mockResolvedValue({
      accepted: true,
      providerTransferRef: 'tr_raced_1',
    });
    tx.payoutAttempt.updateMany.mockRejectedValue(new Error('db write failed'));
    prisma.payoutAttempt.findUnique.mockResolvedValue({
      status: PayoutAttemptStatus.FAILED,
    });

    await expect(service.submitApproved(withdrawal.id)).rejects.toThrow(
      'db write failed',
    );

    expect(prisma.payoutAttempt.updateMany).not.toHaveBeenCalled();
  });

  describe('submission-time provider, currency and country gates', () => {
    it('refuses a withdrawal whose destination names another provider', async () => {
      process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
      const { service, tx, payoutProvider } = createHarness({
        destination: {
          creatorId: 'creator-1',
          providerCode: 'legacy-provider',
          providerRecipientRef: 'recipient-token',
          status: PayoutDestinationStatus.ACTIVE,
          currency: 'USD',
          countryCode: 'US',
        },
      });
      payoutProvider.providerCode = 'PROVIDER';

      await expect(
        service.submitApproved('33333333-3333-4333-8333-333333333333'),
      ).rejects.toThrow(
        /names a payout provider other than the configured one/,
      );

      expect(tx.payoutAttempt.create).not.toHaveBeenCalled();
      expect(payoutProvider.submit).not.toHaveBeenCalled();
    });

    it('refuses a withdrawal whose destination currency drifted from it', async () => {
      process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
      const { service, tx, payoutProvider } = createHarness({
        destination: {
          creatorId: 'creator-1',
          providerCode: 'PROVIDER',
          providerRecipientRef: 'recipient-token',
          status: PayoutDestinationStatus.ACTIVE,
          currency: 'NGN',
          countryCode: 'US',
        },
      });

      await expect(
        service.submitApproved('33333333-3333-4333-8333-333333333333'),
      ).rejects.toThrow(/currency does not match the withdrawal/);

      expect(tx.payoutAttempt.create).not.toHaveBeenCalled();
      expect(payoutProvider.submit).not.toHaveBeenCalled();
    });

    it('refuses a withdrawal whose destination country is no longer supported', async () => {
      process.env.CREATOR_PAYOUT_SUBMISSIONS_ENABLED = 'true';
      process.env.PAYOUT_SUPPORTED_COUNTRIES = 'GB';
      const { service, tx, payoutProvider } = createHarness();

      await expect(
        service.submitApproved('33333333-3333-4333-8333-333333333333'),
      ).rejects.toThrow(/no longer supported in the destination country/);

      expect(tx.payoutAttempt.create).not.toHaveBeenCalled();
      expect(payoutProvider.submit).not.toHaveBeenCalled();
    });
  });
});
