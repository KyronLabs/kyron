import {
  Body,
  Controller,
  Header,
  Injectable,
  ExecutionContext,
  CanActivate,
  UseGuards,
  NotFoundException,
  Post,
} from '@nestjs/common';
import { timingSafeEqual } from 'node:crypto';
import { remoteMusicEnabled } from './music';
import { pollVk } from './vk-music';

@Injectable()
export class VkWorkerGuard implements CanActivate {
  canActivate(context: ExecutionContext) {
    const auth = context
      .switchToHttp()
      .getRequest<{ headers: { authorization?: string } }>()
      .headers.authorization;
    const secret = process.env.KYRON_VK_WORKER_TOKEN;
    const got = Buffer.from(auth ?? '');
    const expected = Buffer.from('Bearer ' + secret);
    if (
      !remoteMusicEnabled() ||
      !secret ||
      secret.length < 32 ||
      got.length !== expected.length ||
      !timingSafeEqual(got, expected)
    )
      throw new NotFoundException();
    return true;
  }
}
@Controller('internal/vk')
@UseGuards(VkWorkerGuard)
export class VkWorkerController {
  @Post('poll')
  @Header('Cache-Control', 'no-store')
  poll(@Body() report: unknown) {
    return pollVk(report);
  }
}
