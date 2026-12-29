import { VkWorkerController } from './vk-worker.controller';
import { VkEmbeddedWorker } from './vk-embedded-worker';
import { TranslationController } from './translation.controller';
import { Module } from '@nestjs/common';
import { FeedService } from './feed.service';
import { RankingService } from './ranking.service';
import { FeedController } from './feed.controller';
import { SupabaseTokenModule } from '../auth/supabase-token.module';
import { SupabaseModule } from '../../infrastructure/supabase/supabase.module';
import { MediaModule } from '../media/media.module';
import { DeletedMediaService } from './deleted-media.service';

@Module({
  // AuthGuard needs SupabaseTokenService in scope to be constructible.
  // MediaModule is not global: it is here for MediaScanQueue, which new
  // posts and comments are queued into.
  imports: [SupabaseTokenModule, SupabaseModule, MediaModule],
  controllers: [FeedController, TranslationController, VkWorkerController],
  providers: [
    FeedService,
    RankingService,
    DeletedMediaService,
    VkEmbeddedWorker,
  ],
  exports: [FeedService],
})
export class FeedModule {}
