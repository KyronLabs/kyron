import {
  BadRequestException,
  ConflictException,
  ServiceUnavailableException,
} from '@nestjs/common';
import {
  CreatorEarningReservationStatus,
  CreatorWithdrawalStatus,
  FxQuoteStatus,
  PayoutAttemptStatus,
} from '@prisma/client';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';
import type { FxQuoteResult } from './creator-withdrawals.service';

const withdrawalId = '33333333-3333-4333-8333-333333333333';
const destinationId = '22222222-2222-4222-8222-222222222222';
const oldReservationId = '44444444-4444-4444-8444-444444444444';
const oldQuoteId = '55555555-5555-4555-8555-555555555555';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;
const anyDate = (): unknown => expect.any(Date) as unknown;

const newQuote = (overrides: Partial<FxQuoteResult> = {}): FxQuoteResult => ({
  providerCode: 'BACHS',
  currency: 'GHS',
  targetAmountMinor: 13_000n,
  rateNumerator: 13n,
  rateDenominator: 100n,
  expiresAt: new Date(Date.now() + 25_000),
  ...overrides,
});

const buildWithdrawal = (
  overrides: Record<string, unknown> = {},
): Record<string, unknown> => ({
  id: withdrawalId,
  creatorId: 'creator-1',
  reservationId: oldReservationId,
  destinationId,
  fxQuoteId: oldQuoteId,
  coinAmount: 100,
  currency: 'GHS',
  fiatAmountMinor: 12_000n,
  status: CreatorWithdrawalStatus.APPROVED,
  fxQuote: {
    id: oldQuoteId,
    status: FxQuoteStatus.ACTIVE,
    expiresAt: new Date(Date.now() - 60_000),
  },
  reservation: {
    id: oldReservationId,
    status: CreatorEarningReservationStatus.ACTIVE,
    amount: 100,
  },
  destination: { id: destinationId, status: 'ACTIVE' },
  attempts: [],
  ...overrides,
});

const createHarness = (withdrawal: Record<string, unknown>) => {
  const tx = {
    $queryRaw: jest.fn(),
    creatorWithdrawal: {
      findUnique: jest.fn().mockResolvedValue(withdrawal),
      update: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ ...withdrawal, ...data }),
      ),
    },
    creatorEarningReservation: {
      update: jest.fn(),
    },
    fxQuote: {
      update: jest.fn(),
      create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({
          id: '66666666-6666-4666-8666-666666666666',
          ...data,
        }),
      ),
    },
    financialAuditEvent: {
      create: jest.fn().mockResolvedValue({}),
    },
  };
  const prisma = {
    creatorWithdrawal: {
      findUnique: jest.fn().mockResolvedValue({
        creatorId: 'creator-1',
        coinAmount: 100,
        currency: 'GHS',
      }),
    },
    $transaction: jest.fn((callback: (transaction: typeof tx) => unknown) =>
      callback(tx),
    ),
  };
  const earnings = {
    reserveWithinTransaction: jest.fn(
      ({ idempotencyKey }: { idempotencyKey: string }) =>
        Promise.resolve({
          id: '77777777-7777-4777-8777-777777777777',
          idempotencyKey,
        }),
    ),
  };
  const fxProvider = {
    isConfigured: jest.fn().mockReturnValue(true),
    quote: jest.fn().mockResolvedValue(newQuote()),
  };
  const service = new CreatorWithdrawalsService(
    prisma as never,
    earnings as never,
    fxProvider as never,
    {} as never,
  );
  return { service, prisma, tx, earnings, fxProvider };
};

const requote = (service: CreatorWithdrawalsService) =>
  service.requoteExpiredWithdrawal({
    withdrawalId,
    actorId: 'operator-1',
    requestId: 'withdrawal-requote-01',
  });

