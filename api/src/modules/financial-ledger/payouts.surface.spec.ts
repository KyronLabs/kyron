import { BadRequestException, ConflictException } from '@nestjs/common';
import { PayoutDestinationStatus } from '@prisma/client';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';
import { PayoutsController } from './payouts.controller';
import {
  RecordPayoutDestinationDto,
  RequestWithdrawalDto,
} from './payouts.dto';
import { validate } from 'class-validator';

const baseDestination = {
  providerCode: 'sandbox-bank',
  providerRecipientRef: 'recipient-token-1',
  countryCode: 'US',
  currency: 'USD',
  bankCode: null,
  accountLast4: '4242',
  status: PayoutDestinationStatus.ACTIVE,
  createdAt: new Date('2026-12-06T00:00:00Z'),
};

describe('creator payout surface', () => {
  describe('listDestinations', () => {
    it('scopes the query to the requesting creator', async () => {
      let captured: unknown;
      const prisma = {
        payoutDestination: {
          findMany: jest.fn((args: unknown) => {
            captured = args;
            return [baseDestination];
          }),
        },
      };
      const service = new CreatorWithdrawalsService(
        prisma as never,
        {} as never,
        {} as never,
        {} as never,
      );
      const rows = await service.listDestinations('creator-1');
      const call = captured as {
        where: { creatorId: string };
        select: Record<string, boolean>;
      };
      expect(call.where).toEqual({ creatorId: 'creator-1' });
      expect(call.select.providerRecipientRef).toBeUndefined();
      expect(rows).toHaveLength(1);
    });
  });

  describe('listForCreator', () => {
    it('returns history with the fiat amount as a string', async () => {
      const prisma = {
        creatorWithdrawal: {
          findMany: jest.fn().mockResolvedValue([
            {
              id: 'w-1',
              status: 'REQUESTED',
              coinAmount: 500,
              currency: 'USD',
              fiatAmountMinor: 4250n,
              requestedAt: new Date(),
              completedAt: null,
              failureCode: null,
              destination: { id: 'd-1', accountLast4: '4242' },
              attempts: [],
            },
          ]),
        },
      };
      const service = new CreatorWithdrawalsService(
        prisma as never,
        {} as never,
        {} as never,
        {} as never,
      );
      const rows = await service.listForCreator('creator-1');
      expect(rows[0].fiatAmountMinor).toBe('4250');
    });

    it('selects the destination fields the app parses', async () => {
      let captured: unknown;
      const prisma = {
        creatorWithdrawal: {
          findMany: jest.fn((args: unknown) => {
            captured = args;
            return [];
          }),
        },
      };
      const service = new CreatorWithdrawalsService(
        prisma as never,
        {} as never,
        {} as never,
        {} as never,
      );
      await service.listForCreator('creator-1');
      const call = captured as {
        select: { destination: { select: Record<string, boolean> } };
      };
      expect(call.select.destination.select).toEqual({
        id: true,
        providerCode: true,
        countryCode: true,
        currency: true,
        accountLast4: true,
        status: true,
        createdAt: true,
      });
    });
  });

  describe('recordDestination', () => {
    const previousSupportedCountries = process.env.PAYOUT_SUPPORTED_COUNTRIES;
    beforeAll(() => {
      process.env.PAYOUT_SUPPORTED_COUNTRIES = 'GH,US';
    });
    afterAll(() => {
      if (previousSupportedCountries === undefined) {
        delete process.env.PAYOUT_SUPPORTED_COUNTRIES;
      } else {
        process.env.PAYOUT_SUPPORTED_COUNTRIES = previousSupportedCountries;
      }
    });

    const input = {
      creatorId: 'creator-1',
      actorId: 'admin-1',
      requestId: 'destination-record-01',
      providerCode: 'sandbox-bank',
      providerRecipientRef: 'recipient-token-1',
      countryCode: 'US',
      currency: 'USD',
      accountLast4: '4242',
    };

    it('rejects malformed destination details', async () => {
      const service = new CreatorWithdrawalsService(
        {} as never,
        {} as never,
        {} as never,
        {} as never,
      );
      await expect(
        service.recordDestination({ ...input, countryCode: 'usa' }),
      ).rejects.toBeInstanceOf(BadRequestException);
      await expect(
        service.recordDestination({ ...input, accountLast4: '42' }),
      ).rejects.toBeInstanceOf(BadRequestException);
      await expect(
        service.recordDestination({ ...input, providerCode: '-bad' }),
      ).rejects.toBeInstanceOf(BadRequestException);
    });

    it('replays the same destination for the same creator', async () => {
      const existing = {
        ...baseDestination,
        id: 'd-1',
        creatorId: 'creator-1',
      };
      const prisma = {
        payoutDestination: {
          findUnique: jest.fn().mockResolvedValue(existing),
          create: jest.fn(),
        },
        $transaction: jest.fn(),
      };
      const service = new CreatorWithdrawalsService(
        prisma as never,
        {} as never,
        {} as never,
        {} as never,
      );
      const result = await service.recordDestination(input);
      expect(result).toEqual(existing);
      expect(prisma.payoutDestination.create).not.toHaveBeenCalled();
    });

    it('refuses a recipient reference owned by another account', async () => {
      const prisma = {
        payoutDestination: {
          findUnique: jest.fn().mockResolvedValue({
            ...baseDestination,
            id: 'd-2',
            creatorId: 'creator-2',
          }),
        },
      };
      const service = new CreatorWithdrawalsService(
        prisma as never,
        {} as never,
        {} as never,
        {} as never,
      );
      await expect(service.recordDestination(input)).rejects.toBeInstanceOf(
        ConflictException,
      );
    });

    it('creates the destination and writes an audit event', async () => {
      const created = { ...baseDestination, id: 'd-3', creatorId: 'creator-1' };
      let auditEvent: unknown;
      const tx = {
        payoutDestination: {
          create: jest.fn(() => created),
        },
        financialAuditEvent: {
          create: jest.fn((event: unknown) => {
            auditEvent = event;
            return {};
          }),
        },
      };
      const prisma = {
        payoutDestination: { findUnique: jest.fn().mockResolvedValue(null) },
        $transaction: jest.fn((fn: (client: unknown) => unknown) => fn(tx)),
      };
      const service = new CreatorWithdrawalsService(
        prisma as never,
        {} as never,
        {} as never,
        {} as never,
      );
      const result = await service.recordDestination(input);
      expect(result).toEqual(created);
      const event = auditEvent as {
        data: { eventType: string; actorId: string };
      };
      expect(event.data.eventType).toBe('CREATOR_PAYOUT_DESTINATION_RECORDED');
      expect(event.data.actorId).toBe('admin-1');
    });
  });
});

