import { Module } from '@nestjs/common';
import { SupabaseModule } from '../../infrastructure/supabase/supabase.module';
import { SupabaseTokenModule } from '../auth/supabase-token.module';
import { PrismaModule } from '../../infrastructure/prisma/prisma.module';
import { MediaController } from './media.controller';
import { MediaChunksService } from './media-chunks.service';
import { MediaHashService } from './media-hash.service';
import { MediaQueue } from './media-queue.service';
import { MediaWorker } from './media-worker.service';
import { MediaScanQueue } from './media-scan-queue.service';
import { MediaScanService } from './media-scan.service';
import { MediaScanWorker } from './media-scan-worker.service';
import { MediaService } from './media.service';
import { TranscodeService } from './transcode.service';

@Module({
  imports: [
    // MediaService uploads through SupabaseService. SupabaseModule is not
    // global, so without this import Nest cannot construct MediaService and
    // the whole application fails to start.
    SupabaseModule,
    // SupabaseTokenService is what AuthGuard uses to verify access tokens;
    // without it in scope Nest cannot construct the guard on this controller.
    SupabaseTokenModule,
    // The queues are tables, so the workers need Prisma.
    PrismaModule,
  ],
  controllers: [MediaController],
  providers: [
    MediaService,
    MediaChunksService,
    MediaHashService,
    TranscodeService,
    MediaQueue,
    MediaWorker,
    MediaScanService,
    MediaScanQueue,
    MediaScanWorker,
  ],
  // MediaHashService also screens what ProfileService stores publicly.
  // MediaScanQueue is what FeedService queues posts and comments into.
  exports: [MediaService, MediaHashService, MediaScanQueue],
})
export class MediaModule {}
