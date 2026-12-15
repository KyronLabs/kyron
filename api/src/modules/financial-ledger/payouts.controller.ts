import {
  Body,
  Controller,
  Get,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { WalletGuard } from '../../common/guards/wallet.guard';
import { AuthGuard } from '../../common/guards/auth.guard';
import type { AuthRequest } from '../../common/types/auth-request';
import { CreatorConnectService } from './creator-connect.service';
import {
  CreatorWithdrawalsService,
  readPayoutSupportedCountries,
} from './creator-withdrawals.service';
import {
  QuoteWithdrawalDto,
  RequestWithdrawalDto,
  StartPayoutMethodSetupDto,
} from './payouts.dto';

/**
 * The creator's own payout surface. Authentication is verified by AuthGuard;
 * every query and command is scoped to the authenticated account. Requests
 * additionally require CREATOR_WITHDRAWALS_ENABLED and a configured FX
 * provider inside the withdrawal service.
 */
@Controller('payouts')
@UseGuards(AuthGuard, WalletGuard)
export class PayoutsController {
  constructor(
    private readonly withdrawals: CreatorWithdrawalsService,
    private readonly connect: CreatorConnectService,
  ) {}

  @Get('destinations')
  destinations(@Req() request: AuthRequest) {
    return this.withdrawals.listDestinations(request.user.id);
  }

  /**
   * The countries a payout method can be recorded in, asked for rather than
   * guessed from the device: a creator in Ghana whose phone is set to en_US
   * must still reach the hosted setup page.
   */
  @Get('payout-methods/supported-countries')
  supportedPayoutCountries() {
    return { countries: readPayoutSupportedCountries() ?? [] };
  }

  /**
   * Mints a short-lived link to the provider's hosted payout destination
   * page. The creator gives their bank or wallet details there, never to
   * Kyron; the verdict arrives as a provider event and the destination
   * appears in the destinations list once it is approved.
   */
  @Post('payout-methods/setup')
  setupPayoutMethod(
    @Req() request: AuthRequest,
    @Body() dto: StartPayoutMethodSetupDto,
  ) {
    return this.connect.startPayoutMethodSetup({
      creatorId: request.user.id,
      requestId: dto.requestId,
      countryCode: dto.countryCode,
    });
  }

  /** What a withdrawal would pay out, priced but nothing reserved. */
  @Get('quote')
  quote(@Req() request: AuthRequest, @Query() query: QuoteWithdrawalDto) {
    return this.withdrawals.quoteWithdrawal({
      creatorId: request.user.id,
      destinationId: query.destinationId,
      coinAmount: query.coinAmount,
    });
  }

  /** Idempotent withdrawal request against reserved available earnings. */
  @Post('withdrawals')
  async request(
    @Req() request: AuthRequest,
    @Body() dto: RequestWithdrawalDto,
  ) {
    const withdrawal = await this.withdrawals.request({
      creatorId: request.user.id,
      destinationId: dto.destinationId,
      coinAmount: dto.coinAmount,
      idempotencyKey: dto.idempotencyKey,
    });
    return {
      ...withdrawal,
      fiatAmountMinor: withdrawal.fiatAmountMinor.toString(),
    };
  }

  @Get('withdrawals')
  history(@Req() request: AuthRequest) {
    return this.withdrawals.listForCreator(request.user.id);
  }
}
