import { BadRequestException } from '@nestjs/common';
import { CreatorWithdrawalStatus } from '@prisma/client';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';

const createHarness = () => {
  const prisma = {
    creatorWithdrawal: {
      findMany: jest.fn().mockResolvedValue([
        {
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
        },
      ]),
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
  return { service, prisma };
};

describe('CreatorWithdrawalsService operator queue', () => {
  it('defaults to the open statuses, newest first, and stringifies fiat', async () => {
    const { service, prisma } = createHarness();

    const rows = await service.listForOperators({ actorId: 'operator-1' });

    const call = prisma.creatorWithdrawal.findMany.mock.calls[0][0];
    expect(call.where.status.in).toEqual([
      CreatorWithdrawalStatus.REQUESTED,
      CreatorWithdrawalStatus.UNDER_REVIEW,
      CreatorWithdrawalStatus.APPROVED,
      CreatorWithdrawalStatus.PROCESSING,
    ]);
    expect(call.orderBy).toEqual({ requestedAt: 'desc' });
    expect(call.take).toBe(100);
    expect(call.select.riskCodes).toBe(true);
    expect(call.select.destination.select.accountLast4).toBe(true);
    expect(rows[0].fiatAmountMinor).toBe('850');
    expect(prisma.financialAuditEvent.create).toHaveBeenCalledWith({
      data: expect.objectContaining({
        eventType: 'CREATOR_WITHDRAWAL_QUEUE_VIEWED',
        metadata: expect.objectContaining({
          status: 'OPEN',
          flaggedOnly: false,
          returned: 1,
        }),
      }),
    });
  });

  it('filters by status and flagged withdrawals', async () => {
    const { service, prisma } = createHarness();

    await service.listForOperators({
      actorId: 'operator-1',
      status: 'UNDER_REVIEW',
      flagged: true,
      limit: 25,
    });

    const call = prisma.creatorWithdrawal.findMany.mock.calls[0][0];
    expect(call.where.status.in).toEqual([
      CreatorWithdrawalStatus.UNDER_REVIEW,
    ]);
    expect(call.where.riskCodes).toEqual({ not: null });
    expect(call.take).toBe(25);
  });

  it('rejects an unknown status and an out-of-range limit', async () => {
    const { service } = createHarness();

    await expect(
      service.listForOperators({ actorId: 'operator-1', status: 'NOPE' }),
    ).rejects.toThrow(BadRequestException);
    await expect(
      service.listForOperators({ actorId: 'operator-1', limit: 501 }),
    ).rejects.toThrow(BadRequestException);
  });
});
