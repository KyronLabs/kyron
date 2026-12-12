import {
  CreatorWithdrawalStatus,
  PayoutAttemptStatus,
  PayoutProviderEventOutcome,
} from '@prisma/client';
import { createHash } from 'node:crypto';
import {
  BankPayoutProvider,
  type PayoutStatusLookup,
} from './creator-withdrawals.service';
import { ScheduledPayoutReconciliationService } from './scheduled-payout-reconciliation.service';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;

const SUBMITTED_ATTEMPT = {
  id: 'attempt-1',
  providerCode: 'bachs',
  idempotencyKey: 'payout:0b7f8c1e-2a4d-4c6e-8f10-9a2b3c4d5e6f',
  providerTransferRef: 'pay_4Xr9dLc0mNv7Kq2B' as string | null,
  withdrawal: {
    id: 'withdrawal-1',
    fiatAmountMinor: 850n,
    currency: 'GHS',
  },
};

const found = (
  overrides: Partial<Extract<PayoutStatusLookup, { kind: 'FOUND' }>> = {},
): PayoutStatusLookup => ({
  kind: 'FOUND',
  providerTransferRef: 'pay_4Xr9dLc0mNv7Kq2B',
  status: 'completed',
  amountMinor: 850n,
  currency: 'GHS',
  failureReason: null,
  completedAt: new Date('2026-12-11T19:00:00.000Z'),
  ...overrides,
});

class StubBankProvider extends BankPayoutProvider {
  readonly providerCode = 'bachs';
  configured = true;
  statuses: Array<Promise<PayoutStatusLookup>> = [];

  isConfigured(): boolean {
    return this.configured;
  }

  submit(): Promise<{ accepted: boolean }> {
    return Promise.reject(new Error('not used here'));
  }

  fetchPayoutStatus(): Promise<PayoutStatusLookup> {
    const next = this.statuses.shift();
    return next ?? Promise.resolve({ kind: 'UNAVAILABLE' });
  }
}

const createHarness = ({
  attempts = [SUBMITTED_ATTEMPT],
  configured = true,
}: {
  attempts?: Array<Record<string, unknown>> | null;
  configured?: boolean;
} = {}) => {
  const createdEvents: Array<Record<string, unknown>> = [];
  const prisma = {
    payoutAttempt: {
      findMany: jest
        .fn()
        .mockImplementation(
          ({
            where,
            take,
          }: {
            where?: { id?: { gt?: string } };
            take?: number;
          }) =>
            Promise.resolve(
              (attempts ?? [])
                .filter((a) => !where?.id?.gt || String(a.id) > where.id.gt)
                .slice(0, take ?? attempts?.length ?? 0),
            ),
        ),
      updateMany: jest.fn().mockResolvedValue({ count: 1 }),
    },
    payoutProviderEvent: {
      create: jest
        .fn()
        .mockImplementation(({ data }: { data: Record<string, unknown> }) => {
          createdEvents.push(data);
          return Promise.resolve({ id: `event-${createdEvents.length}` });
        }),
      findUnique: jest.fn().mockResolvedValue(null),
    },
  };
  const reconciliation = {
    reconcile: jest.fn().mockResolvedValue({ status: 'PAID' }),
  };
  const bankProvider = new StubBankProvider();
  bankProvider.configured = configured;
  const service = new ScheduledPayoutReconciliationService(
    prisma as never,
    bankProvider,
    reconciliation as never,
  );
  return { service, prisma, reconciliation, bankProvider, createdEvents };
};

