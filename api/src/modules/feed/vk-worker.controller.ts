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
import { prepareVinyl, probeVinyl, vinylStorage } from './vk-storage';
import { pollVk, vkTracks } from './vk-music';
import { embeddedWorkerState } from './vk-embedded-worker';

// Worker liveness: the delivery worker polls /discover (long-poll) and
// /poll continuously. Recording last-seen here lets the API report whether
// an authenticated worker is actually running — the gap that previously
// left catalogue playback unverified with no signal.
const workerSeen = {
  pollAt: 0,
  discoverAt: 0,
  resultsAt: 0,
  uploadAt: 0,
  preparedAt: 0,
};
const FRESH_MS = 120_000;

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
  async onModuleInit() {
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
    workerSeen.discoverAt = Date.now();
    return discovery.take();
  }
  @Post('results')
  @Header('Cache-Control', 'no-store')
  results(@Body() row: Record<string, unknown>) {
    workerSeen.resultsAt = Date.now();
    return discovery.report(row);
  }
  @Post('upload')
  @Header('Cache-Control', 'no-store')
  async upload(@Body() row: Record<string, unknown>) {
    workerSeen.uploadAt = Date.now();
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
    workerSeen.pollAt = Date.now();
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
        workerSeen.preparedAt = Date.now();
      } else return pollVk({});
    }

    return pollVk(report);
  }
  // Authenticated liveness snapshot for ops checks (same worker guard).
  @Post('status')
  @Header('Cache-Control', 'no-store')
  status() {
    const now = Date.now();
    const fresh = (at: number) => at > 0 && now - at <= FRESH_MS;
    // The delivery worker now runs embedded in this process (see
    // vk-embedded-worker.ts). Report it as polling/preparing so existing
    // ops checks stay truthful without a separate service.
    const embedded = embeddedWorkerState();
    return {
      polling: fresh(workerSeen.pollAt) || (embedded.enabled && embedded.ready),
      discovering: fresh(workerSeen.discoverAt),
      embedded: {
        enabled: embedded.enabled,
        running: embedded.running,
        ready: embedded.ready,
        unauthorized: embedded.unauthorized,
        restarts: embedded.restarts,
        lastPreparedAt: embedded.lastPreparedAt,
        lastError: embedded.lastError,
      },
      lastPollAt: workerSeen.pollAt || null,
      lastDiscoverAt: workerSeen.discoverAt || null,
      lastResultsAt: workerSeen.resultsAt || null,
      lastUploadAt: workerSeen.uploadAt || null,
      lastPreparedAt: workerSeen.preparedAt || null,
    };
  }
}
