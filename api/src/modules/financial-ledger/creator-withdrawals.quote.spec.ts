import {
  BadRequestException,
  ForbiddenException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { PayoutDestinationStatus } from '@prisma/client';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';
import type { FxQuoteResult } from './creator-withdrawals.service';

const partial = (value: Record<string, unknown>): Record<string, unknown> =>
  expect.objectContaining(value) as unknown as Record<string, unknown>;

describe('creator withdrawal quote', () => {
  const originalEnv = {
    withdrawals: process.env.CREATOR_WITHDRAWALS_ENABLED,
    minimum: process.env.CREATOR_WITHDRAWAL_MIN_COINS,
  };

  beforeEach(() => {
    process.env.CREATOR_WITHDRAWALS_ENABLED = 'true';
    process.env.CREATOR_WITHDRAWAL_MIN_COINS = '100';
  });

  afterAll(() => {
    const restore = (key: string, value: string | undefined): void => {
      if (value === undefined) {
        delete process.env[key];
      } else {
        process.env[key] = value;
      }
    };

    restore('CREATOR_WITHDRAWALS_ENABLED', originalEnv.withdrawals);
    restore('CREATOR_WITHDRAWAL_MIN_COINS', originalEnv.minimum);
  });

  const usableQuote = (
    overrides: Partial<FxQuoteResult> = {},
  ): FxQuoteResult => ({
    providerCode: 'BACHS',
    currency: 'GHS',
    targetAmountMinor: 12_345n,
    rateNumerator: 12_345n,
    rateDenominator: 100n,
    expiresAt: new Date(Date.now() + 60_000),
    ...overrides,
  });

  function serviceWith(
    profile: { dateOfBirth: Date | null } | null,
    destination: { id: string; currency?: string } | null,
    quote: FxQuoteResult | null,
    fxConfigured = true,
  ) {
    const prisma = {
      userProfile: { findUnique: jest.fn().mockResolvedValue(profile) },
      payoutDestination: {
        findFirst: jest.fn().mockResolvedValue(destination),
      },
    };
    const fxProvider = {
      isConfigured: jest.fn().mockReturnValue(fxConfigured),
      quote:
        quote == null
          ? jest.fn().mockRejectedValue(new Error('not called'))
          : jest.fn().mockResolvedValue(quote),
    };
    const earnings = { reserve: jest.fn() };
    const service = new CreatorWithdrawalsService(
      prisma as never,
      earnings as never,
      fxProvider as never,
      {} as never,
    );
    return { service, prisma, fxProvider, earnings };
  }

  const ask = (service: CreatorWithdrawalsService) =>
    service.quoteWithdrawal({
      creatorId: 'creator-1',
      destinationId: '22222222-2222-4222-8222-222222222222',
      coinAmount: 100,
    });

  it('keeps quiet while withdrawals are switched off', async () => {
    process.env.CREATOR_WITHDRAWALS_ENABLED = 'false';
    const { service, fxProvider, earnings } = serviceWith(null, null, null);

    await expect(ask(service)).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );
    expect(fxProvider.quote).not.toHaveBeenCalled();
    expect(earnings.reserve).not.toHaveBeenCalled();
  });

  it('refuses an amount below the configured minimum', async () => {
    const { service } = serviceWith(null, null, null);

    await expect(
      service.quoteWithdrawal({
        creatorId: 'creator-1',
        destinationId: '22222222-2222-4222-8222-222222222222',
        coinAmount: 99,
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('does not price a withdrawal for an account that may not be paid', async () => {
    const { service, fxProvider } = serviceWith(
      { dateOfBirth: new Date('2015-01-01') },
      null,
      null,
    );

    await expect(ask(service)).rejects.toBeInstanceOf(ForbiddenException);
    expect(fxProvider.quote).not.toHaveBeenCalled();
  });

  it('does not price a withdrawal when the birth date is missing', async () => {
    const { service } = serviceWith({ dateOfBirth: null }, null, null);

    await expect(ask(service)).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('refuses to price without a configured FX provider', async () => {
    const { service } = serviceWith(
      { dateOfBirth: new Date('2000-01-01') },
      { id: 'destination-1' },
      null,
      false,
    );

    await expect(ask(service)).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );
  });

  it('says nothing when the destination is not an active one of this creator', async () => {
    const { service, fxProvider } = serviceWith(
      { dateOfBirth: new Date('2000-01-01') },
      null,
      null,
    );

    await expect(ask(service)).rejects.toBeInstanceOf(NotFoundException);
    expect(fxProvider.quote).not.toHaveBeenCalled();
  });

  it('prices the payout net of fees, without reserving anything', async () => {
    const quote = usableQuote();
    const { service, earnings, prisma } = serviceWith(
      { dateOfBirth: new Date('2000-01-01') },
      { id: '22222222-2222-4222-8222-222222222222', currency: 'GHS' },
      quote,
    );

    const priced = await ask(service);

    expect(priced).toEqual({
      currency: 'GHS',
      fiatAmountMinor: '12345',
      rateNumerator: '12345',
      rateDenominator: '100',
      expiresAt: quote.expiresAt.toISOString(),
    });
    expect(prisma.payoutDestination.findFirst).toHaveBeenCalledWith(
      partial({
        where: partial({
          creatorId: 'creator-1',
          status: PayoutDestinationStatus.ACTIVE,
        }),
      }),
    );
    expect(earnings.reserve).not.toHaveBeenCalled();
  });

  it('refuses a quote the provider made unusable', async () => {
    const { service } = serviceWith(
      { dateOfBirth: new Date('2000-01-01') },
      { id: 'destination-1' },
      usableQuote({ currency: 'USD', expiresAt: new Date(Date.now() - 1) }),
    );

    await expect(ask(service)).rejects.toBeInstanceOf(BadRequestException);
  });

  it('refuses a quote claiming a lifetime no provider quotes have', async () => {
    const { service, earnings } = serviceWith(
      { dateOfBirth: new Date('2000-01-01') },
      { id: '22222222-2222-4222-8222-222222222222', currency: 'GHS' },
      usableQuote({ expiresAt: new Date(Date.now() + 30 * 24 * 3_600_000) }),
    );

    await expect(ask(service)).rejects.toBeInstanceOf(BadRequestException);
    expect(earnings.reserve).not.toHaveBeenCalled();
  });
});