describe('payout DTO validation', () => {
  async function errors(dto: unknown) {
    const validationErrors = await validate(
      Object.assign(new RequestWithdrawalDto(), dto),
    );
    return validationErrors.map((e) => e.property);
  }

  it('accepts a well-formed withdrawal request', async () => {
    expect(
      await errors({
        destinationId: '3f2504e0-4f89-11d3-9a0c-0305e82c3301',
        coinAmount: 500,
        idempotencyKey: 'withdrawal-2026-12-06-01',
      }),
    ).toEqual([]);
  });

  it('rejects a zero amount and a weak idempotency key', async () => {
    expect(
      await errors({
        destinationId: '3f2504e0-4f89-11d3-9a0c-0305e82c3301',
        coinAmount: 0,
        idempotencyKey: 'withdrawal-2026-12-06-01',
      }),
    ).toContain('coinAmount');
    expect(
      await errors({
        destinationId: '3f2504e0-4f89-11d3-9a0c-0305e82c3301',
        coinAmount: 500,
        idempotencyKey: 'short',
      }),
    ).toContain('idempotencyKey');
  });

  it('requires structured destination fields on the staff record', async () => {
    const invalid = new RecordPayoutDestinationDto();
    Object.assign(invalid, {
      requestId: 'destination-record-02',
      creatorId: 'not-a-uuid',
      providerCode: 'sandbox-bank',
      providerRecipientRef: 'recipient-token-1',
      countryCode: 'usa',
      currency: 'US',
    });
    const failed = (await validate(invalid)).map((e) => e.property);
    expect(failed).toContain('creatorId');
    expect(failed).toContain('countryCode');
    expect(failed).toContain('currency');
  });
});

describe('GET payouts/payout-methods/supported-countries', () => {
  const previousSupportedCountries = process.env.PAYOUT_SUPPORTED_COUNTRIES;
  const controller = new PayoutsController({} as never, {} as never);

  afterAll(() => {
    if (previousSupportedCountries === undefined) {
      delete process.env.PAYOUT_SUPPORTED_COUNTRIES;
    } else {
      process.env.PAYOUT_SUPPORTED_COUNTRIES = previousSupportedCountries;
    }
  });

  it('answers with the configured countries', async () => {
    process.env.PAYOUT_SUPPORTED_COUNTRIES = 'GH,US';
    expect(controller.supportedPayoutCountries()).toEqual({
      countries: ['GH', 'US'],
    });
  });

  it('falls back to the home corridor when nothing is configured', async () => {
    delete process.env.PAYOUT_SUPPORTED_COUNTRIES;
    expect(controller.supportedPayoutCountries()).toEqual({
      countries: ['GH'],
    });
  });

  it('answers with no countries when nothing configurable remains', async () => {
    process.env.PAYOUT_SUPPORTED_COUNTRIES = 'usa';
    expect(controller.supportedPayoutCountries()).toEqual({ countries: [] });
  });
});
