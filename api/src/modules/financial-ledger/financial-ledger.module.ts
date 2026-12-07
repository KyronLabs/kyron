import { Module } from '@nestjs/common';

import { SupabaseTokenModule } from '../auth/supabase-token.module';
import { FinancialOperationsController } from './financial-operations.controller';
import { FinancialOperationsGuard } from './financial-operations.guard';
import { LedgerService } from './ledger.service';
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
  PaystackBankPayoutProvider,
  PaystackFxQuoteProvider,
  PaystackPayoutWebhookProvider,
} from './payout-paystack.providers';
import {
  DisabledPayoutWebhookProvider,
  PayoutReconciliationService,
  PayoutWebhookProvider,
} from './payout-reconciliation.service';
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
    CreatorEarningsService,
    CreatorWithdrawalsService,
    PayoutReconciliationService,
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
    PaystackFxQuoteProvider,
    PaystackBankPayoutProvider,
    PaystackPayoutWebhookProvider,
    {
      provide: PayoutSettlementSink,
      useExisting: SandboxAutoSettlement,
    },
    {
      // One provider runs at a time: Paystack when its mode and secret key
      // are configured, the sandbox for test environments, otherwise the
      // disabled adapters that fail every readiness check.
      provide: FxQuoteProvider,
      useFactory: (
        paystack: PaystackFxQuoteProvider,
        sandbox: SandboxFxQuoteProvider,
        disabled: DisabledFxQuoteProvider,
      ) =>
        paystack.isConfigured()
          ? paystack
          : sandbox.isConfigured()
            ? sandbox
            : disabled,
      inject: [
        PaystackFxQuoteProvider,
        SandboxFxQuoteProvider,
        DisabledFxQuoteProvider,
      ],
    },
    {
      provide: BankPayoutProvider,
      useFactory: (
        paystack: PaystackBankPayoutProvider,
        sandbox: SandboxBankPayoutProvider,
        disabled: DisabledBankPayoutProvider,
      ) =>
        paystack.isConfigured()
          ? paystack
          : sandbox.isConfigured()
            ? sandbox
            : disabled,
      inject: [
        PaystackBankPayoutProvider,
        SandboxBankPayoutProvider,
        DisabledBankPayoutProvider,
      ],
    },
    {
      provide: PayoutWebhookProvider,
      useFactory: (
        paystack: PaystackPayoutWebhookProvider,
        sandbox: SandboxPayoutWebhookProvider,
        disabled: DisabledPayoutWebhookProvider,
      ) =>
        paystack.isConfigured()
          ? paystack
          : sandbox.isConfigured()
            ? sandbox
            : disabled,
      inject: [
        PaystackPayoutWebhookProvider,
        SandboxPayoutWebhookProvider,
        DisabledPayoutWebhookProvider,
      ],
    },
  ],
  exports: [
    LedgerService,
    CreatorEarningsService,
    CreatorWithdrawalsService,
    PayoutReconciliationService,
    PayoutOperationsService,
  ],
})
export class FinancialLedgerModule {}
