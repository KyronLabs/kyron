import { ConflictException } from '@nestjs/common';
import {
  CreatorConnectedAccountStatus,
  PayoutDestinationStatus,
  PayoutProviderEventOutcome,
} from '@prisma/client';

import { PayoutReconciliationService } from './payout-reconciliation.service';

type EventRow = Record<string, unknown> & {
  id: string;
  eventType: string;
  outcome: PayoutProviderEventOutcome;
  providerCode: string;
  providerAccountRef: string | null;
  providerDestinationRef: string | null;
  providerTransferRef: string | null;
  providerIdempotencyKey: string | null;
  currency: string | null;
  amountMinor: bigint | null;
  processedAt: Date | null;
};

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as Record<string, unknown>;

const buildHarness = (eventOverrides: Partial<EventRow> = {}) => {
  const account = {
    id: 'account-1',
    creatorId: 'creator-1',
    providerCode: 'bachs',
    providerAccountRef: 'acct_creator1',
    countryCode: 'GH',
    status: 'PENDING',
  };
  const event: EventRow = {
    id: 'event-1',
    eventType: 'payout_destination.approved',
    outcome: PayoutProviderEventOutcome.PENDING,
    providerCode: 'bachs',
    providerAccountRef: 'acct_creator1',
    providerDestinationRef: 'pd_creator1',
    providerTransferRef: null,
    providerIdempotencyKey: null,
    currency: 'GHS',
    amountMinor: null,
    processedAt: null,
    payloadHash: 'hash',
    providerOccurredAt: new Date(),
    receivedAt: new Date(),
    ...eventOverrides,
  };
  const tx = {
    $queryRaw: jest.fn(),
    payoutProviderEvent: {
      findUnique: jest.fn().mockResolvedValue(event),
      update: jest.fn(),
      updateMany: jest.fn().mockResolvedValue({ count: 1 }),
    },
    payoutDestination: {
      findUnique: jest.fn().mockResolvedValue(null),
      create: jest.fn(({ data }: { data: object }) =>
        Promise.resolve({ id: 'destination-1', ...data }),
      ),
      update: jest.fn(
        ({ where, data }: { where: { id: string }; data: object }) =>
          Promise.resolve({ id: where.id, ...data }),
      ),
    },
    payoutAttempt: {
      findFirst: jest.fn().mockResolvedValue(null),
      findUnique: jest.fn().mockResolvedValue(null),
    },
    creatorConnectedAccount: {
      update: jest.fn().mockResolvedValue({}),
    },
    financialAuditEvent: {
      create: jest.fn().mockResolvedValue({}),
    },
  };
  const prisma = {
    $transaction: jest.fn((callback: (transaction: typeof tx) => unknown) =>
      Promise.resolve(callback(tx)),
    ),
    payoutProviderEvent: {
      findUnique: jest.fn().mockResolvedValue(event),
    },
    creatorConnectedAccount: {
      findUnique: jest.fn().mockResolvedValue(account),
    },
  };
  const service = new PayoutReconciliationService(
    prisma as never,
    { providerCode: 'bachs' } as never,
  );
  return { service, prisma, tx, event, account };
};

describe('connect destination verdict reconciliation', () => {
  it('records an approved verdict as a usable destination bound to the account', async () => {
    const { service, prisma, tx } = buildHarness();
    await expect(service.reconcile('event-1')).resolves.toEqual({
      status: 'DESTINATION_VERDICT_RECORDED',
    });
    expect(tx.payoutDestination.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: partial({
          creatorId: 'creator-1',
          providerCode: 'bachs',
          providerRecipientRef: 'pd_creator1',
          countryCode: 'GH',
          currency: 'GHS',
          providerStatus: 'approved',
          providerUsable: true,
          connectedAccountId: 'account-1',
          status: PayoutDestinationStatus.ACTIVE,
        }),
      }),
    );
    expect(tx.creatorConnectedAccount.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: { status: CreatorConnectedAccountStatus.ACTIVE },
      }),
    );
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: partial({
          eventType: 'CREATOR_PAYOUT_DESTINATION_PROVIDER_APPROVED',
          actorId: 'creator-1',
        }),
      }),
    );
    expect(tx.payoutProviderEvent.updateMany).toHaveBeenCalledWith(
      partial({
        where: { id: 'event-1', processedAt: null },
        data: partial({
          processedAt: expect.any(Date),
          processingError: null,
        }),
      }),
    );
    expect(prisma.payoutProviderEvent.findUnique).toHaveBeenCalled();
  });

  it('records a rejected verdict with the account rejected and unusable', async () => {
    const { service, tx } = buildHarness({
      eventType: 'payout_destination.rejected',
    });
    await expect(service.reconcile('event-1')).resolves.toEqual({
      status: 'DESTINATION_VERDICT_RECORDED',
    });
    expect(tx.payoutDestination.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: partial({
          providerStatus: 'rejected',
          providerUsable: false,
        }),
      }),
    );
    expect(tx.creatorConnectedAccount.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: { status: CreatorConnectedAccountStatus.REJECTED },
      }),
    );
  });

  it('updates an already-recorded destination instead of duplicating it', async () => {
    const { service, tx } = buildHarness();
    tx.payoutDestination.findUnique.mockResolvedValue({
      id: 'destination-1',
      connectedAccountId: null,
      providerStatus: 'pending_review',
    });
    await service.reconcile('event-1');
    expect(tx.payoutDestination.create).not.toHaveBeenCalled();
    expect(tx.payoutDestination.update).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { id: 'destination-1' },
        data: partial({
          providerUsable: true,
          connectedAccountId: 'account-1',
        }),
      }),
    );
  });

  it('leaves a verdict naming an unknown account unprocessed', async () => {
    const { service, prisma, tx } = buildHarness();
    prisma.creatorConnectedAccount.findUnique.mockResolvedValue(null);
    await expect(service.reconcile('event-1')).resolves.toEqual({
      status: 'UNMATCHED',
    });
    expect(tx.payoutProviderEvent.updateMany).not.toHaveBeenCalled();
  });

  it('refuses a verdict event that names no parsable currency', async () => {
    const { service } = buildHarness({ currency: null });
    await expect(service.reconcile('event-1')).rejects.toBeInstanceOf(
      ConflictException,
    );
  });

  it('is idempotent on an already-processed verdict', async () => {
    const { service, tx } = buildHarness({ processedAt: new Date() });
    await expect(service.reconcile('event-1')).resolves.toEqual({
      status: 'DUPLICATE',
    });
    expect(tx.payoutDestination.create).not.toHaveBeenCalled();
    expect(tx.payoutProviderEvent.updateMany).not.toHaveBeenCalled();
  });

  it('lets platform destination events and terminal payouts fall through untouched', async () => {
    const { service, tx } = buildHarness({
      providerAccountRef: null,
    });
    await expect(service.reconcile('event-1')).resolves.toEqual({
      status: 'NON_TERMINAL',
    });
    expect(tx.payoutDestination.create).not.toHaveBeenCalled();
    expect(tx.payoutProviderEvent.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: partial({ processedAt: expect.any(Date) }),
      }),
    );
  });
});
