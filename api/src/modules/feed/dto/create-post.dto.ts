import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsEnum,
  IsInt,
  IsIn,
  IsObject,
  Matches,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';
import { MediaKind, ReplyPolicy } from '@prisma/client';

import { IsStoredMediaUrl } from '../../../common/stored-media-url';

export class PostMediaDto {
  // Must be a URL this deployment served. Accepting an arbitrary one would let
  // a post embed anything from anywhere under our name, and hand a tracker a
  // view of everyone who scrolls past.
  @IsStoredMediaUrl()
  url!: string;

  @IsOptional()
  @IsEnum(MediaKind)
  kind?: MediaKind;

  // Carried so a list can reserve the right space before the bytes arrive.
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(20000)
  width?: number;

  /** How long a voice recording runs, in milliseconds. Capped at ten
   * minutes, which is the longest the composer will record. */
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(10 * 60 * 1000)
  durationMs?: number;

  /**
   * Loudness over time, 0-100, one value per waveform bar.
   *
   * Bounded on both the count and each value: it is drawn straight into a
   * row of bars, so an unbounded array is an unbounded row and a value
   * outside 0-100 is a bar taller than its container.
   */
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(256)
  @IsInt({ each: true })
  @Min(0, { each: true })
  @Max(100, { each: true })
  waveform?: number[];

  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(20000)
  height?: number;

  /**
   * A still from a video, uploaded beside it.
   *
   * Same rule as the attachment itself: it must be a URL this deployment
   * served, or a post could point a reader's device at anything.
   */
  @IsOptional()
  @IsStoredMediaUrl()
  thumbnailUrl?: string;

  @IsOptional()
  @IsString()
  @MaxLength(400)
  alt?: string;
}

export class CreatePollDto {
  /**
   * Between two and four answers. Bounded here so an unreasonable array never
   * reaches the service; the service checks the same thing, because it is also
   * the last point before rows are written.
   */
  @IsArray()
  @ArrayMinSize(2, { message: 'A poll needs at least two answers.' })
  @ArrayMaxSize(4, { message: 'A poll can have at most four answers.' })
  @IsString({ each: true })
  @MaxLength(80, { each: true })
  options!: string[];

  /** Five minutes to seven days. */
  @Type(() => Number)
  @IsInt()
  @Min(5)
  @Max(7 * 24 * 60)
  durationMinutes!: number;
}

export class PostNoteDto {
  @IsString()
  @MaxLength(160)
  title!: string;

  @IsString()
  @Matches(/\S/)
  @MaxLength(100000)
  body!: string;

  @IsIn([
    'classic',
    'sticky',
    'stationery',
    'aurora',
    'sunset',
    'midnight',
    'graphite',
    'pine',
    'lemon',
    'cream',
  ])
  paper!: string;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(12289)
  @IsInt({ each: true })
  @Min(0, { each: true })
  @Max(100161, { each: true })
  format?: number[];
}

export class CreatePostDto {
  @IsOptional()
  @IsObject()
  @ValidateNested()
  @Type(() => PostNoteDto)
  note?: PostNoteDto;

  @IsOptional()
  @IsString()
  @Matches(/^v1:(0:(?:[0-9]|1[0-5]):[01]|1:(?:[0-9]|1[0-5]):0)$/)
  music?: string;

  // Not IsNotEmpty: a post carrying only an image is a post. The service
  // rejects one that is empty *and* unattached.
  @IsString()
  @MaxLength(3000, { message: 'A post cannot exceed 3000 characters.' })
  content!: string;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(10, { message: 'A post can carry at most 10 attachments.' })
  @ValidateNested({ each: true })
  @Type(() => PostMediaDto)
  media?: PostMediaDto[];

  /** Set to quote another post. A repost without a quote is not a post. */
  @IsOptional()
  @IsUUID('4', { message: 'quotedPostId must be a post id.' })
  quotedPostId?: string;

  @IsOptional()
  @IsEnum(ReplyPolicy, { message: 'That is not a reply setting we recognise.' })
  replyPolicy?: ReplyPolicy;

  /**
   * Topic slugs the author filed this post under, from the catalogue the
   * composer offers. Slugs rather than ids, because a slug is what the client
   * already holds and what a topic screen is addressed by.
   */
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(3, { message: 'A post can be filed under at most 3 topics.' })
  @IsString({ each: true })
  @MaxLength(64, { each: true })
  topics?: string[];

  /** Attach a poll. The service enforces the answer count and duration. */
  @IsOptional()
  @ValidateNested()
  @Type(() => CreatePollDto)
  poll?: CreatePollDto;

  /**
   * The client's id for one send. A retry of the same send -- a timeout whose
   * answer may or may not have landed -- carries the same id and meets the
   * first post rather than a second one.
   */
  @IsOptional()
  @IsUUID('4', { message: 'clientRequestId must be a UUID.' })
  clientRequestId?: string;

  // authorId used to be accepted here. With the route unguarded that let any
  // caller post as any user by naming them in the body; the author now comes
  // from the verified token and cannot be supplied at all.
}
