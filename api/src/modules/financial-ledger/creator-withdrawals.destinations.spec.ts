import { BadRequestException, ConflictException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as Record<string, unknown>;

const buildHarness = () => {
  const tx = {
    payoutDestination: {
      create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ id: 'destination-1', ...data }),
      ),
      findUnique: jest.fn().mockResolvedValue(null),
    },
    payoutRecipientIntent: {
      findUnique: jest.fn().mockResolvedValue(null),
      create: jest.fn(({ data }: { data: Record<string, unknown> }) =>
        Promise.resolve({ id: 'intent-1', ...data }),
      ),
      update: jest.fn().mockResolvedValue({}),
      updateMany: jest.fn().mockResolvedValue({ count: 1 }),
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
      update: jest.fn(
        ({ where, data }: { where: { id: string }; data: object }) =>
          Promise.resolve({ id: where.id, ...data }),
      ),
    },
    payoutRecipientIntent: {
      findUnique: jest.fn().mockResolvedValue(null),
      update: jest.fn().mockResolvedValue({}),
    },
  };
  const payoutProvider = {
    isConfigured: () => true,
    createRecipient: jest.fn().mockResolvedValue({
      providerRecipientRef: 'RCP_new_1',
      accountLast4: '0123',
    }),
    listDestinations: jest.fn().mockResolvedValue(null),
    providerCode: 'bachs',
    fetchPayoutStatus: jest.fn(),
    submit: jest.fn(),
  };
  const service = new CreatorWithdrawalsService(
    prisma as never,
    { reserve: jest.fn() } as never,
    { isConfigured: () => true } as never,
    payoutProvider,
  );
  return { service, prisma, tx, payoutProvider };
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

  it('accepts a Ghana mobile money wallet in the configured corridor currency', async () => {
    const previous = process.env.PAYOUT_BACHS_CURRENCY;
    process.env.PAYOUT_BACHS_CURRENCY = 'USD';
    try {
      const { service, payoutProvider } = buildHarness();

      await service.recordDestination({
        ...baseInput,
        currency: 'USD',
        bankCode: 'VOD',
        recipient: {
          kind: 'mobile_money',
          accountNumber: '0205425476',
          bankCode: 'VOD',
          accountName: 'ISRAEL ASANTE YEBOAH',
        },
      });

      expect(payoutProvider.createRecipient).toHaveBeenCalledWith(
        partial({
          kind: 'mobile_money',
          currency: 'USD',
          countryCode: 'GH',
        }),
      );
    } finally {
      if (previous === undefined) delete process.env.PAYOUT_BACHS_CURRENCY;
      else process.env.PAYOUT_BACHS_CURRENCY = previous;
    }
  });

  it('rejects a Ghana mobile money wallet outside the configured corridor currency', async () => {
    const previous = process.env.PAYOUT_BACHS_CURRENCY;
    process.env.PAYOUT_BACHS_CURRENCY = 'USD';
    try {
      const { service, payoutProvider } = buildHarness();

      await expect(
        service.recordDestination({
          ...baseInput,
          currency: 'GHS',
          bankCode: 'VOD',
          recipient: {
            kind: 'mobile_money',
            accountNumber: '0205425476',
            bankCode: 'VOD',
            accountName: 'ISRAEL ASANTE YEBOAH',
          },
        }),
      ).rejects.toBeInstanceOf(BadRequestException);
      expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
    } finally {
      if (previous === undefined) delete process.env.PAYOUT_BACHS_CURRENCY;
      else process.env.PAYOUT_BACHS_CURRENCY = previous;
    }
  });
});

