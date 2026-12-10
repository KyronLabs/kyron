import {
  BadRequestException,
  Controller,
  Get,
  Logger,
  Param,
  PayloadTooLargeException,
  Post,
  Put,
  Req,
  UseGuards,
} from '@nestjs/common';
import { MediaKind } from '@prisma/client';
import { AuthGuard } from '../../common/guards/auth.guard';
import { MediaChunksService } from './media-chunks.service';
import { MediaService } from './media.service';

/**
 * The slice of a Fastify multipart part this handler touches. Typed locally
 * because @fastify/multipart augments FastifyRequest, which the Nest @Req()
 * decorator does not surface here.
 */
interface MultipartPart {
  fieldname: string;
  type: 'file' | 'field';
  mimetype: string;
  /** The fields read so far, this part's own included. */
  fields: Record<string, { value?: unknown } | undefined>;
  toBuffer(): Promise<Buffer>;
}

interface MultipartRequest {
  user: { id: string };
  parts(): AsyncIterable<MultipartPart>;
}

/** What a raw-body chunk request looks like once the octet-stream parser
 *  has run: the bytes in `body`, the envelope in the headers. */
interface ChunkRequest {
  user: { id: string };
  body: Buffer;
  headers: Record<string, string | string[] | undefined>;
}

@Controller('media')
@UseGuards(AuthGuard)
export class MediaController {
  private readonly logger = new Logger(MediaController.name);

  constructor(
    private readonly svc: MediaService,
    private readonly chunks: MediaChunksService,
  ) {}

  /**
   * Uploads one file -- and, for a clip, the still the composer pulled from
   * it -- and answers with the URL to attach.
   *
   * The still rides the same request so the poster's address is handed out
   * with a picture already behind it: the queue later replaces those bytes
   * with a frame cut from the stored clip, behind the same URL. A still that
   * does not arrive, or will not fit, is dropped rather than fatal -- the
   * clip is still worth posting, and the queue cuts its own.
   *
   * Separate from creating the post so a slow upload does not hold a half-typed
   * post hostage, and so a failed post does not lose the pictures with it.
   */
  @Post()
  async upload(@Req() req: MultipartRequest) {
    let file: MultipartPart | undefined;
    let buffer: Buffer | undefined;
    let poster: Buffer | undefined;
    const fields: Record<string, { value?: unknown } | undefined> = {};

    for await (const part of req.parts()) {
      Object.assign(fields, part.fields);
      if (part.type !== 'file') continue;
      // The plugin aborts the stream once the limit is passed and toBuffer()
      // throws. Left alone that surfaces as a bare 413 with a body nobody can
      // act on, which is what the client was showing.
      try {
        const read = await part.toBuffer();
        if (file === undefined) {
          file = part;
          buffer = read;
        } else if (poster === undefined && part.fieldname === 'poster') {
          poster = read;
        }
      } catch (error) {
        if (isTooLarge(error) && file !== undefined) continue;
        if (isTooLarge(error)) {
          throw new PayloadTooLargeException(
            `That file is larger than ${MediaService.maxBytes / (1024 * 1024)} MB.`,
          );
        }
        throw error;
      }
    }

    if (!file || !buffer) {
      throw new BadRequestException('No file was uploaded.');
    }

    // Dimensions are measured on the device, which has already decoded the
    // image to show a preview. Doing it again here would mean decoding
    // untrusted image data on the server for a number used only for layout.
    const width = numberField(fields, 'width');
    const height = numberField(fields, 'height');

    return this.svc.upload(
      req.user.id,
      buffer,
      file.mimetype,
      { width, height },
      poster,
    );
  }

  /**
   * Uploads a view-once attachment for a message.
   *
   * Into the private bucket, and answered with a reference rather than a URL:
   * nothing about it should be addressable by anybody holding a link. The
   * message it goes in turns the reference into a short-lived link, once, for
   * each person it was sent to. See docs/MESSAGING.md.
   */
  @Post('once')
  async uploadOnce(@Req() req: MultipartRequest) {
    const { part, buffer, fields } = await this.firstFile(req);
    return this.svc.uploadOnce(req.user.id, buffer, part.mimetype, {
      width: numberField(fields, 'width'),
      height: numberField(fields, 'height'),
    });
  }

  /**
   * Uploads a photo, clip or voice note for a community chat: into the
   * private bucket, answered with a reference. Who may see it is decided
   * when the message is read, by the chat's own checks.
   */
  @Post('chat')
  async uploadChat(@Req() req: MultipartRequest) {
    const { part, buffer, fields } = await this.firstFile(req);
    return this.svc.uploadChat(req.user.id, buffer, part.mimetype, {
      width: numberField(fields, 'width'),
      height: numberField(fields, 'height'),
    });
  }

