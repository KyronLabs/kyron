import { ConflictException, NotFoundException } from '@nestjs/common';
import {
  CreatorEarningReservationStatus,
  CreatorWithdrawalStatus,
  PayoutAttemptStatus,
} from '@prisma/client';
import { PayoutOperationsService } from './payout-operations.service';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;

describe('PayoutOperationsService.failNeverSubmittedPayoutAttempt', () => {
  const createdAttempt = (
    overrides: {
      withdrawal?: Record<string, unknown>;
    } & Record<string, unknown> = {},
  ) => ({
    id: 'attempt-1',
    status: PayoutAttemptStatus.CREATED,
    providerCode: 'bachs',
    idempotencyKey: 'payout:wd-1',
    providerTransferRef: null,
    withdrawalId: 'wd-1',
    withdrawal: {
      id: 'wd-1',
      creatorId: 'creator-1',
      reservationId: 'res-1',
      status: CreatorWithdrawalStatus.PROCESSING,
      currency: 'GHS',
      fiatAmountMinor: 12345n,
      submissionFencedAt: new Date('2026-12-17T09:00:00.000Z'),
      ...(overrides.withdrawal ?? {}),
    },
    ...overrides,
  });

  function harness(
    input: {
      attempt?: Record<string, unknown> | null;
      reservation?: {
        id: string;
        status: CreatorEarningReservationStatus;
        amount: number;
      } | null;
      priorAbandonment?: { actorId: string } | null;
    } = {},
  ) {
    const updates: Record<string, unknown[]> = {};
    const record = (key: string, value: unknown) => {
      updates[key] = [...(updates[key] ?? []), value];
    };
    const tx = {
      $queryRaw: jest.fn().mockResolvedValue([]),
      payoutAttempt: {
        findUnique: jest
          .fn()
          .mockResolvedValue(
            input.attempt === undefined ? createdAttempt() : input.attempt,
          ),
        update: jest.fn(({ data }) => record('attempt', data)),
      },
      creatorWithdrawal: {
        update: jest.fn(({ data }) => record('withdrawal', data)),
      },
      creatorEarningReservation: {
        findUnique: jest.fn().mockResolvedValue(
          input.reservation === undefined
            ? {
                id: 'res-1',
                status: CreatorEarningReservationStatus.ACTIVE,
                amount: 100,
              }
            : input.reservation,
        ),
        update: jest.fn(({ data }) => record('reservation', data)),
      },
      financialAuditEvent: {
        findFirst: jest.fn().mockResolvedValue(input.priorAbandonment ?? null),
        create: jest.fn(({ data }) => record('audit', data)),
      },
    };
    const delivery = { tell: jest.fn() };
    const service = new PayoutOperationsService(
      {
        $transaction: jest.fn((cb: (client: typeof tx) => unknown) => cb(tx)),
      } as never,
      {} as never,
      delivery as never,
    );
    return { service, tx, delivery, updates };
  }

  const fail = (service: PayoutOperationsService, requestId = 'request-1') =>
    service.failNeverSubmittedPayoutAttempt({
      payoutAttemptId: 'attempt-1',
      actorId: 'admin-1',
      requestId,
    });

  it('fails a never-submitted created attempt and releases its reservation', async () => {
    const { service, delivery, updates } = harness();

    await expect(fail(service)).resolves.toEqual({
      status: 'FAILED',
      payoutAttemptId: 'attempt-1',
      withdrawalId: 'wd-1',
      creatorId: 'creator-1',
    });

    expect(updates['attempt']).toEqual([
      partial({
        status: PayoutAttemptStatus.FAILED,
        providerErrorCode: 'OPERATOR_CONFIRMED_NEVER_SUBMITTED',
      }),
    ]);
    expect(updates['withdrawal']).toEqual([
      partial({
        status: CreatorWithdrawalStatus.FAILED,
        failureCode: 'OPERATOR_CONFIRMED_NEVER_SUBMITTED',
      }),
    ]);
    expect(updates['reservation']).toEqual([
      partial({ status: CreatorEarningReservationStatus.RELEASED }),
    ]);
    expect(updates['audit']).toHaveLength(2);
    expect(updates['audit']).toEqual(
      expect.arrayContaining([
        partial({
          eventType: 'CREATOR_PAYOUT_FAILED_NEVER_SUBMITTED',
          subjectType: 'PAYOUT_ATTEMPT',
          subjectId: 'attempt-1',
          requestId: 'request-1',
        }),
        partial({
          eventType: 'CREATOR_EARNINGS_RESERVATION_RELEASED',
          subjectType: 'CREATOR_EARNING_RESERVATION',
          subjectId: 'res-1',
        }),
      ]),
    );
    expect(delivery.tell).toHaveBeenCalledWith('creator-1', {
      type: 'notification.new',
      kind: 'withdrawal',
      withdrawalId: 'wd-1',
    });
  });

  it('refuses an attempt that already carries a provider transfer reference', async () => {
    const { service, updates } = harness({
      attempt: createdAttempt({
        status: PayoutAttemptStatus.UNKNOWN,
        providerTransferRef: 'pay_1',
      }),
    });

    await expect(fail(service)).rejects.toBeInstanceOf(ConflictException);

    expect(updates['attempt']).toBeUndefined();
    expect(updates['reservation']).toBeUndefined();
  });

  it('refuses an attempt that is no longer created', async () => {
    const { service, updates } = harness({
      attempt: createdAttempt({ status: PayoutAttemptStatus.SUBMITTED }),
    });

    await expect(fail(service)).rejects.toBeInstanceOf(ConflictException);

    expect(updates['reservation']).toBeUndefined();
  });

  it('refuses a withdrawal that is not awaiting reconciliation', async () => {
    const { service, updates } = harness({
      attempt: createdAttempt({
        withdrawal: { status: CreatorWithdrawalStatus.APPROVED },
      }),
    });

    await expect(fail(service)).rejects.toBeInstanceOf(ConflictException);

    expect(updates['reservation']).toBeUndefined();
  });

  it('refuses an unfenced withdrawal so a delayed worker cannot pay out after the release', async () => {
    const { service, updates } = harness({
      attempt: createdAttempt({
        withdrawal: {
          id: 'wd-1',
          creatorId: 'creator-1',
          reservationId: 'res-1',
          status: CreatorWithdrawalStatus.PROCESSING,
          currency: 'GHS',
          fiatAmountMinor: 12345n,
          submissionFencedAt: null,
        },
      }),
    });

    await expect(fail(service)).rejects.toThrow(
      'Fence the withdrawal against payout submission',
    );

    expect(updates['reservation']).toBeUndefined();
  });

  it('refuses to release a reservation that is no longer active', async () => {
    const { service, updates } = harness({
      reservation: {
        id: 'res-1',
        status: CreatorEarningReservationStatus.RELEASED,
        amount: 100,
      },
    });

    await expect(fail(service)).rejects.toBeInstanceOf(ConflictException);

    expect(updates['attempt']).toBeUndefined();
  });

  it('returns a duplicate for a repeated request id without new writes', async () => {
    const { service, updates } = harness({
      priorAbandonment: { actorId: 'admin-1' },
    });

    await expect(fail(service)).resolves.toEqual({
      status: 'DUPLICATE',
      payoutAttemptId: 'attempt-1',
      withdrawalId: 'wd-1',
    });

    expect(updates['attempt']).toBeUndefined();
    expect(updates['withdrawal']).toBeUndefined();
    expect(updates['reservation']).toBeUndefined();
  });

  it('refuses a duplicate request id from a different actor', async () => {
    const { service, updates } = harness({
      priorAbandonment: { actorId: 'admin-2' },
    });

    await expect(fail(service)).rejects.toBeInstanceOf(ConflictException);

    expect(updates['attempt']).toBeUndefined();
  });

  it('fails when the payout attempt does not exist', async () => {
    const { service } = harness({ attempt: null });

    await expect(fail(service)).rejects.toBeInstanceOf(NotFoundException);
  });
});

