import { Module } from '@nestjs/common';

import { SupabaseTokenModule } from '../auth/supabase-token.module';
import { FinancialOperationsController } from './financial-operations.controller';
import { FinancialOperationsGuard } from './financial-operations.guard';
import { LedgerService } from './ledger.service';
import { CreatorConnectService } from './creator-connect.service';
import { CreatorEarningsService } from './creator-earnings.service';
import { PayoutOperationsService } from './payout-operations.service';
import { PayoutsController } from './payouts.controller';
import { PayoutWebhooksController } from './payout-webhooks.controller';
import {
  SandboxAutoSettlement,
  SandboxBankPayoutProvider,
  SandboxFxQuoteProvider,
  SandboxPayoutWebhookProvider,
} from './payout-sandbox.providers';
import {
  BachsBankPayoutProvider,
  BachsConnectProvider,
  BachsFxQuoteProvider,
  BachsPayoutWebhookProvider,
} from './payout-bachs.providers';
import {
  DisabledPayoutWebhookProvider,
  PayoutReconciliationService,
  PayoutWebhookProvider,
} from './payout-reconciliation.service';
import { ScheduledPayoutReconciliationService } from './scheduled-payout-reconciliation.service';
import {
  BankPayoutProvider,
  CreatorWithdrawalsService,
  DisabledBankPayoutProvider,
  DisabledFxQuoteProvider,
  FxQuoteProvider,
  PayoutSettlementSink,
} from './creator-withdrawals.service';

@Module({
  imports: [SupabaseTokenModule],
  controllers: [
    FinancialOperationsController,
    PayoutsController,
    PayoutWebhooksController,
  ],
  providers: [
    LedgerService,
    CreatorConnectService,
    CreatorEarningsService,
    CreatorWithdrawalsService,
    BachsConnectProvider,
    PayoutReconciliationService,
    ScheduledPayoutReconciliationService,
    PayoutOperationsService,
    FinancialOperationsGuard,
    DisabledPayoutWebhookProvider,
    {
      provide: PayoutWebhookProvider,
      useExisting: DisabledPayoutWebhookProvider,
    },
    DisabledFxQuoteProvider,
    DisabledBankPayoutProvider,
    SandboxFxQuoteProvider,
    SandboxBankPayoutProvider,
    SandboxPayoutWebhookProvider,
    SandboxAutoSettlement,
    BachsFxQuoteProvider,
    BachsBankPayoutProvider,
    BachsPayoutWebhookProvider,
    {
      provide: PayoutSettlementSink,
      useExisting: SandboxAutoSettlement,
    },
    {
      // One provider runs at a time: Bachs when its mode and secret key
      // are configured, the sandbox for test environments, otherwise the
      // disabled adapters that fail every readiness check.
      provide: FxQuoteProvider,
      useFactory: (
        bachs: BachsFxQuoteProvider,
        sandbox: SandboxFxQuoteProvider,
        disabled: DisabledFxQuoteProvider,
      ) =>
        bachs.isConfigured()
          ? bachs
          : sandbox.isConfigured()
            ? sandbox
            : disabled,
      inject: [
        BachsFxQuoteProvider,
        SandboxFxQuoteProvider,
        DisabledFxQuoteProvider,
      ],
    },
    {
      provide: BankPayoutProvider,
      useFactory: (
        bachs: BachsBankPayoutProvider,
        sandbox: SandboxBankPayoutProvider,
        disabled: DisabledBankPayoutProvider,
      ) =>
        bachs.isConfigured()
          ? bachs
          : sandbox.isConfigured()
            ? sandbox
            : disabled,
      inject: [
        BachsBankPayoutProvider,
        SandboxBankPayoutProvider,
        DisabledBankPayoutProvider,
      ],
    },
    {
      provide: PayoutWebhookProvider,
      useFactory: (
        bachs: BachsPayoutWebhookProvider,
        sandbox: SandboxPayoutWebhookProvider,
        disabled: DisabledPayoutWebhookProvider,
      ) =>
        bachs.isConfigured()
          ? bachs
          : sandbox.isConfigured()
            ? sandbox
            : disabled,
      inject: [
        BachsPayoutWebhookProvider,
        SandboxPayoutWebhookProvider,
        DisabledPayoutWebhookProvider,
      ],
    },
  ],
  exports: [
    LedgerService,
    CreatorConnectService,
    CreatorEarningsService,
    CreatorWithdrawalsService,
    BachsConnectProvider,
    PayoutReconciliationService,
    PayoutOperationsService,
  ],
})
export class FinancialLedgerModule {}
