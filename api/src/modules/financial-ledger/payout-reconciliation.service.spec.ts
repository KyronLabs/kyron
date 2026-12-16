import { ConflictException, ServiceUnavailableException } from '@nestjs/common';
import {
  CreatorEarningReservationStatus,
  CreatorWithdrawalStatus,
  PayoutAttemptStatus,
  PayoutProviderEventOutcome,
} from '@prisma/client';
import { RecordingDelivery } from '../push/delivery.test-double';
import {
  DisabledPayoutWebhookProvider,
  PayoutReconciliationService,
  PayoutWebhookProvider,
} from './payout-reconciliation.service';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;

describe('payout webhook provider boundary', () => {
  it('fails closed when no provider verifier is configured', async () => {
    const provider = new DisabledPayoutWebhookProvider();
    expect(provider.isConfigured()).toBe(false);
    await expect(
      provider.verifyAndParse(new Uint8Array([1]), {}),
    ).rejects.toBeInstanceOf(ServiceUnavailableException);
  });

  it('passes the original raw bytes to the provider-specific verifier', async () => {
    class TestProvider extends PayoutWebhookProvider {
      readonly providerCode = 'test-provider';

      isConfigured(): boolean {
        return true;
      }

      verifyAndParse(
        rawBody: Uint8Array,
        headers: Record<string, string | string[] | undefined>,
      ) {
        void headers;
        expect(Array.from(rawBody)).toEqual([1, 2, 3]);
        return Promise.resolve({
          providerEventId: 'evt_123',
          eventType: 'transfer.completed',
          outcome: 'SUCCEEDED' as never,
          providerTransferRef: 'tr_123',
          amountMinor: 1000n,
          currency: 'GHS',
          occurredAt: new Date('2026-11-22T00:00:00.000Z'),
        });
      }
    }

    const event = await new TestProvider().verifyAndParse(
      new Uint8Array([1, 2, 3]),
      {},
    );
    expect(event.providerEventId).toBe('evt_123');
    expect(event.amountMinor).toBe(1000n);
  });
});

describe('payout webhook ingest validation', () => {
  const buildService = (
    normalized: Record<string, unknown>,
    prismaOverride?: Record<string, unknown>,
  ) => {
    class StubProvider extends PayoutWebhookProvider {
      readonly providerCode = 'test-provider';

      isConfigured(): boolean {
        return true;
      }

      verifyAndParse() {
        return Promise.resolve(normalized as never);
      }
    }
    const prisma = {
      payoutProviderEvent: {
        create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
          Promise.resolve({ id: 'event-1', ...data }),
        ),
        findUnique: jest.fn().mockResolvedValue(null),
        findFirst: jest.fn().mockResolvedValue(null),
      },
      ...(prismaOverride ?? {}),
    };
    const service = new PayoutReconciliationService(
      prisma as never,
      new StubProvider(),
    );
    return { service, prisma };
  };

  const pendingBase = {
    providerEventId: 'evt_dest_1',
    eventType: 'payout_destination.approved',
    outcome: PayoutProviderEventOutcome.PENDING,
    occurredAt: new Date('2026-12-14T01:43:29Z'),
  };

  it('keeps a pending event that names no amount or reference', async () => {
    const { service, prisma } = buildService(pendingBase);

    await expect(
      service.ingest('test-provider', new Uint8Array([1, 2, 3]), {}),
    ).resolves.toMatchObject({ status: 'RECEIVED' });

    expect(prisma.payoutProviderEvent.create).toHaveBeenCalledWith({
      data: partial({ amountMinor: null, currency: null }),
      select: { id: true },
    });
  });

  it('refuses a terminal event that names no amount', async () => {
    const { service, prisma } = buildService({
      ...pendingBase,
      outcome: PayoutProviderEventOutcome.SUCCEEDED,
      providerTransferRef: 'tr_1',
      amountMinor: null,
      currency: 'USD',
    });

    await expect(
      service.ingest('test-provider', new Uint8Array([1, 2, 3]), {}),
    ).rejects.toBeInstanceOf(ConflictException);
    expect(prisma.payoutProviderEvent.create).not.toHaveBeenCalled();
  });

  it('refuses a pending event whose amount is malformed', async () => {
    const { service } = buildService({
      ...pendingBase,
      amountMinor: 0n,
      currency: 'USD',
    });

    await expect(
      service.ingest('test-provider', new Uint8Array([1, 2, 3]), {}),
    ).rejects.toBeInstanceOf(ConflictException);
  });
});

