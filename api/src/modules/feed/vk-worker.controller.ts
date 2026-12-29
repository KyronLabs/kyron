import { preparePreview, previewTrack } from './vk-preview';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { remember, restore } from './vk-references';
import { dynamicVkJob } from './vk-on-demand';
import { hostedSearchEnabled } from './vk-hosted';
import { discovery } from './vk-discovery';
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
import { createHash, timingSafeEqual } from 'node:crypto';
import { remoteMusicEnabled } from './music';
import {
  previewKey,
  prepareVinyl,
  probeVinyl,
  vinylStorage,
} from './vk-storage';
import { approved } from './vinyl-delivery';
import { pollVk, vkTracks } from './vk-music';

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
  constructor(private readonly db?: PrismaService) {}
  private timer?: NodeJS.Timeout;
  private stopped = false;
  private failures = 0;

  onModuleDestroy() {
    this.stopped = true;
    clearTimeout(this.timer);
  }

  async onModuleInit() {
    if (process.env.KYRON_VK_SETUP !== 'true') return;
    await this.initialize();
    if (previewKey() && this.db) void this.deliver();
  }

  private async deliver() {
    if (this.stopped || !previewKey()) return;
    let failed = false;
    try {
      if (!previewTrack() && process.env.KYRON_VINYL_TEST === 'true') {
        await prepareVinyl();
        await preparePreview();
      }
      const files = approved(process.env.KYRON_APPROVED_RECORDINGS);
      let count = 0;
      if (files.size) {
        const queue: NonNullable<Parameters<typeof vkTracks>[0]> = [];
        vkTracks(queue);
        for (const job of queue) {
          if (this.stopped) return;
          const file = files.get(job.documentId);
          if (!file || file.licenseId !== job.licenseId || file.id !== job.id)
            continue;
          try {
            await this.accept({
              ...file,
              host: process.env.KYRON_VK_HOST,
            });
            count++;
          } catch {
            failed = true;
          }
        }
      }
      if (!this.timer || count || this.failures)
        console.info('Private delivery worker', {
          approved: files.size,
          processed: count,
          preview: !!previewTrack(),
        });
    } catch {
      failed = true;
    }
    if (this.stopped) return;
    this.failures = failed ? Math.min(6, this.failures + 1) : 0;
    if (failed) console.warn('Private delivery retry scheduled');
    const delay = Math.min(300000, 5000 * 2 ** this.failures);
    this.timer = setTimeout(() => void this.deliver(), delay);
    this.timer.unref();
  }

  private async initialize() {
    if (process.env.KYRON_VK_SETUP !== 'true') return;
    try {
      await prepareVinyl();
      console.info('Private vinyl storage verified');
      console.info(
        hostedSearchEnabled()
          ? 'Hosted metadata configured'
          : 'Hosted metadata awaiting login',
      );
      if (this.db && process.env.KYRON_VK_HOST) {
        try {
          console.info(
            'Restored VK references',
            await restore(this.db, process.env.KYRON_VK_HOST),
          );
        } catch {
          console.error('VK reference recovery failed');
        }
      }
    } catch {
      console.error('Private vinyl storage unavailable');
      return;
    }

    try {
      await preparePreview();
      if (previewTrack())
        console.info('Vinyl test recording signed playback verified');
    } catch {
      console.error('Vinyl test recording unavailable');
    }
    if (process.env.KYRON_VK_PROBE === 'true') {
      try {
        await probeVinyl();
        console.info('Vinyl signed round trip passed');
      } catch {
        console.error('Vinyl signed round trip failed');
      }
    }
  }
  @Post('discover')
  @Header('Cache-Control', 'no-store')
  discover() {
    return discovery.take();
  }
  @Post('results')
  @Header('Cache-Control', 'no-store')
  results(@Body() row: Record<string, unknown>) {
    return discovery.report(row);
  }
  @Post('upload')
  @Header('Cache-Control', 'no-store')
  async upload(@Body() row: Record<string, unknown>) {
    const pending: NonNullable<Parameters<typeof vkTracks>[0]> = [];
    vkTracks(pending);

    const job = pending.find(
      (j) => j.id === row?.id && j.documentId === row.documentId,
    );
    if (
      !job ||
      typeof row.sha256 !== 'string' ||
      !/^[a-f0-9]{64}$/.test(row.sha256) ||
      row.host !== process.env.KYRON_VK_HOST
    )
      throw new NotFoundException();
    await prepareVinyl();
    const bucket = vinylStorage().from('kyron-vinyl');
    const path = job.id + '/' + row.sha256 + '.mp3';
    const signed = await bucket.createSignedUploadUrl(path);
    if (!signed.data) throw new NotFoundException();
    return { url: signed.data.signedUrl };
  }
  @Post('poll')
  @Header('Cache-Control', 'no-store')
  async poll(@Body() report: unknown) {
    return this.accept(report, true);
  }

  private async accept(report: unknown, dispatch = false) {
    if (
      process.env.KYRON_VK_SETUP === 'true' &&
      report &&
      typeof report === 'object' &&
      'id' in report
    ) {
      const r = report as Record<string, unknown>;
      const pending: NonNullable<Parameters<typeof vkTracks>[0]> = [];
      vkTracks(pending);
      const job = pending.find(
        (j) => j.id === r.id && j.documentId === r.documentId,
      );
      if (job) {
        if (
          typeof r.sha256 !== 'string' ||
          !/^[a-f0-9]{64}$/.test(r.sha256) ||
          r.host !== process.env.KYRON_VK_HOST
        )
          throw new NotFoundException();
        const file = await vinylStorage()
          .from('kyron-vinyl')
          .download(job.id + '/' + r.sha256 + '.mp3');
        if (
          !file.data ||
          file.data.size !== r.bytes ||
          createHash('sha256')
            .update(new Uint8Array(await file.data.arrayBuffer()))
            .digest('hex') !== r.sha256
        )
          throw new NotFoundException();
        if (this.db && process.env.KYRON_VK_HOST)
          await remember(this.db, process.env.KYRON_VK_HOST, {
            hit: job,
            ready: { sha256: r.sha256, bytes: file.data.size },
            dynamic: Boolean(dynamicVkJob(job.id, job.documentId)),
          });
      } else return pollVk({}, dispatch);
    }

    return pollVk(report, dispatch);
  }
}
