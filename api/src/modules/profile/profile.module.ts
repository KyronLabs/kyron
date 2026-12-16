import { Module } from '@nestjs/common';
import { ProfileService } from './profile.service';
import { ProfileController } from './profile.controller';
import { SupabaseModule } from '../../infrastructure/supabase/supabase.module';
import { SupabaseTokenModule } from '../auth/supabase-token.module';
import { MediaModule } from '../media/media.module';

@Module({
  imports: [
    SupabaseModule,
    // SupabaseTokenService is what AuthGuard uses to verify Supabase access
    // tokens; without it in scope Nest cannot construct the guard.
    SupabaseTokenModule,
    // The hash list screens what an account puts on its face: avatar and
    // cover are as public as anything in a post.
    MediaModule,
  ],
  controllers: [ProfileController],
  // PrismaService comes from the @Global() PrismaModule.
  providers: [ProfileService],
  exports: [ProfileService],
})
export class ProfileModule {}