  /**
   * How far the named upload has got, in bytes.
   *
   * The client asks before it starts and after every drop; the answer is
   * the offset its next chunk must start at. An upload nobody began reads
   * as zero rather than as an error -- "nothing here yet" is the normal
   * first answer, not a failure to log.
   */
  @Get('chunks/:uploadId')
  async chunkOffset(
    @Req() req: MultipartRequest,
    @Param('uploadId') uploadId: string,
  ) {
    return { received: await this.chunks.offsetFor(req.user.id, uploadId) };
  }

  /**
   * One chunk of a clip, at the byte offset its headers name.
   *
   * `x-total` rides with the first chunk and declares the whole clip's
   * weight, so an oversized upload is refused before a byte of it arrives.
   * The chunk that completes the total assembles the clip and answers with
   * it; every other one answers with the offset the next may start at. A
   * chunk sent to the wrong offset meets a 409 carrying that offset, which
   * is how a lost answer cannot turn into a written-twice chunk.
   */
  @Put('chunks/:uploadId')
  async putChunk(
    @Req() req: ChunkRequest,
    @Param('uploadId') uploadId: string,
  ) {
    const body = Buffer.isBuffer(req.body) ? req.body : Buffer.alloc(0);
    const offset = chunkHeader(req.headers['x-offset']);
    if (offset === undefined) {
      throw new BadRequestException('A chunk needs its offset.');
    }
    const total = chunkHeader(req.headers['x-total']);
    return this.chunks.putChunk(req.user.id, uploadId, offset, total, body);
  }

  /**
   * Holds the composer's still for a clip that is arriving in chunks.
   *
   * Small enough to re-send with every resume, and stored at one path, so
   * the last one sent is the one the finished clip carries.
   */
  @Post('chunks/:uploadId/poster')
  async storePoster(
    @Req() req: MultipartRequest,
    @Param('uploadId') uploadId: string,
  ) {
    for await (const part of req.parts()) {
      if (part.type !== 'file') continue;
      try {
        const poster = await part.toBuffer();
        await this.chunks.storePoster(req.user.id, uploadId, poster);
        return { stored: true };
      } catch (error) {
        if (isTooLarge(error)) {
          const mb = MediaService.maxBytesFor(MediaKind.IMAGE) / (1024 * 1024);
          throw new PayloadTooLargeException(
            `That still is larger than ${mb} MB.`,
          );
        }
        throw error;
      }
    }
    throw new BadRequestException('No still was uploaded.');
  }

  /**
   * The request's first file part, buffered, with its oversize error made
   * honest. Everything the handler was told before the file came -- the
   * dimensions, usually -- rides with it, because the client's writer puts
   * its fields ahead of its files.
   */
  private async firstFile(req: MultipartRequest): Promise<{
    part: MultipartPart;
    buffer: Buffer;
    fields: Record<string, { value?: unknown } | undefined>;
  }> {
    const fields: Record<string, { value?: unknown } | undefined> = {};
    for await (const part of req.parts()) {
      Object.assign(fields, part.fields);
      if (part.type !== 'file') continue;
      // The plugin aborts the stream once the limit is passed and toBuffer()
      // throws. Left alone that surfaces as a bare 413 with a body nobody can
      // act on, which is what the client was showing.
      try {
        return { part, buffer: await part.toBuffer(), fields };
      } catch (error) {
        if (isTooLarge(error)) {
          throw new PayloadTooLargeException(
            `That file is larger than ${MediaService.maxBytes / (1024 * 1024)} MB.`,
          );
        }
        throw error;
      }
    }
    throw new BadRequestException('No file was uploaded.');
  }
}

/** A chunk envelope header as a positive integer, or nothing. */
function chunkHeader(raw: string | string[] | undefined): number | undefined {
  const value = Array.isArray(raw) ? raw[0] : raw;
  const parsed = Number(value);
  return Number.isInteger(parsed) && parsed >= 0 ? parsed : undefined;
}

/** @fastify/multipart's own oversize error, by code rather than by class. */
function isTooLarge(error: unknown): boolean {
  return (
    typeof error === 'object' &&
    error !== null &&
    'code' in error &&
    error.code === 'FST_REQ_FILE_TOO_LARGE'
  );
}

function numberField(
  fields: Record<string, { value?: unknown } | undefined>,
  name: string,
): number | undefined {
  const raw = fields[name]?.value;
  const value = Number(raw);
  return Number.isFinite(value) && value > 0 ? Math.round(value) : undefined;
}