describe('payout destination idempotency', () => {
  const recipientInput = {
    ...baseInput,
    bankCode: 'MTN',
    recipient: {
      kind: 'mobile_money' as const,
      accountNumber: '0244000123',
      bankCode: 'MTN',
      accountName: 'Ama Mensah',
    },
  };

  it('reuses the destination already recorded for identical details', async () => {
    const { service, prisma, payoutProvider } = buildHarness();
    const recorded = {
      id: 'destination-recorded',
      creatorId: 'creator-1',
      providerRecipientRef: 'RCP_old_1',
    };
    prisma.payoutDestination.findUnique.mockResolvedValue(recorded);

    const destination = await service.recordDestination(recipientInput);

    expect(destination).toBe(recorded);
    expect(prisma.$transaction).not.toHaveBeenCalled();
    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
  });

  it('refuses details already recorded for another creator', async () => {
    const { service, prisma, payoutProvider } = buildHarness();
    prisma.payoutDestination.findUnique.mockResolvedValue({
      id: 'destination-other',
      creatorId: 'creator-2',
    });

    await expect(
      service.recordDestination(recipientInput),
    ).rejects.toBeInstanceOf(ConflictException);
    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
  });

  it('refuses a concurrent recording of the same details', async () => {
    const { service, tx, payoutProvider } = buildHarness();
    tx.payoutRecipientIntent.findUnique.mockResolvedValue({
      id: 'intent-1',
      claimedAt: new Date(),
      recordedAt: null,
    });

    await expect(
      service.recordDestination(recipientInput),
    ).rejects.toBeInstanceOf(ConflictException);
    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
    expect(payoutProvider.listDestinations).not.toHaveBeenCalled();
  });

  it('reclaims a destination from the provider listing after a stale claim', async () => {
    const { service, tx, payoutProvider } = buildHarness();
    tx.payoutRecipientIntent.findUnique.mockResolvedValue({
      id: 'intent-1',
      claimedAt: new Date(Date.now() - 10 * 60_000),
      recordedAt: null,
    });
    payoutProvider.listDestinations.mockResolvedValue([
      {
        providerRecipientRef: 'RCP_listed_1',
        type: 'mobile_money',
        currency: 'GHS',
        providerStatus: 'active',
        providerUsable: true,
        mobileProvider: 'MTN',
        phoneNumber: '233244000123',
      },
    ]);

    const destination = await service.recordDestination(recipientInput);

    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
    expect(destination.providerRecipientRef).toBe('RCP_listed_1');
    expect(destination.accountLast4).toBe('0123');
    expect(destination.providerStatus).toBe('active');
    expect(destination.providerUsable).toBe(true);
    const calls = tx.payoutRecipientIntent.update.mock
      .calls as unknown as Array<
      [{ where: { id: string }; data: Record<string, unknown> }]
    >;
    expect(
      calls.some(
        ([call]) =>
          call.where.id === 'intent-1' && call.data.recordedAt instanceof Date,
      ),
    ).toBe(true);
  });

  it('falls back to a fresh creation when the provider listing is unavailable', async () => {
    const { service, payoutProvider } = buildHarness();
    payoutProvider.listDestinations.mockResolvedValue(null);

    await service.recordDestination(recipientInput);

    expect(payoutProvider.createRecipient).toHaveBeenCalledWith(
      partial({
        accountNumber: '0244000123',
        accountName: 'Ama Mensah',
      }),
    );
  });

  it('persists the fingerprint and records the intent when creating', async () => {
    const { service, tx } = buildHarness();

    const destination = await service.recordDestination(recipientInput);

    expect(destination.recipientFingerprint).toMatch(/^[0-9a-f]{64}$/);
    const [args] = tx.payoutRecipientIntent.update.mock
      .calls as unknown as Array<
      [{ where: { id: string }; data: Record<string, unknown> }]
    >;
    const [call] = args;
    expect(call.where.id).toBe('intent-1');
    expect(call.data.recordedAt).toBeInstanceOf(Date);
    expect(call.data.destinationId).toBe('destination-1');
  });
});
describe('payout destination reclaim strictness and recovery', () => {
  const staleIntent = () => ({
    id: 'intent-1',
    claimedAt: new Date(Date.now() - 10 * 60_000),
    recordedAt: null,
  });

  const bankInput = {
    ...baseInput,
    currency: 'GHS',
    recipient: {
      kind: 'bank' as const,
      accountNumber: '1234567890',
      bankCode: 'GCB',
      accountName: 'Ama Mensah',
    },
  };

  const walletInput = (bankCode: string) => ({
    ...baseInput,
    bankCode,
    recipient: {
      kind: 'mobile_money' as const,
      accountNumber: '0244000123',
      bankCode,
      accountName: 'Ama Mensah',
    },
  });

  it('does not reclaim a bank account that merely ends with the requested digits', async () => {
    const { service, tx, payoutProvider } = buildHarness();
    tx.payoutRecipientIntent.findUnique.mockResolvedValue(staleIntent());
    payoutProvider.listDestinations.mockResolvedValue([
      {
        providerRecipientRef: 'pd_bank_other',
        type: 'bank_account',
        currency: 'GHS',
        bankCode: 'GCB',
        accountNumber: '991234567890',
      },
    ]);

    await service.recordDestination(bankInput);

    expect(payoutProvider.createRecipient).toHaveBeenCalled();
    expect(tx.payoutDestination.create).toHaveBeenCalledWith({
      data: partial({ providerRecipientRef: 'RCP_new_1' }),
    });
  });

  it('does not reclaim a wallet listed under a different carrier', async () => {
    const { service, tx, payoutProvider } = buildHarness();
    tx.payoutRecipientIntent.findUnique.mockResolvedValue(staleIntent());
    payoutProvider.listDestinations.mockResolvedValue([
      {
        providerRecipientRef: 'pd_momo_mtn',
        type: 'mobile_money',
        currency: 'GHS',
        mobileProvider: 'MTN',
        phoneNumber: '233244000123',
      },
    ]);

    await service.recordDestination(walletInput('VOD'));

    expect(payoutProvider.createRecipient).toHaveBeenCalled();
  });

  it('reclaims a wallet whose carrier matches after the dial-code lift', async () => {
    const { service, tx, payoutProvider } = buildHarness();
    tx.payoutRecipientIntent.findUnique.mockResolvedValue(staleIntent());
    payoutProvider.listDestinations.mockResolvedValue([
      {
        providerRecipientRef: 'pd_momo_1',
        type: 'mobile_money',
        currency: 'GHS',
        mobileProvider: 'MTN',
        phoneNumber: '233244000123',
      },
    ]);

    const destination = await service.recordDestination(walletInput('MTN'));

    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
    expect(destination.providerRecipientRef).toBe('pd_momo_1');
  });

  it('refreshes the provider verdict when reusing a recorded destination', async () => {
    const { service, prisma, payoutProvider } = buildHarness();
    prisma.payoutDestination.findUnique.mockResolvedValue({
      id: 'destination-recorded',
      creatorId: 'creator-1',
      providerRecipientRef: 'RCP_old_1',
      providerStatus: 'pending_review',
      providerUsable: false,
    });
    payoutProvider.listDestinations.mockResolvedValue([
      {
        providerRecipientRef: 'RCP_old_1',
        type: 'mobile_money',
        currency: 'GHS',
        providerStatus: 'active',
        providerUsable: true,
      },
    ]);

    const destination = await service.recordDestination(walletInput('MTN'));

    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
    const [updateArgs] = prisma.payoutDestination.update.mock
      .calls as unknown as Array<
      [{ where: { id: string }; data: Record<string, unknown> }]
    >;
    expect(updateArgs[0].where.id).toBe('destination-recorded');
    expect(updateArgs[0].data.providerStatus).toBe('active');
    expect(updateArgs[0].data.providerUsable).toBe(true);
    expect(destination.providerUsable).toBe(true);
  });

  it('refuses a stale claim another retry acquired first', async () => {
    const { service, tx, payoutProvider } = buildHarness();
    tx.payoutRecipientIntent.findUnique.mockResolvedValue(staleIntent());
    tx.payoutRecipientIntent.updateMany.mockResolvedValue({ count: 0 });

    await expect(
      service.recordDestination(walletInput('MTN')),
    ).rejects.toBeInstanceOf(ConflictException);
    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
    expect(payoutProvider.listDestinations).not.toHaveBeenCalled();
  });

  it('refuses a fresh claim whose intent was concurrently created', async () => {
    const { service, tx, payoutProvider } = buildHarness();
    tx.payoutRecipientIntent.create.mockRejectedValue(
      new Prisma.PrismaClientKnownRequestError('duplicate fingerprint', {
        code: 'P2002',
        clientVersion: 'test',
      }),
    );

    await expect(
      service.recordDestination(walletInput('MTN')),
    ).rejects.toBeInstanceOf(ConflictException);
    expect(payoutProvider.createRecipient).not.toHaveBeenCalled();
  });

  it('recovers a lost fingerprint race from outside the aborted transaction', async () => {
    const { service, prisma, tx, payoutProvider } = buildHarness();
    const winner = {
      id: 'destination-winner',
      creatorId: 'creator-1',
      providerRecipientRef: 'RCP_winner',
    };
    prisma.payoutDestination.findUnique
      .mockResolvedValueOnce(null)
      .mockResolvedValueOnce(null)
      .mockResolvedValueOnce(winner);
    tx.payoutDestination.create.mockRejectedValue(
      new Prisma.PrismaClientKnownRequestError('duplicate fingerprint', {
        code: 'P2002',
        clientVersion: 'test',
      }),
    );

    const destination = await service.recordDestination(walletInput('MTN'));

    expect(destination).toBe(winner);
    const [intentArgs] = prisma.payoutRecipientIntent.update.mock
      .calls as unknown as Array<
      [{ where: { id: string }; data: Record<string, unknown> }]
    >;
    expect(intentArgs[0].data.destinationId).toBe('destination-winner');
    expect(payoutProvider.createRecipient).toHaveBeenCalled();
  });
});
