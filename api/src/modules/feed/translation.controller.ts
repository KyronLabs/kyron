import {
  BadRequestException,
  Controller,
  HttpCode,
  HttpException,
  NotFoundException,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
  Req,
  ServiceUnavailableException,
  UseGuards,
} from '@nestjs/common';
import { createHash } from 'node:crypto';
import { AuthGuard } from '../../common/guards/auth.guard';
import type { AuthRequest } from '../../common/types/auth-request';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';

@Controller('feed')
@UseGuards(AuthGuard)
export class TranslationController {
  constructor(private readonly prisma: PrismaService) {}

  private readonly cache = new Map<string, Promise<string>>();
  private readonly requests = new Map<string, number>();
  private minute = -1;

  @Post('posts/:id/translation')
  @HttpCode(200)
  async translate(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Query('to') target: string,
  ) {
    const key = process.env.AZURE_TRANSLATOR_KEY;
    const region = process.env.AZURE_TRANSLATOR_REGION;
    if (!key || !region) throw new ServiceUnavailableException();
    if (typeof target !== 'string' || !/^[a-z]{2,3}$/.test(target)) {
      throw new BadRequestException();
    }
    const minute = Math.floor(Date.now() / 60000);
    if (minute !== this.minute) {
      this.requests.clear();
      this.minute = minute;
    }
    const count = this.requests.get(req.user.id) ?? 0;
    if (count >= 10) throw new HttpException('Translation limit', 429);
    this.requests.set(req.user.id, count + 1);

    // Recheck eligibility even on cache hits. Never accept arbitrary client text.
    const post = await this.prisma.post.findFirst({
      where: {
        id,
        deletedAt: null,
        heldAt: null,
        communityId: null,
        author: { status: 'ACTIVE' },
      },
      select: { content: true },
    });
    if (!post?.content.trim()) throw new NotFoundException();
    if (post.content.length > 5000) throw new BadRequestException();
    const hash = createHash('sha256').update(post.content).digest('hex');
    const cacheKey = `${id}:${target}:${hash}`;
    let pending = this.cache.get(cacheKey);
    if (!pending) {
      pending = this.request(post.content, target, key, region);
      this.cache.set(cacheKey, pending);
      if (this.cache.size > 500) {
        const first = this.cache.keys().next().value;
        if (first) this.cache.delete(first);
      }
    }
    try {
      return { text: await pending };
    } catch {
      if (this.cache.get(cacheKey) === pending) this.cache.delete(cacheKey);
      throw new ServiceUnavailableException();
    }
  }

  private async request(
    content: string,
    target: string,
    key: string,
    region: string,
  ): Promise<string> {
    const url = new URL(
      'https://api.cognitive.microsofttranslator.com/translate',
    );
    url.searchParams.set('api-version', '3.0');
    url.searchParams.set('to', target === 'zh' ? 'zh-Hans' : target);
    const response = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Ocp-Apim-Subscription-Key': key,
        'Ocp-Apim-Subscription-Region': region,
      },
      body: JSON.stringify([{ Text: content }]),
      signal: AbortSignal.timeout(8000),
    });
    if (!response.ok) throw new ServiceUnavailableException();
    const data = (await response.json()) as {
      translations?: { text?: string }[];
    }[];
    const text = data[0]?.translations?.[0]?.text;
    if (typeof text !== 'string' || !text.trim()) {
      throw new ServiceUnavailableException();
    }
    return text;
  }
}
