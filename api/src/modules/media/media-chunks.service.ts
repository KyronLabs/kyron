import {
  BadRequestException,
  HttpException,
  Injectable,
  Logger,
  PayloadTooLargeException,
} from '@nestjs/common';
import { SupabaseService } from '../../infrastructure/supabase/supabase.service';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { MediaService, UploadedMedia } from './media.service';

/**
 * A clip arriving a chunk at a time, and the offset it may continue from.
 *
 * A dropped connection at 90% of a 60-second clip used to cost the whole
 * upload again, on the worst connection the sender has -- which is exactly
 * the connection that drops. So the upload is cut into chunks the client
 * names with an id it made up: asking again with the same id is answered
 * with the byte offset to continue from, and each chunk is acknowledged on
 * its own, so a lost chunk is a chunk retried rather than a clip restarted.
 *
 * The bytes sit in the private bucket, one object per chunk at
 * `chunk/{uploadId}/{offset}`, until the last one lands; then they are
 * assembled in offset order and handed to the ordinary upload, which sniffs
 * and ceilings and stores and queues exactly as it does for a clip that came
 * up in one request. Nothing about a half-arrived clip is ever publicly
 * addressable.
 *
 * Photos stay one request: the ceiling bounds them, and their senders are
 * not the ones on the trains. Clips only, deliberately.
 */
@Injectable()
export class MediaChunksService {
  private readonly logger = new Logger(MediaChunksService.name);

  /** The private-bucket folder the chunk objects live under. */
  static readonly folder = 'chunk';

  /** What one request may carry. The client sends 4 MB; the ceiling is not
   *  the protocol, only a bound on what a single acknowledged chunk can be. */
  static readonly chunkMaxBytes = 8 * 1024 * 1024;

  /** What an upload id may look like: a name, not a path. */
  private static readonly idPattern = /^[A-Za-z0-9_-]{8,64}$/;

  /** How long a half-finished upload is kept before its bytes are swept. */
  static readonly staleAfterMs = 24 * 60 * 60 * 1000;

  constructor(
    private readonly prisma: PrismaService,
    private readonly supabase: SupabaseService,
    private readonly media: MediaService,
  ) {}

  /**
   * How much of the named upload the server already has. An upload nobody
   * started reads as zero, not as an error: the client asks before its first
   * chunk, and "nothing here yet" is the normal first answer.
   */
  async offsetFor(userId: string, uploadId: string): Promise<number> {
    MediaChunksService.checkId(uploadId);
    const row = await this.prisma.mediaUpload.findUnique({
      where: { id: uploadId },
    });
    if (!row || row.userId !== userId) return 0;
    return row.bytesReceived;
  }

  /**
   * One chunk of a clip, at the byte offset it says it is.
   *
   * The offset is checked against what the server actually holds, so a chunk
   * whose answer was lost cannot be written twice by its retry: the retry
   * meets a 409 carrying the offset to move to. The chunk that completes the
   * declared total assembles the clip and answers with it.
   */
  async putChunk(
    userId: string,
    uploadId: string,
    offset: number,
    total: number | undefined,
    chunk: Buffer,
  ): Promise<{ received: number; media?: UploadedMedia }> {
    MediaChunksService.checkId(uploadId);
    if (!Number.isInteger(offset) || offset < 0) {
      throw new BadRequestException('A chunk needs the offset it starts at.');
    }
    if (chunk.length > MediaChunksService.chunkMaxBytes) {
      throw new PayloadTooLargeException(
        `A chunk cannot exceed ${MediaChunksService.chunkMaxBytes / (1024 * 1024)} MB.`,
      );
    }

    const row = await this.prisma.mediaUpload.findUnique({
      where: { id: uploadId },
    });
    if (row && row.userId !== userId) {
      // Not this account's upload. Answered as if it does not exist, so one
      // account cannot discover another's by guessing ids.
      return { received: 0 };
    }

    if (!row) {
      if (total === undefined) {
        throw new BadRequestException(
          'The first chunk of an upload declares its total.',
        );
      }
      if (total > MediaService.maxBytes) {
        throw MediaChunksService.tooBig();
      }
      // Created before the offset check below, so two clients racing to
      // start the same upload still meet one row and one truth about it.
      try {
        await this.prisma.mediaUpload.create({
          data: { id: uploadId, userId, bytesReceived: 0, totalBytes: total },
        });
      } catch {
        // Another request of the same upload created it first. The offset
        // check below decides against whatever it already holds.
      }
    } else if (row.totalBytes === null && total !== undefined) {
      // The row exists without a declared size: a still arrived before the
      // first chunk and made it. The first chunk declares the size now.
      if (total > MediaService.maxBytes) {
        throw MediaChunksService.tooBig();
      }
      await this.prisma.mediaUpload.update({
        where: { id: uploadId },
        data: { totalBytes: total },
      });
      row.totalBytes = total;
    } else if (
      total !== undefined &&
      row.totalBytes !== null &&
      total !== row.totalBytes
    ) {
      throw new BadRequestException(
        'This upload already declared a different size.',
      );
    }

    const held = row ? row.bytesReceived : 0;
    const declared = row ? row.totalBytes : (total ?? null);
    if (declared !== null && offset + chunk.length > declared) {
      throw new BadRequestException(
        'More bytes than the upload declared it would send.',
      );
    }
    if (offset !== held) {
      // The server's offset is the truth, whatever the client thought. 409
      // rather than 200-with-a-difference, so a proxy that swallows bodies
      // cannot mistake this for an acknowledgement. The body carries the
      // offset to move to, so the client needs no second question.
      throw new HttpException({ received: held }, 409);
    }

    if (chunk.length > 0) {
      await this.supabase.uploadPrivate(
        MediaChunksService.objectPath(uploadId, offset),
        chunk,
        'application/octet-stream',
      );
      await this.prisma.mediaUpload.update({
        where: { id: uploadId },
        data: { bytesReceived: held + chunk.length },
      });
    }

    if (declared !== null && held + chunk.length === declared) {
      const media = await this.finalize(userId, uploadId, declared);
      return { received: declared, media };
    }

    return { received: held + chunk.length };
  }

