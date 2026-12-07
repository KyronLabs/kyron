import { ConflictException } from '@nestjs/common';
import { CreatorWithdrawalStatus, PayoutAttemptStatus } from '@prisma/client';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';

const withdrawalId = '33333333-3333-4333-8333-333333333333';
const reservationId = '44444444-4444-4444-8444-444444444444';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;
const anyDate = (): unknown => expect.any(Date) as unknown;

const buildWithdrawal = (
  overrides: Record<string, unknown> = {},
): Record<string, unknown> => ({
  id: withdrawalId,
  creatorId: 'creator-1',
  reservationId,
  status: CreatorWithdrawalStatus.APPROVED,
  failureCode: null,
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
    payoutAttempt: {
      findFirst: jest.fn().mockResolvedValue(null),
    },
    creatorEarningReservation: {
      findUnique: jest.fn().mockResolvedValue({
        id: reservationId,
        status: 'ACTIVE',
        amount: 100,
      }),
      update: jest.fn(),
    },
    financialAuditEvent: {
      create: jest.fn().mockResolvedValue({}),
    },
  };
  const prisma = {
    $transaction: jest.fn((callback: (transaction: typeof tx) => unknown) =>
      callback(tx),
    ),
  };
  const service = new CreatorWithdrawalsService(
    prisma as never,
    {} as never,
    {} as never,
    {} as never,
  );
  return { service, tx };
};

describe('CreatorWithdrawalsService operator cancellation', () => {
  it('fails the withdrawal, releases the reservation and audits both', async () => {
    const { service, tx } = createHarness(buildWithdrawal());

    const cancelled = await service.cancelByOperator(
      withdrawalId,
      'operator-1',
      'withdrawal-cancel-01',
    );

    expect(tx.creatorWithdrawal.update).toHaveBeenCalledWith({
      where: { id: withdrawalId },
      data: partial({
        status: CreatorWithdrawalStatus.FAILED,
        failureCode: 'OPERATOR_CANCELLED',
        completedAt: anyDate(),
      }),
    });
    expect(tx.creatorEarningReservation.update).toHaveBeenCalledWith({
      where: { id: reservationId },
      data: partial({
        status: 'RELEASED',
        finalizedAt: anyDate(),
      }),
    });
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith({
      data: partial({
        actorId: 'operator-1',
        eventType: 'CREATOR_WITHDRAWAL_CANCELLED',
        subjectId: withdrawalId,
        requestId: 'withdrawal-cancel-01',
        metadata: partial({ priorStatus: CreatorWithdrawalStatus.APPROVED }),
      }),
    });
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith({
      data: partial({
        eventType: 'CREATOR_EARNINGS_RESERVATION_RELEASED',
        subjectId: reservationId,
        metadata: partial({
          amount: 100,
          reason: 'OPERATOR_CANCELLED',
        }),
      }),
    });
    expect(cancelled.failureCode).toBe('OPERATOR_CANCELLED');
  });

  it('refuses to cancel while a payout attempt is unresolved', async () => {
    const { service, tx } = createHarness(buildWithdrawal());
    tx.payoutAttempt.findFirst.mockResolvedValue({
      id: 'attempt-1',
      status: PayoutAttemptStatus.SUBMITTED,
    });

    await expect(
      service.cancelByOperator(withdrawalId, 'operator-1', 'cancel-02'),
    ).rejects.toThrow(ConflictException);
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
  });

  it('refuses to cancel an already finalized withdrawal', async () => {
    const { service, tx } = createHarness(
      buildWithdrawal({ status: CreatorWithdrawalStatus.PAID }),
    );

    await expect(
      service.cancelByOperator(withdrawalId, 'operator-1', 'cancel-03'),
    ).rejects.toThrow(ConflictException);
    expect(tx.creatorEarningReservation.update).not.toHaveBeenCalled();
  });

  it('is idempotent for an already cancelled withdrawal', async () => {
    const { service, tx } = createHarness(
      buildWithdrawal({
        status: CreatorWithdrawalStatus.FAILED,
        failureCode: 'OPERATOR_CANCELLED',
      }),
    );

    const cancelled = await service.cancelByOperator(
      withdrawalId,
      'operator-1',
      'cancel-04',
    );

    expect(cancelled.failureCode).toBe('OPERATOR_CANCELLED');
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
    expect(tx.creatorEarningReservation.update).not.toHaveBeenCalled();
  });
});
