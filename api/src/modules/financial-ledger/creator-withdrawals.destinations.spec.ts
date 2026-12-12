import { BadRequestException } from '@nestjs/common';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as Record<string, unknown>;

const buildHarness = () => {
  const tx = {
    payoutDestination: {
      create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ id: 'destination-1', ...data }),
      ),
    },
    financialAuditEvent: {
      create: jest.fn().mockResolvedValue({}),
    },
  };
  const prisma = {
    $transaction: jest.fn((callback: (transaction: typeof tx) => unknown) =>
      Promise.resolve(callback(tx)),
    ),
    payoutDestination: {
      findUnique: jest.fn().mockResolvedValue(null),
      update: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ id: 'destination-1', ...data }),
      ),
    },
  };
  const payoutProvider = {
    isConfigured: () => true,
    createRecipient: jest.fn().mockResolvedValue({
      providerRecipientRef: 'RCP_new_1',
      accountLast4: '0123',
    }),
    providerCode: 'bachs',
    fetchDestinationStatus: jest.fn().mockResolvedValue(null),
    fetchPayoutStatus: jest.fn(),
    submit: jest.fn(),
  };
  const service = new CreatorWithdrawalsService(
    prisma as never,
    { reserve: jest.fn() } as never,
    { isConfigured: () => true } as never,
    payoutProvider,
  );
  return { service, tx, prisma, payoutProvider };
};

const baseInput = {
  creatorId: 'creator-1',
  actorId: 'staff-1',
  requestId: 'dst-request-1',
  providerCode: 'bachs',
  countryCode: 'GH',
  currency: 'GHS',
};

describe('payout destination capture', () => {
  it('creates the provider recipient from verified account details', async () => {
    const { service, tx, payoutProvider } = buildHarness();

    const destination = await service.recordDestination({
      ...baseInput,
      bankCode: 'MTN',
      recipient: {
        kind: 'mobile_money',
        accountNumber: '0244000123',
        bankCode: 'MTN',
        accountName: 'Ama Mensah',
      },
    });

    expect(payoutProvider.createRecipient).toHaveBeenCalledWith(
      partial({
        kind: 'mobile_money',
        currency: 'GHS',
        countryCode: 'GH',
        accountNumber: '0244000123',
        bankCode: 'MTN',
        accountName: 'Ama Mensah',
      }),
    );
    expect(tx.payoutDestination.create).toHaveBeenCalledWith({
      data: partial({
        providerRecipientRef: 'RCP_new_1',
        bankCode: 'MTN',
        accountLast4: '0123',
      }),
    });
    expect(tx.financialAuditEvent.create).toHaveBeenCalledWith({
      data: partial({
        eventType: 'CREATOR_PAYOUT_DESTINATION_RECORDED',
      }),
    });
    expect(destination).toMatchObject({ id: 'destination-1' });
  });

  it('commits a directly verified recipient reference untouched', async () => {
    const { service, tx, payoutProvider } = buildHarness();

    await service.recordDestination({
      ...baseInput,
      providerRecipientRef: 'RCP_verified_off_platform',
    });

    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
    expect(tx.payoutDestination.create).toHaveBeenCalledWith({
      data: partial({ providerRecipientRef: 'RCP_verified_off_platform' }),
    });
  });

  it('refuses to mix a recipient reference with account details', async () => {
    const { service, payoutProvider } = buildHarness();

    await expect(
      service.recordDestination({
        ...baseInput,
        providerRecipientRef: 'RCP_verified_off_platform',
        recipient: {
          kind: 'mobile_money',
          accountNumber: '0244000123',
          bankCode: 'MTN',
          accountName: 'Ama Mensah',
        },
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
  });

  it('only accepts the Ghanaian carriers for a mobile money wallet', async () => {
    const { service, payoutProvider } = buildHarness();

    await expect(
      service.recordDestination({
        ...baseInput,
        recipient: {
          kind: 'mobile_money',
          accountNumber: '0244000123',
          bankCode: 'GL',
          accountName: 'Ama Mensah',
        },
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
  });

  it('keeps mobile money a Ghana-only corridor', async () => {
    const { service, payoutProvider } = buildHarness();

    await expect(
      service.recordDestination({
        ...baseInput,
        currency: 'USD',
        countryCode: 'US',
        bankCode: 'MTN',
        recipient: {
          kind: 'mobile_money',
          accountNumber: '0244000123',
          bankCode: 'MTN',
          accountName: 'Ama Mensah',
        },
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
  });
  it('refreshes a recorded destination verdict when re-recorded by reference', async () => {
    const { service, prisma, payoutProvider } = buildHarness();
    prisma.payoutDestination.findUnique.mockResolvedValue({
      id: 'destination-1',
      creatorId: 'creator-1',
      providerCode: 'bachs',
      providerRecipientRef: 'RCP_existing_1',
      providerStatus: 'pending_review',
      providerUsable: false,
    });
    payoutProvider.fetchDestinationStatus.mockResolvedValue({
      providerStatus: 'approved',
      providerUsable: true,
    });

    const destination = await service.recordDestination({
      ...baseInput,
      providerRecipientRef: 'RCP_existing_1',
      bankCode: '058',
      accountLast4: '6789',
    });

    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
    expect(payoutProvider.fetchDestinationStatus).toHaveBeenCalledWith({
      providerCode: 'bachs',
      providerRecipientRef: 'RCP_existing_1',
    });
    expect(prisma.payoutDestination.update).toHaveBeenCalledWith(
      partial({
        where: { id: 'destination-1' },
        data: partial({
          providerStatus: 'approved',
          providerUsable: true,
          providerVerifiedAt: expect.any(Date),
        }),
      }),
    );
    expect(destination).toMatchObject({ providerUsable: true });
  });

  it('lowers a recorded verdict when the provider withdraws usability', async () => {
    const { service, prisma, payoutProvider } = buildHarness();
    prisma.payoutDestination.findUnique.mockResolvedValue({
      id: 'destination-1',
      creatorId: 'creator-1',
      providerCode: 'bachs',
      providerRecipientRef: 'RCP_existing_1',
      providerStatus: 'approved',
      providerUsable: true,
    });
    payoutProvider.fetchDestinationStatus.mockResolvedValue({
      providerStatus: null,
      providerUsable: false,
    });

    await service.recordDestination({
      ...baseInput,
      providerRecipientRef: 'RCP_existing_1',
      bankCode: '058',
      accountLast4: '6789',
    });

    expect(prisma.payoutDestination.update).toHaveBeenCalledWith(
      partial({
        where: { id: 'destination-1' },
        data: partial({
          providerStatus: 'approved',
          providerUsable: false,
        }),
      }),
    );
  });

  it('keeps the recorded verdict when the provider lookup says nothing', async () => {
    const { service, prisma, payoutProvider } = buildHarness();
    const existing = {
      id: 'destination-1',
      creatorId: 'creator-1',
      providerCode: 'bachs',
      providerRecipientRef: 'RCP_existing_1',
      providerStatus: 'pending_review',
      providerUsable: false,
    };
    prisma.payoutDestination.findUnique.mockResolvedValue(existing);
    payoutProvider.fetchDestinationStatus.mockResolvedValue(null);

    const destination = await service.recordDestination({
      ...baseInput,
      providerRecipientRef: 'RCP_existing_1',
      bankCode: '058',
      accountLast4: '6789',
    });

    expect(prisma.payoutDestination.update).not.toHaveBeenCalled();
    expect(destination).toMatchObject({ id: 'destination-1' });
  });
});