describe('scheduled payout reconciliation', () => {
  it('polls unresolved attempts of the active provider only', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(Promise.resolve({ kind: 'UNAVAILABLE' }));
    const counts = await h.service.runDue();
    expect(h.prisma.payoutAttempt.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: {
          providerCode: 'bachs',
          status: {
            in: [
              PayoutAttemptStatus.CREATED,
              PayoutAttemptStatus.SUBMITTED,
              PayoutAttemptStatus.UNKNOWN,
            ],
          },
          withdrawal: { status: CreatorWithdrawalStatus.PROCESSING },
        },
      }),
    );
    expect(counts).toEqual({
      polled: 0,
      settled: 0,
      failed: 0,
      notFound: 0,
      unavailable: 1,
    });
  });

  it('does nothing when the payout provider is not configured', async () => {
    const h = createHarness({ configured: false });
    const counts = await h.service.runDue();
    expect(h.prisma.payoutAttempt.findMany).not.toHaveBeenCalled();
    expect(counts.polled).toBe(0);
  });

  it('settles a completed payout through the webhook reconciliation path', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(Promise.resolve(found()));
    const counts = await h.service.runDue();
    expect(counts.settled).toBe(1);
    const data = h.createdEvents[0];
    expect(data.providerEventId).toBe('poll:pay_4Xr9dLc0mNv7Kq2B:completed');
    expect(data.eventType).toBe('payout.paid');
    expect(data.outcome).toBe(PayoutProviderEventOutcome.SUCCEEDED);
    expect(data.amountMinor).toBe(850n);
    expect(data.currency).toBe('GHS');
    expect(data.providerIdempotencyKey).toBe(
      'payout:0b7f8c1e-2a4d-4c6e-8f10-9a2b3c4d5e6f',
    );
    expect(data.payloadHash).toBe(
      createHash('sha256')
        .update(
          JSON.stringify({
            source: 'payout-status-poll',
            payoutId: 'pay_4Xr9dLc0mNv7Kq2B',
            status: 'completed',
            amountMinor: '850',
            currency: 'GHS',
          }),
        )
        .digest('hex'),
    );
    expect(h.reconciliation.reconcile).toHaveBeenCalledWith('event-1');
  });

  it('reconciles a provider-confirmed failure without releasing anything itself', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(
      Promise.resolve(
        found({ status: 'failed', failureReason: 'BANK_REJECTED' }),
      ),
    );
    h.reconciliation.reconcile.mockResolvedValue({ status: 'FAILED' });
    const counts = await h.service.runDue();
    expect(counts.failed).toBe(1);
    const data = h.createdEvents[0];
    expect(data.providerEventId).toBe('poll:pay_4Xr9dLc0mNv7Kq2B:failed');
    expect(data.eventType).toBe('payout.failed');
    expect(data.outcome).toBe(PayoutProviderEventOutcome.FAILED);
  });

  it('leaves in-flight payouts alone', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(
      Promise.resolve(found({ status: 'processing' })),
    );
    const counts = await h.service.runDue();
    expect(counts.polled).toBe(1);
    expect(h.createdEvents).toHaveLength(0);
    expect(h.reconciliation.reconcile).not.toHaveBeenCalled();
  });

  it('records a not-found payout as unresolved evidence and changes no state', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(Promise.resolve({ kind: 'NOT_FOUND' }));
    const counts = await h.service.runDue();
    expect(counts.notFound).toBe(1);
    expect(h.createdEvents).toHaveLength(0);
    expect(h.reconciliation.reconcile).not.toHaveBeenCalled();
  });

  it('reuses the recorded event when a payout was already polled', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(Promise.resolve(found()));
    h.prisma.payoutProviderEvent.create.mockRejectedValue(
      Object.assign(new Error('unique'), { code: 'P2002' }),
    );
    const data = {
      source: 'payout-status-poll',
      payoutId: 'pay_4Xr9dLc0mNv7Kq2B',
      status: 'completed',
      amountMinor: '850',
      currency: 'GHS',
    };
    h.prisma.payoutProviderEvent.findUnique.mockResolvedValue({
      id: 'event-existing',
      payloadHash: createHash('sha256')
        .update(JSON.stringify(data))
        .digest('hex'),
    });
    const counts = await h.service.runDue();
    expect(counts.settled).toBe(1);
    expect(h.reconciliation.reconcile).toHaveBeenCalledWith('event-existing');
  });

  it('stops at recorded evidence that contradicts the provider answer', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(Promise.resolve(found({ amountMinor: 999n })));
    h.prisma.payoutProviderEvent.create.mockRejectedValue(
      Object.assign(new Error('unique'), { code: 'P2002' }),
    );
    h.prisma.payoutProviderEvent.findUnique.mockResolvedValue({
      id: 'event-existing',
      payloadHash: 'a'.repeat(64),
    });
    const counts = await h.service.runDue();
    expect(counts.settled).toBe(0);
    expect(h.reconciliation.reconcile).not.toHaveBeenCalled();
  });

  it('leaves the attempt alone when poll evidence fails reconciliation', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(Promise.resolve(found()));
    h.reconciliation.reconcile.mockRejectedValue(
      new Error(
        'Payout webhook amount or currency does not match the withdrawal snapshot.',
      ),
    );
    const counts = await h.service.runDue();
    expect(counts.settled).toBe(0);
    expect(counts.polled).toBe(1);
  });

  it('counts a provider lookup that throws as unavailable', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(Promise.reject(new Error('timeout')));
    const counts = await h.service.runDue();
    expect(counts.unavailable).toBe(1);
    expect(h.createdEvents).toHaveLength(0);
  });

  it('records a recovered reference on an unknown attempt before reconciling', async () => {
    const h = createHarness({
      attempts: [{ ...SUBMITTED_ATTEMPT, providerTransferRef: null }],
    });
    h.bankProvider.statuses.push(Promise.resolve(found()));
    const counts = await h.service.runDue();
    expect(counts.settled).toBe(1);
    expect(h.prisma.payoutAttempt.updateMany).toHaveBeenCalledWith({
      where: {
        id: 'attempt-1',
        providerTransferRef: null,
        status: {
          in: [
            PayoutAttemptStatus.CREATED,
            PayoutAttemptStatus.SUBMITTED,
            PayoutAttemptStatus.UNKNOWN,
          ],
        },
      },
      data: { providerTransferRef: 'pay_4Xr9dLc0mNv7Kq2B' },
    });
    expect(h.reconciliation.reconcile).toHaveBeenCalledWith('event-1');
  });

  it('polls a CREATED attempt orphaned by a crash and settles it on provider evidence', async () => {
    const h = createHarness({
      attempts: [{ ...SUBMITTED_ATTEMPT, providerTransferRef: null }],
    });
    h.prisma.payoutAttempt.findMany.mockImplementation(
      ({ take }: { take?: number }) =>
        Promise.resolve(
          [{ ...SUBMITTED_ATTEMPT, providerTransferRef: null }].slice(
            0,
            take ?? 1,
          ),
        ),
    );
    h.bankProvider.statuses.push(Promise.resolve(found()));
    const counts = await h.service.runDue();
    expect(counts.settled).toBe(1);
    expect(h.prisma.payoutAttempt.updateMany).toHaveBeenCalledWith(
      partial({
        where: partial({ id: 'attempt-1' }),
        data: { providerTransferRef: 'pay_4Xr9dLc0mNv7Kq2B' },
      }),
    );
    expect(h.reconciliation.reconcile).toHaveBeenCalledWith('event-1');
  });

  it('leaves a never-submitted CREATED attempt untouched when the provider has no payout', async () => {
    const h = createHarness({
      attempts: [{ ...SUBMITTED_ATTEMPT, providerTransferRef: null }],
    });
    h.bankProvider.statuses.push(Promise.resolve({ kind: 'NOT_FOUND' }));
    const counts = await h.service.runDue();
    expect(counts.notFound).toBe(1);
    expect(h.prisma.payoutAttempt.updateMany).not.toHaveBeenCalled();
    expect(h.createdEvents).toHaveLength(0);
    expect(h.reconciliation.reconcile).not.toHaveBeenCalled();
  });

  it('does not correlate when the recovered reference cannot be recorded', async () => {
    const h = createHarness({
      attempts: [{ ...SUBMITTED_ATTEMPT, providerTransferRef: null }],
    });
    h.prisma.payoutAttempt.updateMany.mockResolvedValue({ count: 0 });
    h.bankProvider.statuses.push(Promise.resolve(found()));
    const counts = await h.service.runDue();
    expect(counts.settled).toBe(0);
    expect(h.createdEvents).toHaveLength(0);
    expect(h.reconciliation.reconcile).not.toHaveBeenCalled();
  });

  it('does not re-record a reference on an attempt that already has one', async () => {
    const h = createHarness();
    h.bankProvider.statuses.push(Promise.resolve(found()));
    await h.service.runDue();
    expect(h.prisma.payoutAttempt.updateMany).not.toHaveBeenCalled();
  });

  it('pages past the first batch and wraps around on the next run', async () => {
    const attempts = Array.from({ length: 60 }, (_, i) => ({
      ...SUBMITTED_ATTEMPT,
      id: `attempt-${String(i + 1).padStart(3, '0')}`,
    }));
    const h = createHarness({ attempts });
    const first = await h.service.runDue();
    expect(first.unavailable).toBe(60);
    expect(h.prisma.payoutAttempt.findMany).toHaveBeenCalledTimes(3);
    const allCalls = jest.mocked(h.prisma.payoutAttempt.findMany).mock
      .calls as Array<[{ where: { id?: { gt?: string } }; take?: number }]>;
    const secondPageCall = allCalls[1][0];
    expect(secondPageCall.where.id).toEqual({ gt: 'attempt-050' });
    const second = await h.service.runDue();
    expect(second.unavailable).toBe(60);
    const firstCallOfSecondRun = allCalls[3][0];
    expect(firstCallOfSecondRun.where.id).toBeUndefined();
  });
});
