import { Body, Controller, Get, Post, Req, UseGuards } from '@nestjs/common';
import { AuthGuard } from '../../common/guards/auth.guard';
import type { AuthRequest } from '../../common/types/auth-request';
import { CreatorWithdrawalsService } from './creator-withdrawals.service';
import { RequestWithdrawalDto } from './payouts.dto';

/**
 * The creator's own payout surface. Authentication is verified by AuthGuard;
 * every query and command is scoped to the authenticated account. Requests
 * additionally require CREATOR_WITHDRAWALS_ENABLED and a configured FX
 * provider inside the withdrawal service.
 */
@Controller('payouts')
@UseGuards(AuthGuard)
export class PayoutsController {
  constructor(private readonly withdrawals: CreatorWithdrawalsService) {}

  @Get('destinations')
  destinations(@Req() request: AuthRequest) {
    return this.withdrawals.listDestinations(request.user.id);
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