  /**
   * Holds the composer's still until the clip it belongs to is complete.
   *
   * It rides beside the chunks rather than in one of them, because the chunk
   * that finishes the clip is the one that answers, and the still has to be
   * there before that happens. Re-sending it is fine: the last one wins, at
   * the same path.
   */
  async storePoster(
    userId: string,
    uploadId: string,
    poster: Buffer,
  ): Promise<void> {
    MediaChunksService.checkId(uploadId);
    const row = await this.prisma.mediaUpload.findUnique({
      where: { id: uploadId },
    });
    if (row && row.userId !== userId) return;

    if (!MediaService.posterAccepted(poster)) {
      throw new BadRequestException('That still is not a picture we can use.');
    }
    await this.supabase.uploadPrivate(
      MediaChunksService.posterPath(uploadId),
      poster,
      'image/jpeg',
    );
    if (!row) {
      // The still may arrive before the first chunk; the row it belongs to
      // is made then, and totalBytes stays unset until a chunk declares it.
      await this.prisma.mediaUpload.create({
        data: { id: uploadId, userId },
      });
    }
  }

  /**
   * Puts the whole clip together and sends it through the ordinary upload.
   *
   * Same sniffing, same ceilings, same public bucket, same queue: a clip
   * that arrived in pieces is stored exactly as one that did not. The chunk
   * objects and the row are swept afterwards, whether or not the caller
   * still wants them -- the clip is either in the public bucket or the
   * upload starts again, and either way the pieces have served their turn.
   */
  private async finalize(
    userId: string,
    uploadId: string,
    total: number,
  ): Promise<UploadedMedia> {
    const parts: Buffer[] = [];
    let offset = 0;
    while (offset < total) {
      const part = await this.supabase.downloadPrivate(
        MediaChunksService.objectPath(uploadId, offset),
      );
      parts.push(part);
      offset += part.length;
    }

    let poster: Buffer | undefined;
    try {
      poster = await this.supabase.downloadPrivate(
        MediaChunksService.posterPath(uploadId),
      );
    } catch {
      // No still came with it. The queue cuts its own, as it does for a clip
      // that arrived in one request without one.
    }

    const media = await this.media.upload(
      userId,
      Buffer.concat(parts),
      undefined,
      {},
      poster,
    );

    // Only after the clip is stored: an upload that failed here leaves its
    // pieces and its row, so the client's next attempt continues from the
    // offset instead of paying for the whole clip again.
    await this.discard(uploadId).catch((error: unknown) =>
      this.logger.warn(`Could not sweep an upload's chunks: ${String(error)}`),
    );
    return media;
  }

  /**
   * The chunks of uploads that never finished, gone.
   *
   * A clip whose sender closed the app for good leaves its pieces in the
   * private bucket and a row saying how far it got, and nothing else would
   * ever collect them. The worker calls this about once an hour; a day is
   * the grace, long enough that an upload paused overnight resumes rather
   * than restarts.
   */
  async sweep(now = Date.now()): Promise<number> {
    const stale = await this.prisma.mediaUpload.findMany({
      where: {
        updatedAt: { lt: new Date(now - MediaChunksService.staleAfterMs) },
      },
      take: 20,
    });

    for (const row of stale) {
      try {
        const objects = await this.supabase.listPrivateByPrefix(
          MediaChunksService.folder,
          `${row.id}/`,
        );
        await this.supabase.removePrivate(objects);
        await this.prisma.mediaUpload.delete({ where: { id: row.id } });
      } catch (error) {
        this.logger.warn(
          `Could not sweep the chunks of ${row.id}: ${String(error)}`,
        );
      }
    }
    return stale.length;
  }

  /** The chunk objects and the row, gone. A no-op when there is nothing. */
  private async discard(uploadId: string): Promise<void> {
    const objects = await this.supabase.listPrivateByPrefix(
      MediaChunksService.folder,
      `${uploadId}/`,
    );
    await this.supabase.removePrivate(objects);
    await this.prisma.mediaUpload.deleteMany({ where: { id: uploadId } });
  }

  private static objectPath(uploadId: string, offset: number): string {
    return `${MediaChunksService.folder}/${uploadId}/${offset}`;
  }

  private static posterPath(uploadId: string): string {
    return `${MediaChunksService.folder}/${uploadId}/poster`;
  }

  private static checkId(uploadId: string): void {
    if (!MediaChunksService.idPattern.test(uploadId)) {
      throw new BadRequestException(
        'That upload id is not one we gave room to.',
      );
    }
  }

  private static tooBig(): PayloadTooLargeException {
    return new PayloadTooLargeException(
      `That file is larger than ${MediaService.maxBytes / (1024 * 1024)} MB.`,
    );
  }
}
