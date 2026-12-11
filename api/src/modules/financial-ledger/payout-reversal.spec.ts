import { BadRequestException, ConflictException } from '@nestjs/common';
import {
  CreatorEarningReservationStatus,
  CreatorWithdrawalStatus,
  PayoutAttemptStatus,
} from '@prisma/client';
import { PayoutOperationsService } from './payout-operations.service';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;

describe('PayoutOperationsService.recordPayoutReversal', () => {
  const paidAttempt = {
    id: 'attempt-1',
    status: PayoutAttemptStatus.SUCCEEDED,
    providerCode: 'bachs',
    providerTransferRef: 'pay_1',
    completedAt: new Date('2026-12-11T10:00:00.000Z'),
  };

  const paidWithdrawal = (overrides: Record<string, unknown> = {}) => ({
    id: 'wd-1',
    creatorId: 'creator-1',
    reservationId: 'res-1',
    status: CreatorWithdrawalStatus.PAID,
    currency: 'GHS',
    fiatAmountMinor: 12345n,
    failureCode: null,
    attempts: [{ ...paidAttempt }],
    ...overrides,
  });

  function harness(
    input: {
      withdrawal?: Record<string, unknown> | null;
      reservation?: {
        id: string;
        status: CreatorEarningReservationStatus;
        amount: number;
      } | null;
      attemptAfterLock?: Record<string, unknown> | null;
      priorReversal?: {
        actorId: string;
        metadata: Record<string, unknown>;
      } | null;
    } = {},
  ) {
    const updates: Record<string, unknown[]> = {};
    const record = (key: string, value: unknown) => {
      updates[key] = [...(updates[key] ?? []), value];
    };
    const tx = {
      $queryRaw: jest.fn().mockResolvedValue([]),
      creatorWithdrawal: {
        findUnique: jest
          .fn()
          .mockResolvedValue(
            input.withdrawal === undefined
              ? paidWithdrawal()
              : input.withdrawal,
          ),
        update: jest.fn(({ data }) => record('withdrawal', data)),
      },
      payoutAttempt: {
        findUnique: jest
          .fn()
          .mockResolvedValue(
            input.attemptAfterLock === undefined
              ? { ...paidAttempt }
              : input.attemptAfterLock,
          ),
        update: jest.fn(({ data }) => record('attempt', data)),
      },
      creatorEarningReservation: {
        findUnique: jest.fn().mockResolvedValue(
          input.reservation === undefined
            ? {
                id: 'res-1',
                status: CreatorEarningReservationStatus.SETTLED,
                amount: 100,
              }
            : input.reservation,
        ),
        update: jest.fn(({ data }) => record('reservation', data)),
      },
      financialAuditEvent: {
        findFirst: jest.fn().mockResolvedValue(input.priorReversal ?? null),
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

  const reverse = (service: PayoutOperationsService, requestId = 'request-1') =>
    service.recordPayoutReversal({
      withdrawalId: 'wd-1',
      actorId: 'admin-1',
      requestId,
      reasonCode: 'FUNDS_RETURNED_TO_TREASURY',
      note: 'Treasury statement 2026-12-11',
    });

  it('reverses a paid payout and releases the settled earnings', async () => {
    const { service, tx, delivery, updates } = harness();

    const outcome = await reverse(service);

    expect(outcome).toEqual({
      status: 'REVERSED',
      withdrawalId: 'wd-1',
      creatorId: 'creator-1',
    });
    expect(updates['attempt']).toEqual([
      partial({
        status: PayoutAttemptStatus.FAILED,
        providerErrorCode: 'OPERATOR_REVERSED',
      }),
    ]);
    expect(updates['withdrawal']).toEqual([
      partial({
        status: CreatorWithdrawalStatus.REVERSED,
        failureCode: 'OPERATOR_REVERSED',
        completedAt: expect.any(Date),
      }),
    ]);
    expect(updates['reservation']).toEqual([
      partial({ status: CreatorEarningReservationStatus.RELEASED }),
    ]);
    const reservationUpdate = (
      updates['reservation'] as Array<Record<string, unknown>>
    )[0];
    expect(Object.keys(reservationUpdate)).toEqual(['status']);
    const auditEvents = updates['audit'] as Array<Record<string, unknown>>;
    expect(auditEvents.map((event) => event['eventType'])).toEqual([
      'CREATOR_PAYOUT_REVERSED',
      'CREATOR_EARNINGS_RESERVATION_RELEASED',
    ]);
    expect(tx.creatorEarningReservation.update).toHaveBeenCalledWith(
      partial({ where: partial({ id: 'res-1' }) }),
    );
    expect(delivery.tell).toHaveBeenCalledWith(
      'creator-1',
      partial({ kind: 'withdrawal' }),
    );
  });

  it('refuses a withdrawal that was never paid', async () => {
    const { service, updates } = harness({
      withdrawal: paidWithdrawal({
        status: CreatorWithdrawalStatus.PROCESSING,
      }),
    });

    await expect(reverse(service)).rejects.toBeInstanceOf(ConflictException);
    expect(updates['withdrawal']).toBeUndefined();
    expect(updates['reservation']).toBeUndefined();
  });

  it('refuses a withdrawal that is already reversed', async () => {
    const { service, updates } = harness({
      withdrawal: paidWithdrawal({ status: CreatorWithdrawalStatus.REVERSED }),
    });

    await expect(reverse(service)).rejects.toBeInstanceOf(ConflictException);
    expect(updates['withdrawal']).toBeUndefined();
  });

  it('replays the same request without touching state again', async () => {
    const { service, delivery, updates } = harness({
      priorReversal: {
        actorId: 'admin-1',
        metadata: { reasonCode: 'FUNDS_RETURNED_TO_TREASURY' },
      },
    });

    const outcome = await reverse(service);

    expect(outcome).toEqual({ status: 'DUPLICATE', withdrawalId: 'wd-1' });
    expect(updates['withdrawal']).toBeUndefined();
    expect(delivery.tell).not.toHaveBeenCalled();
  });

  it('refuses the same request replayed with different details', async () => {
    const { service, updates } = harness({
      priorReversal: {
        actorId: 'admin-2',
        metadata: { reasonCode: 'FUNDS_RETURNED_TO_TREASURY' },
      },
    });

    await expect(reverse(service)).rejects.toBeInstanceOf(ConflictException);
    expect(updates['withdrawal']).toBeUndefined();
  });

  it('refuses to release a reservation that is not settled', async () => {
    const { service, updates } = harness({
      reservation: {
        id: 'res-1',
        status: CreatorEarningReservationStatus.ACTIVE,
        amount: 100,
      },
    });

    await expect(reverse(service)).rejects.toBeInstanceOf(ConflictException);
    expect(updates['reservation']).toBeUndefined();
    expect(updates['withdrawal']).toBeUndefined();
  });

  it('refuses a paid withdrawal without a succeeded attempt', async () => {
    const { service, updates } = harness({
      withdrawal: paidWithdrawal({ attempts: [] }),
    });

    await expect(reverse(service)).rejects.toBeInstanceOf(ConflictException);
    expect(updates['reservation']).toBeUndefined();
  });

  it('refuses when the attempt is no longer succeeded under the lock', async () => {
    const { service, updates } = harness({
      attemptAfterLock: { ...paidAttempt, status: PayoutAttemptStatus.FAILED },
    });

    await expect(reverse(service)).rejects.toBeInstanceOf(ConflictException);
    expect(updates['withdrawal']).toBeUndefined();
  });

  it('refuses an unknown reason code or an over-long note', async () => {
    const { service } = harness();

    await expect(
      service.recordPayoutReversal({
        withdrawalId: 'wd-1',
        actorId: 'admin-1',
        requestId: 'request-1',
        reasonCode: 'SOMETHING_ELSE' as never,
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    await expect(
      service.recordPayoutReversal({
        withdrawalId: 'wd-1',
        actorId: 'admin-1',
        requestId: 'request-1',
        reasonCode: 'OTHER',
        note: 'x'.repeat(501),
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
  });
});
