import { PayoutProviderEventOutcome } from '@prisma/client';
import { SandboxAutoSettlement } from './payout-sandbox.providers';

const buildHarness = () => {
  let capturedEvent: unknown;
  const prisma = {
    payoutProviderEvent: {
      create: jest.fn((args: unknown) => {
        capturedEvent = args;
        return Promise.resolve({ id: 'event-1' });
      }),
    },
  };
  let reconciledEventId: string | undefined;
  const reconciliation = {
    reconcile: jest.fn((eventId: string) => {
      reconciledEventId = eventId;
      return Promise.resolve({ status: 'PAID', withdrawalId: 'w-1' });
    }),
  };
  const sink = new SandboxAutoSettlement(
    prisma as never,
    reconciliation as never,
  );
  return {
    sink,
    prisma,
    reconciliation,
    event: () => capturedEvent,
    reconciledId: () => reconciledEventId,
  };
};

const settleInput = {
  withdrawalId: '33333333-3333-4333-8333-333333333333',
  idempotencyKey: 'payout:33333333-3333-4333-8333-333333333333',
  providerTransferRef:
    'sandbox_transfer_payout:33333333-3333-4333-8333-333333333333',
  amountMinor: 850n,
  currency: 'USD',
};

afterEach(() => {
  delete process.env.PAYOUT_PROVIDER_MODE;
  delete process.env.PAYOUT_SANDBOX_AUTO_SETTLE;
});

describe('SandboxAutoSettlement', () => {
  it('records the terminal event and reconciles it through the normal path', async () => {
    process.env.PAYOUT_PROVIDER_MODE = 'sandbox';
    process.env.PAYOUT_SANDBOX_AUTO_SETTLE = 'true';
    const { sink, reconciliation, event, reconciledId } = buildHarness();

    await sink.settle(settleInput);

    const captured = event() as {
      data: {
        providerEventId: string;
        eventType: string;
        outcome: PayoutProviderEventOutcome;
        providerTransferRef: string;
        providerIdempotencyKey: string;
        amountMinor: bigint;
        currency: string;
      };
    };
    expect(captured.data.providerEventId).toBe(
      `sandbox_auto_${settleInput.withdrawalId}`,
    );
    expect(captured.data.eventType).toBe('transfer.settled');
    expect(captured.data.outcome).toBe(PayoutProviderEventOutcome.SUCCEEDED);
    expect(captured.data.providerTransferRef).toBe(
      settleInput.providerTransferRef,
    );
    expect(captured.data.providerIdempotencyKey).toBe(
      settleInput.idempotencyKey,
    );
    expect(captured.data.amountMinor).toBe(850n);
    expect(captured.data.currency).toBe('USD');
    expect(reconciledId()).toBe('event-1');
    expect(reconciliation.reconcile).toHaveBeenCalledWith('event-1');
  });

  it('does nothing when auto-settle is disabled', async () => {
    process.env.PAYOUT_PROVIDER_MODE = 'sandbox';
    delete process.env.PAYOUT_SANDBOX_AUTO_SETTLE;
    const { sink, prisma, reconciliation } = buildHarness();

    await sink.settle(settleInput);

    expect(prisma.payoutProviderEvent.create).not.toHaveBeenCalled();
    expect(reconciliation.reconcile).not.toHaveBeenCalled();
  });

  it('does nothing outside sandbox mode', async () => {
    delete process.env.PAYOUT_PROVIDER_MODE;
    process.env.PAYOUT_SANDBOX_AUTO_SETTLE = 'true';
    const { sink, prisma, reconciliation } = buildHarness();

    await sink.settle(settleInput);

    expect(prisma.payoutProviderEvent.create).not.toHaveBeenCalled();
    expect(reconciliation.reconcile).not.toHaveBeenCalled();
  });
});