describe('CreatorWithdrawalsService expired-quote re-quote', () => {
  it('re-prices, re-reserves and swaps the quote atomically', async () => {
    const { service, tx, earnings, fxProvider } =
      createHarness(buildWithdrawal());

    const updated = await requote(service);

    expect(fxProvider.quote).toHaveBeenCalledWith({
      creatorId: 'creator-1',
      coinAmount: 100,
      targetCurrency: 'GHS',
    });
    expect(tx.creatorEarningReservation.update).toHaveBeenCalledWith({
      where: { id: oldReservationId },
      data: partial({
        status: CreatorEarningReservationStatus.RELEASED,
        finalizedAt: anyDate(),
      }),
    });
    expect(earnings.reserveWithinTransaction).toHaveBeenCalledWith(
      tx,
      partial({
        creatorId: 'creator-1',
        amount: 100,
        idempotencyKey: `withdrawal-requote:${withdrawalId}:${oldQuoteId}`,
      }),
    );
    const reserveArgs = earnings.reserveWithinTransaction.mock
      .calls[0] as unknown as [unknown, { expiresAt: Date }];
    expect(reserveArgs[1].expiresAt.getTime()).toBeGreaterThan(Date.now());
    expect(tx.fxQuote.update).toHaveBeenCalledWith({
      where: { id: oldQuoteId },
      data: { status: FxQuoteStatus.EXPIRED },
    });
    expect(tx.fxQuote.create).toHaveBeenCalledWith({
      data: partial({
        creatorId: 'creator-1',
        coinAmount: 100,
        targetCurrency: 'GHS',
        targetAmountMinor: 13_000n,
        providerQuoteRef: undefined,
      }),
    });
    expect(tx.creatorWithdrawal.update).toHaveBeenCalledWith({
      where: { id: withdrawalId },
      data: partial({
        fiatAmountMinor: 13_000n,
      }),
    });
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith({
      data: partial({
        eventType: 'CREATOR_WITHDRAWAL_REQUOTED',
        subjectId: withdrawalId,
        metadata: partial({
          priorFxQuoteId: oldQuoteId,
          priorFiatAmountMinor: '12000',
          newFiatAmountMinor: '13000',
          approvalReset: true,
        }),
      }),
    });
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith({
      data: partial({
        eventType: 'CREATOR_EARNINGS_RESERVATION_RELEASED',
        subjectId: oldReservationId,
        metadata: partial({
          reason: 'FX_QUOTE_EXPIRED_REQUOTE',
          amount: 100,
        }),
      }),
    });
    expect(updated.fiatAmountMinor).toBe(13_000n);
    expect(updated.status).toBe(CreatorWithdrawalStatus.UNDER_REVIEW);
  });

  it('keeps the approval when the re-price lands on the same figure', async () => {
    const { service, tx } = createHarness(
      buildWithdrawal({ fiatAmountMinor: 13_000n }),
    );

    const updated = await requote(service);

    const updateArg = tx.creatorWithdrawal.update.mock.calls[0][0] as {
      data: Record<string, unknown>;
    };
    expect(updateArg.data.status).toBeUndefined();
    expect(updateArg.data.approvedAt).toBeUndefined();
    expect(updateArg.data.approvalRequestId).toBeUndefined();
    expect(updateArg.data.fiatAmountMinor).toEqual(13_000n);
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith({
      data: partial({
        eventType: 'CREATOR_WITHDRAWAL_REQUOTED',
        metadata: partial({ approvalReset: false }),
      }),
    });
    expect(updated.status).toBe(CreatorWithdrawalStatus.APPROVED);
  });

  it('refuses a withdrawal whose quote has not expired', async () => {
    const { service, tx, fxProvider } = createHarness(
      buildWithdrawal({
        fxQuote: {
          id: oldQuoteId,
          status: FxQuoteStatus.ACTIVE,
          expiresAt: new Date(Date.now() + 60_000),
        },
      }),
    );

    await expect(requote(service)).rejects.toThrow(ConflictException);
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
    expect(fxProvider.quote).toHaveBeenCalled();
  });

  it('refuses a withdrawal that has already been submitted', async () => {
    const { service, tx } = createHarness(
      buildWithdrawal({ status: CreatorWithdrawalStatus.PROCESSING }),
    );

    await expect(requote(service)).rejects.toThrow(ConflictException);
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
  });

  it('refuses a withdrawal with an unresolved payout attempt', async () => {
    const { service, tx } = createHarness(
      buildWithdrawal({
        attempts: [{ status: PayoutAttemptStatus.UNKNOWN }],
      }),
    );

    await expect(requote(service)).rejects.toThrow(ConflictException);
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
  });

  it('refuses a withdrawal whose reservation is no longer active', async () => {
    const { service, tx } = createHarness(
      buildWithdrawal({
        reservation: {
          id: oldReservationId,
          status: CreatorEarningReservationStatus.RELEASED,
          amount: 100,
        },
      }),
    );

    await expect(requote(service)).rejects.toThrow(ConflictException);
    expect(tx.creatorEarningReservation.update).not.toHaveBeenCalled();
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
  });

  it('changes nothing when the creator no longer has the earnings', async () => {
    const { service, tx, earnings } = createHarness(buildWithdrawal());
    earnings.reserveWithinTransaction.mockRejectedValue(
      new BadRequestException(
        'The creator does not have enough available withdrawable earnings.',
      ),
    );

    await expect(requote(service)).rejects.toThrow(BadRequestException);
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
    expect(tx.fxQuote.create).not.toHaveBeenCalled();
  });

  it('does nothing while no FX provider is configured', async () => {
    const { service, prisma, fxProvider } = createHarness(buildWithdrawal());
    fxProvider.isConfigured.mockReturnValue(false);

    await expect(requote(service)).rejects.toThrow(ServiceUnavailableException);
    expect(fxProvider.quote).not.toHaveBeenCalled();
    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('refuses an invalid fresh quote instead of binding it', async () => {
    const { service, prisma, tx, fxProvider } =
      createHarness(buildWithdrawal());
    fxProvider.quote.mockResolvedValue(
      newQuote({ currency: 'NGN', targetAmountMinor: 0n }),
    );

    await expect(requote(service)).rejects.toThrow(BadRequestException);
    expect(prisma.$transaction).not.toHaveBeenCalled();
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
  });
});
