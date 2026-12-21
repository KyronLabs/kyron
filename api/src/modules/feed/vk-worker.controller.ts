import {
  Body,
  Controller,
  Header,
  Headers,
  NotFoundException,
  Post,
} from '@nestjs/common';
import { timingSafeEqual } from 'node:crypto';
import { remoteMusicEnabled } from './music';
import { pollVk } from './vk-music';

@Controller('internal/vk')
export class VkWorkerController {
  @Post('poll')
  @Header('Cache-Control', 'no-store')
  poll(
    @Headers('authorization') auth: string | undefined,
    @Body() report: unknown,
  ) {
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
    return pollVk(report);
  }
}
