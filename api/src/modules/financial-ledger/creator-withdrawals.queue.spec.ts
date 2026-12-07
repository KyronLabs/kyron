import { BadRequestException } from '@nestjs/common';
import { CreatorWithdrawalStatus } from '@prisma/client';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';

interface QueueQuery {
  where: {
    status: { in: CreatorWithdrawalStatus[] };
    riskCodes?: { not: null };
  };
  orderBy: { requestedAt: string };
  take: number;
  select: {
    riskCodes: boolean;
    destination: { select: { accountLast4: boolean } };
  };
}

const queueRow = {
  id: 'w-1',
  creatorId: 'creator-1',
  status: CreatorWithdrawalStatus.REQUESTED,
  riskCodes: 'NEW_PAYOUT_DESTINATION',
  autoApprovedAt: null,
  coinAmount: 100,
  currency: 'USD',
  fiatAmountMinor: 850n,
  requestedAt: new Date(),
  approvedAt: null,
  completedAt: null,
  failureCode: null,
  approvalRequestedById: null,
  approvedById: null,
  destination: {
    providerCode: 'sandbox',
    countryCode: 'US',
    currency: 'USD',
    accountLast4: null,
  },
  _count: { attempts: 0 },
};

describe('CreatorWithdrawalsService operator queue', () => {
  it('defaults to the open statuses, newest first, and stringifies fiat', async () => {
    let captured: QueueQuery | undefined;
    let auditCaptured: unknown;
    const prisma = {
      creatorWithdrawal: {
        findMany: jest.fn((args: unknown) => {
          captured = args as QueueQuery;
          return Promise.resolve([queueRow]);
        }),
      },
      financialAuditEvent: {
        create: jest.fn((args: unknown) => {
          auditCaptured = args;
          return Promise.resolve({});
        }),
      },
    };
    const service = new CreatorWithdrawalsService(
      prisma as never,
      {} as never,
      {} as never,
      {} as never,
    );

    const rows = await service.listForOperators({ actorId: 'operator-1' });

    const call = captured as QueueQuery;
    expect(call.where.status.in).toEqual([
      CreatorWithdrawalStatus.REQUESTED,
      CreatorWithdrawalStatus.UNDER_REVIEW,
      CreatorWithdrawalStatus.APPROVED,
      CreatorWithdrawalStatus.PROCESSING,
    ]);
    expect(call.where.riskCodes).toBeUndefined();
    expect(call.orderBy).toEqual({ requestedAt: 'desc' });
    expect(call.take).toBe(100);
    expect(call.select.riskCodes).toBe(true);
    expect(call.select.destination.select.accountLast4).toBe(true);
    expect(rows[0].fiatAmountMinor).toBe('850');
    const auditCall = auditCaptured as {
      data: {
        eventType: string;
        metadata: { status: string; flaggedOnly: boolean; returned: number };
      };
    };
    expect(auditCall.data.eventType).toBe('CREATOR_WITHDRAWAL_QUEUE_VIEWED');
    expect(auditCall.data.metadata).toEqual({
      status: 'OPEN',
      flaggedOnly: false,
      returned: 1,
    });
  });

  it('filters by status and flagged withdrawals', async () => {
    let captured: QueueQuery | undefined;
    const prisma = {
      creatorWithdrawal: {
        findMany: jest.fn((args: unknown) => {
          captured = args as QueueQuery;
          return Promise.resolve([]);
        }),
      },
      financialAuditEvent: {
        create: jest.fn().mockResolvedValue({}),
      },
    };
    const service = new CreatorWithdrawalsService(
      prisma as never,
      {} as never,
      {} as never,
      {} as never,
    );

    await service.listForOperators({
      actorId: 'operator-1',
      status: 'UNDER_REVIEW',
      flagged: true,
      limit: 25,
    });

    const call = captured as QueueQuery;
    expect(call.where.status.in).toEqual([
      CreatorWithdrawalStatus.UNDER_REVIEW,
    ]);
    expect(call.where.riskCodes).toEqual({ not: null });
    expect(call.take).toBe(25);
  });

  it('rejects an unknown status and an out-of-range limit', async () => {
    const prisma = {
      creatorWithdrawal: {
        findMany: jest.fn(() => Promise.resolve([])),
      },
      financialAuditEvent: {
        create: jest.fn().mockResolvedValue({}),
      },
    };
    const service = new CreatorWithdrawalsService(
      prisma as never,
      {} as never,
      {} as never,
      {} as never,
    );

    await expect(
      service.listForOperators({ actorId: 'operator-1', status: 'NOPE' }),
    ).rejects.toThrow(BadRequestException);
    await expect(
      service.listForOperators({ actorId: 'operator-1', limit: 501 }),
    ).rejects.toThrow(BadRequestException);
  });
});