describe('PayoutOperationsService.fenceWithdrawalSubmission', () => {
  function fenceHarness(
    input: {
      withdrawal?: Record<string, unknown> | null;
      priorFence?: { actorId: string } | null;
    } = {},
  ) {
    const tx = {
      $queryRaw: jest.fn().mockResolvedValue([]),
      creatorWithdrawal: {
        findUnique: jest.fn().mockResolvedValue(
          input.withdrawal === undefined
            ? {
                id: 'wd-1',
                status: CreatorWithdrawalStatus.PROCESSING,
                submissionFencedAt: null,
              }
            : input.withdrawal,
        ),
        update: jest.fn(),
      },
      financialAuditEvent: {
        findFirst: jest.fn().mockResolvedValue(input.priorFence ?? null),
        create: jest.fn(),
      },
    };
    const service = new PayoutOperationsService(
      {
        $transaction: jest.fn((cb: (client: typeof tx) => unknown) => cb(tx)),
      } as never,
      {} as never,
    );
    return { service, tx };
  }

  const fence = (service: PayoutOperationsService, requestId = 'request-1') =>
    service.fenceWithdrawalSubmission({
      withdrawalId: 'wd-1',
      actorId: 'admin-1',
      requestId,
    });

  it('fences a processing withdrawal with an audit event', async () => {
    const { service, tx } = fenceHarness();

    await expect(fence(service)).resolves.toEqual({
      status: 'FENCED',
      withdrawalId: 'wd-1',
    });

    expect(tx.creatorWithdrawal.update).toHaveBeenCalledWith(
      partial({
        where: { id: 'wd-1' },
        data: partial({ submissionFencedAt: expect.any(Date) }),
      }),
    );
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith(
      partial({
        data: partial({
          eventType: 'CREATOR_PAYOUT_SUBMISSION_FENCED',
          subjectType: 'CREATOR_WITHDRAWAL',
          subjectId: 'wd-1',
          requestId: 'request-1',
        }),
      }),
    );
  });

  it('fences an approved withdrawal that has not been submitted yet', async () => {
    const { service, tx } = fenceHarness({
      withdrawal: {
        id: 'wd-1',
        status: CreatorWithdrawalStatus.APPROVED,
        submissionFencedAt: null,
      },
    });

    await expect(fence(service)).resolves.toMatchObject({ status: 'FENCED' });
    expect(tx.creatorWithdrawal.update).toHaveBeenCalled();
  });

  it('returns a duplicate for a repeated request id', async () => {
    const { service, tx } = fenceHarness({
      priorFence: { actorId: 'admin-1' },
    });

    await expect(fence(service)).resolves.toEqual({
      status: 'DUPLICATE',
      withdrawalId: 'wd-1',
    });
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
  });

  it('refuses a duplicate request id from a different actor', async () => {
    const { service } = fenceHarness({
      priorFence: { actorId: 'admin-2' },
    });

    await expect(fence(service)).rejects.toBeInstanceOf(ConflictException);
  });

  it('refuses a withdrawal that is already fenced', async () => {
    const { service, tx } = fenceHarness({
      withdrawal: {
        id: 'wd-1',
        status: CreatorWithdrawalStatus.PROCESSING,
        submissionFencedAt: new Date('2026-12-17T08:00:00.000Z'),
      },
    });

    await expect(fence(service)).rejects.toBeInstanceOf(ConflictException);
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
  });

  it('refuses a withdrawal that is neither approved nor processing', async () => {
    const { service, tx } = fenceHarness({
      withdrawal: {
        id: 'wd-1',
        status: CreatorWithdrawalStatus.REQUESTED,
        submissionFencedAt: null,
      },
    });

    await expect(fence(service)).rejects.toBeInstanceOf(ConflictException);
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
  });

  it('fails when the withdrawal does not exist', async () => {
    const { service } = fenceHarness({ withdrawal: null });

    await expect(fence(service)).rejects.toBeInstanceOf(NotFoundException);
  });
});
