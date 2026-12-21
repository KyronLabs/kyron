import {
  Controller,
  Delete,
  Get,
  Param,
  Put,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { NotificationsService } from './notifications.service';
import {
  ListNotificationsDto,
  UnreadNotificationsDto,
} from './dto/list-notifications.dto';
import { AuthGuard } from '../../common/guards/auth.guard';
import type { AuthRequest } from '../../common/types/auth-request';

@Controller('notifications')
// All of it. Notifications are about one account and nobody else's business.
@UseGuards(AuthGuard)
export class NotificationsController {
  constructor(private readonly svc: NotificationsService) {}

  @Get()
  list(@Req() req: AuthRequest, @Query() query: ListNotificationsDto) {
    return this.svc.list(req.user.id, {
      limit: query.limit,
      cursor: query.cursor,
      kind: query.kind,
      moderation: query.include?.includes('moderation'),
      mentions: query.include?.includes('mentions'),
      gifts: query.include?.includes('gifts'),
    });
  }

  /** Declared above nothing, but kept fixed-first out of habit. */
  @Get('unread')
  unread(@Req() req: AuthRequest, @Query() query: UnreadNotificationsDto) {
    return this.svc.unreadCount(req.user.id, {
      moderation: query.include?.includes('moderation'),
      mentions: query.include?.includes('mentions'),
      gifts: query.include?.includes('gifts'),
    });
  }

  @Put('seen')
  seen(@Req() req: AuthRequest) {
    return this.svc.markSeen(req.user.id);
  }

  /** The id is the composite one the list served: `like:<row id>` and
   * friends, which is why it carries colons through the path. */
  @Delete(':id')
  dismiss(@Req() req: AuthRequest, @Param('id') id: string) {
    return this.svc.dismiss(req.user.id, id);
  }
}
