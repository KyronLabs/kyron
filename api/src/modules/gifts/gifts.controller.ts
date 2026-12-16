import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';

import { WalletGuard } from '../../common/guards/wallet.guard';
import { AuthGuard } from '../../common/guards/auth.guard';
import type { AuthRequest } from '../../common/types/auth-request';
import { SendGiftDto } from './dto/send-gift.dto';
import { GiftsService } from './gifts.service';

@Controller()
@UseGuards(AuthGuard, WalletGuard)
export class GiftsController {
  constructor(private readonly svc: GiftsService) {}

  /** The gift sheet in one call: what can be sent, and what is in hand. */
  @Get('gifts')
  async sheet(
    @Req() req: AuthRequest,
    @Query('recoveryNotices') recoveryNotices?: string,
  ) {
    return {
      catalogue: this.svc.catalogue(),
      wallet:
        recoveryNotices === 'true'
          ? await this.svc.walletWithNotices(req.user.id)
          : await this.svc.wallet(req.user.id),
    };
  }

  @Get('wallet/transactions')
  transactions(@Req() req: AuthRequest) {
    return this.svc.transactions(req.user.id);
  }

  @Get('feed/posts/:id/gifts')
  summary(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.summary(id, req.user.id);
  }

  @Post('feed/posts/:id/gifts')
  send(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: SendGiftDto,
  ) {
    return this.svc.send(req.user.id, id, body);
  }

  @Post('feed/comments/:id/gifts')
  sendToComment(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: SendGiftDto,
  ) {
    return this.svc.sendToComment(req.user.id, id, body);
  }
}