describe('payout terminal reconciliation locking', () => {
  const createHarness = ({
    reservationStatus = CreatorEarningReservationStatus.ACTIVE,
    attemptStatus = PayoutAttemptStatus.SUBMITTED,
    withdrawalStatus = CreatorWithdrawalStatus.PROCESSING,
    delivery,
  }: {
    reservationStatus?: CreatorEarningReservationStatus;
    attemptStatus?: PayoutAttemptStatus;
    withdrawalStatus?: CreatorWithdrawalStatus;
    delivery?: RecordingDelivery;
  } = {}) => {
    const event = {
      id: 'event-1',
      processedAt: null,
      outcome: PayoutProviderEventOutcome.SUCCEEDED,
      providerCode: 'test-provider',
      providerTransferRef: 'transfer-1',
      providerIdempotencyKey: 'payout:withdrawal-1',
      amountMinor: 1000n,
      currency: 'USD',
    };
    const withdrawal = {
      id: 'withdrawal-1',
      creatorId: 'creator-1',
      reservationId: 'reservation-1',
      fiatAmountMinor: 1000n,
      currency: 'USD',
      status: withdrawalStatus,
    };
    const attempt = {
      id: 'attempt-1',
      status: attemptStatus,
      providerCode: 'test-provider',
      providerTransferRef: 'transfer-1',
      idempotencyKey: 'payout:withdrawal-1',
      withdrawal,
    };
    const tx = {
      $queryRaw: jest.fn(),
      payoutProviderEvent: {
        findUnique: jest.fn().mockResolvedValue(event),
        update: jest.fn(),
      },
      payoutAttempt: {
        findFirst: jest.fn().mockResolvedValue(attempt),
        findUnique: jest.fn().mockResolvedValue(attempt),
        update: jest.fn(),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      creatorWithdrawal: {
        update: jest.fn(),
      },
      creatorEarningReservation: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'reservation-1',
          status: reservationStatus,
          amount: 100,
        }),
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
      payoutProviderEvent: {
        findUnique: jest.fn().mockResolvedValue(null),
      },
    };
    const service = new PayoutReconciliationService(
      prisma as never,
      new DisabledPayoutWebhookProvider(),
      delivery,
    );

    return { service, tx, event };
  };

  it('locks the payout attempt before locking and re-reading its reservation', async () => {
    const { service, tx, event } = createHarness();

    await expect(service.reconcile(event.id)).resolves.toEqual({
      status: 'PAID',
      withdrawalId: 'withdrawal-1',
      creatorId: 'creator-1',
    });

    expect(tx.$queryRaw).toHaveBeenCalledTimes(3);
    expect(
      tx.payoutAttempt.findUnique.mock.invocationCallOrder[0],
    ).toBeGreaterThan(tx.$queryRaw.mock.invocationCallOrder[1]);
    expect(tx.$queryRaw.mock.invocationCallOrder[2]).toBeGreaterThan(
      tx.payoutAttempt.findUnique.mock.invocationCallOrder[0],
    );
    expect(
      tx.creatorEarningReservation.findUnique.mock.invocationCallOrder[0],
    ).toBeGreaterThan(tx.$queryRaw.mock.invocationCallOrder[2]);
    expect(tx.creatorEarningReservation.update).toHaveBeenCalledWith(
      partial({
        where: { id: 'reservation-1' },
        data: partial({
          status: CreatorEarningReservationStatus.SETTLED,
        }),
      }),
    );
  });

  it('accepts an already-applied payout only when its reservation has the matching terminal state', async () => {
    const { service, tx, event } = createHarness({
      reservationStatus: CreatorEarningReservationStatus.SETTLED,
      attemptStatus: PayoutAttemptStatus.SUCCEEDED,
      withdrawalStatus: CreatorWithdrawalStatus.PAID,
    });

    await expect(service.reconcile(event.id)).resolves.toEqual({
      status: 'ALREADY_APPLIED',
      withdrawalId: 'withdrawal-1',
    });

    expect(tx.$queryRaw).toHaveBeenCalledTimes(3);
    expect(
      tx.creatorEarningReservation.findUnique.mock.invocationCallOrder[0],
    ).toBeGreaterThan(tx.$queryRaw.mock.invocationCallOrder[2]);
    expect(tx.creatorEarningReservation.update).not.toHaveBeenCalled();
    expect(tx.payoutProviderEvent.update).toHaveBeenCalledTimes(1);
  });

  it('does not consume an already-applied event when its reservation is inconsistent', async () => {
    const { service, tx, event } = createHarness({
      reservationStatus: CreatorEarningReservationStatus.ACTIVE,
      attemptStatus: PayoutAttemptStatus.SUCCEEDED,
      withdrawalStatus: CreatorWithdrawalStatus.PAID,
    });

    await expect(service.reconcile(event.id)).rejects.toBeInstanceOf(
      ConflictException,
    );

    expect(tx.payoutAttempt.update).not.toHaveBeenCalled();
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
    expect(tx.creatorEarningReservation.update).not.toHaveBeenCalled();
    expect(tx.payoutProviderEvent.update).not.toHaveBeenCalled();
  });

  it('tells the creator when a payout lands terminal', async () => {
    const delivery = new RecordingDelivery();
    const { service, event } = createHarness({ delivery });

    await expect(service.reconcile(event.id)).resolves.toMatchObject({
      status: 'PAID',
    });

    expect(delivery.told).toEqual([
      {
        userIds: ['creator-1'],
        event: {
          type: 'notification.new',
          kind: 'withdrawal',
          withdrawalId: 'withdrawal-1',
        },
      },
    ]);
  });

  it('leaves terminal provider evidence unresolved when the reservation is already finalized', async () => {
    const { service, tx, event } = createHarness({
      reservationStatus: CreatorEarningReservationStatus.RELEASED,
    });

    await expect(service.reconcile(event.id)).rejects.toBeInstanceOf(
      ConflictException,
    );

    expect(tx.payoutAttempt.update).not.toHaveBeenCalled();
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
    expect(tx.creatorEarningReservation.update).not.toHaveBeenCalled();
    expect(tx.payoutProviderEvent.update).not.toHaveBeenCalled();
  });
});

describe('lost submission response correlation', () => {
  const createHarness = ({
    attemptStatus = PayoutAttemptStatus.UNKNOWN,
    recordedTransferRef = null,
    eventTransferRef = 'transfer-1',
    eventOutcome = PayoutProviderEventOutcome.SUCCEEDED,
  }: {
    attemptStatus?: PayoutAttemptStatus;
    recordedTransferRef?: string | null;
    eventTransferRef?: string | null;
    eventOutcome?: PayoutProviderEventOutcome;
  } = {}) => {
    const event = {
      id: 'event-1',
      processedAt: null,
      outcome: eventOutcome,
      providerCode: 'test-provider',
      providerTransferRef: eventTransferRef,
      providerIdempotencyKey: 'payout:withdrawal-1',
      amountMinor: 1000n,
      currency: 'USD',
    };
    const withdrawal = {
      id: 'withdrawal-1',
      creatorId: 'creator-1',
      reservationId: 'reservation-1',
      fiatAmountMinor: 1000n,
      currency: 'USD',
      status: CreatorWithdrawalStatus.PROCESSING,
    };
    const attempt = {
      id: 'attempt-1',
      status: attemptStatus,
      providerCode: 'test-provider',
      providerTransferRef: recordedTransferRef,
      idempotencyKey: 'payout:withdrawal-1',
      withdrawal,
    };
    const tx = {
      $queryRaw: jest.fn(),
      payoutProviderEvent: {
        findUnique: jest.fn().mockResolvedValue(event),
        update: jest.fn(),
      },
      payoutAttempt: {
        findFirst: jest
          .fn()
          .mockResolvedValueOnce(
            eventTransferRef && recordedTransferRef === eventTransferRef
              ? attempt
              : null,
          )
          .mockResolvedValueOnce(attempt),
        findUnique: jest.fn().mockResolvedValue(attempt),
        update: jest.fn(),
        updateMany: jest.fn().mockImplementation(() => {
          attempt.providerTransferRef = eventTransferRef;
          return { count: 1 };
        }),
      },
      creatorWithdrawal: {
        update: jest.fn(),
      },
      creatorEarningReservation: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'reservation-1',
          status: CreatorEarningReservationStatus.ACTIVE,
          amount: 100,
        }),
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
      payoutProviderEvent: {
        findUnique: jest.fn().mockResolvedValue(null),
      },
    };
    const service = new PayoutReconciliationService(
      prisma as never,
      new DisabledPayoutWebhookProvider(),
    );

    return { service, tx, event, attempt };
  };

  it('correlates a lost submission response by its idempotency key and claims the missing transfer reference', async () => {
    const { service, tx } = createHarness({
      attemptStatus: PayoutAttemptStatus.UNKNOWN,
      recordedTransferRef: null,
    });

    await expect(service.reconcile('event-1')).resolves.toMatchObject({
      status: 'PAID',
      withdrawalId: 'withdrawal-1',
    });

    expect(tx.payoutAttempt.findFirst).toHaveBeenCalledTimes(2);
    expect(tx.payoutAttempt.findFirst).toHaveBeenNthCalledWith(
      1,
      partial({
        where: partial({ providerTransferRef: 'transfer-1' }),
      }),
    );
    expect(tx.payoutAttempt.findFirst).toHaveBeenNthCalledWith(
      2,
      partial({
        where: partial({ idempotencyKey: 'payout:withdrawal-1' }),
      }),
    );
    expect(tx.payoutAttempt.updateMany).toHaveBeenCalledWith(
      partial({
        where: { id: 'attempt-1', providerTransferRef: null },
        data: { providerTransferRef: 'transfer-1' },
      }),
    );
    expect(tx.payoutAttempt.update).toHaveBeenCalledWith(
      partial({
        where: { id: 'attempt-1' },
        data: partial({ status: PayoutAttemptStatus.SUCCEEDED }),
      }),
    );
  });

  it('recovers a CREATED attempt orphaned by a crash using the same evidence', async () => {
    const { service, tx } = createHarness({
      attemptStatus: PayoutAttemptStatus.CREATED,
      recordedTransferRef: null,
    });

    await expect(service.reconcile('event-1')).resolves.toMatchObject({
      status: 'PAID',
    });

    expect(tx.payoutAttempt.updateMany).toHaveBeenCalledWith(
      partial({
        where: { id: 'attempt-1', providerTransferRef: null },
      }),
    );
    expect(tx.creatorWithdrawal.update).toHaveBeenCalledWith(
      partial({
        where: { id: 'withdrawal-1' },
        data: partial({ status: CreatorWithdrawalStatus.PAID }),
      }),
    );
  });

  it('refuses to correlate when the recorded reference conflicts with the event', async () => {
    const { service, tx } = createHarness({
      attemptStatus: PayoutAttemptStatus.UNKNOWN,
      recordedTransferRef: 'transfer-other',
    });

    await expect(service.reconcile('event-1')).rejects.toBeInstanceOf(
      ConflictException,
    );

    expect(tx.payoutAttempt.update).not.toHaveBeenCalled();
    expect(tx.creatorWithdrawal.update).not.toHaveBeenCalled();
    expect(tx.payoutProviderEvent.update).not.toHaveBeenCalled();
  });

  it('leaves a CREATED attempt untouched when the provider evidence is not terminal', async () => {
    const { service, tx } = createHarness({
      attemptStatus: PayoutAttemptStatus.CREATED,
      recordedTransferRef: null,
      eventOutcome: PayoutProviderEventOutcome.PENDING,
    });

    await expect(service.reconcile('event-1')).resolves.toMatchObject({
      status: 'NON_TERMINAL',
    });

    expect(tx.payoutAttempt.updateMany).not.toHaveBeenCalled();
    expect(tx.payoutAttempt.update).not.toHaveBeenCalled();
  });
});
