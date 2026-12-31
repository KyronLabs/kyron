import { discovery } from './vk-discovery';
import { requestVkPrepare, vkProvider } from './vk-music';
import { duruProvider } from './duru-music';
import { createReadStream } from 'node:fs';
import {
  NotFoundException,
  ServiceUnavailableException,
  StreamableFile,
} from '@nestjs/common';
import { availableMusic, remoteMusic, remoteMusicEnabled } from './music';
import { commonsProvider } from './commons-music';
import type { MusicProvider } from './music-provider';
import { SaveFolderDto } from './dto/save-folder.dto';
import {
  Body,
  Controller,
  Delete,
  Get,
  Header,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Put,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { FeedService } from './feed.service';
import { CreatePostDto } from './dto/create-post.dto';
import { CreateCommentDto } from './dto/create-comment.dto';
import { ReplyPolicyDto } from './dto/reply-policy.dto';
import { EditPostDto } from './dto/edit-post.dto';
import { ListCommentsDto } from './dto/list-comments.dto';
import { ListFeedDto } from './dto/list-feed.dto';
import { SearchPostsDto } from './dto/search-posts.dto';
import { VotePollDto } from './dto/vote-poll.dto';
import { RecordViewDto } from './dto/record-view.dto';
import { RecordImpressionsDto } from './dto/record-impressions.dto';
import { AuthGuard } from '../../common/guards/auth.guard';
import type { AuthRequest } from '../../common/types/auth-request';

const providers = new Map<string, MusicProvider>([
  ['commons', commonsProvider],
  ['duru', duruProvider],
  ['vk', vkProvider],
]);

@Controller('feed')
// Every route is guarded. Creating a post was previously open, and took the
// author from the request body, so any caller could post as any user simply by
// naming them. Reading was open too, which made the whole feed scrapeable
// without an account.
@UseGuards(AuthGuard)
export class FeedController {
  constructor(private readonly svc: FeedService) {}

  @Post('music/vk/discover')
  @Header('Cache-Control', 'private, no-store')
  async discoverVk(
    @Req() req: AuthRequest,
    @Body('term') term: unknown,
    @Body('cursor') cursor?: unknown,
    @Body('paged') paged?: unknown,
  ) {
    const result = await discovery.search(req.user.id, term, cursor);
    // Older builds decode the first response as a bare JSON array.
    return paged === true || cursor ? result : result.items;
  }

  // Prepare-request flow: a search-only hit has a stable VK id but no audio
  // until the worker prepares that exact document. This only prioritizes the
  // queue; playback/posting still require the verified ready track.
  @Post('music/vk/prepare')
  @Header('Cache-Control', 'private, no-store')
  prepareVk(@Body('id') id: unknown) {
    if (!remoteMusicEnabled()) throw new NotFoundException();
    const key = typeof id === 'string' ? id.trim() : '';
    if (!/^[1-9][0-9]{3,7}$/.test(key)) throw new NotFoundException();
    const result = requestVkPrepare(key);
    if (result.state === 'unknown') throw new NotFoundException();
    return result;
  }
  @Get('music/providers/:provider')
  @Header('Cache-Control', 'private, no-store')
  async searchMusic(
    @Param('provider') key: string,
    @Query('q') query?: string,
  ) {
    const provider = providers.get(key);
    if (!provider || !remoteMusicEnabled()) return [];
    try {
      const rows = await provider.search(
        typeof query === 'string' ? query : '',
      );
      return rows.map(
        ({ id, title, artist, credit, waveform, limit, provider, lrc }) => ({
          id,
          title,
          artist,
          credit,
          waveform,
          ...(provider === 'vk' ? { lrc } : {}),
          limit,
          provider,
        }),
      );
    } catch {
      throw new ServiceUnavailableException('Music catalogue unavailable.');
    }
  }

  @Get('music/providers/:provider/:id')
  @Header('Cache-Control', 'private, no-store')
  async providerTrack(@Param('provider') key: string, @Param('id') id: string) {
    const provider = providers.get(key);
    if (!provider || !remoteMusicEnabled()) throw new NotFoundException();
    try {
      const track = await provider.resolve(id);
      if (!track) throw new NotFoundException();
      return track;
    } catch (error) {
      if (error instanceof NotFoundException) throw error;
      throw new ServiceUnavailableException('Music catalogue unavailable.');
    }
  }

  @Get('music/:id/audio')
  audio(@Param('id') id: string) {
    const track = remoteMusic().find((item) => String(item.id) === id);
    if (!track) throw new NotFoundException();
    return new StreamableFile(createReadStream(`music/${track.id}.pcm`), {
      type: 'application/octet-stream',
      length: 2880000,
    });
  }

  @Get('music')
  music(@Query('q') query?: string, @Query('v') version?: string) {
    const term = typeof query === 'string' ? query.trim().toLowerCase() : '';
    const tracks =
      version === '3'
        ? [...availableMusic(), ...remoteMusic()]
        : availableMusic();
    return tracks.filter((track) =>
      `${track.title} ${track.artist}`.toLowerCase().includes(term),
    );
  }

  @Post('posts')
  create(@Req() req: AuthRequest, @Body() dto: CreatePostDto) {
    // The author is the verified token's subject, never a field of the body.
    //
    // Named field by field rather than spread, so nothing the body carries can
    // reach the service unless it is meant to. The cost of that is a field
    // going missing in silence, which is what happened to the poll: it was
    // validated, dropped here, and the post was written without it.
    return this.svc.createPost(req.user.id, {
      content: dto.content,
      media: dto.media,
      quotedPostId: dto.quotedPostId,
      replyPolicy: dto.replyPolicy,
      ...(dto.music && { music: dto.music }),
      note: dto.note,
      poll: dto.poll,
      topics: dto.topics,
      clientRequestId: dto.clientRequestId,
    });
  }

  @Get('recent')
  recent(@Req() req: AuthRequest, @Query() query: ListFeedDto) {
    return this.svc.listRecent(req.user.id, query.limit, query.cursor);
  }

  /** Vote in a post's poll. One vote per person, enforced by the database. */
  @Post('posts/:id/poll/vote')
  vote(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: VotePollDto,
  ) {
    return this.svc.voteOnPoll(req.user.id, id, body.optionId);
  }

  /** Take a vote back, while the poll is still open. */
  @Delete('posts/:id/poll/vote')
  retractVote(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.retractVote(req.user.id, id);
  }

  /** Post search: words, an account, a date range, an attachment kind. */
  @Get('search')
  searchPosts(@Req() req: AuthRequest, @Query() query: SearchPostsDto) {
    return this.svc.searchPosts(
      req.user.id,
      {
        q: query.q,
        from: query.from,
        after: query.after,
        before: query.before,
        has: query.has,
      },
      query.limit,
      query.cursor,
    );
  }

  /** Posts from the accounts you follow. The top bar's Following tab. */
  @Get('following')
  following(@Req() req: AuthRequest, @Query() query: ListFeedDto) {
    return this.svc.listFollowing(req.user.id, query.limit, query.cursor);
  }

  /**
   * Posts with a picture or a video, ranked, from people the reader does not
   * follow first. The grid on Explore.
   */
  @Get('explore')
  explore(@Req() req: AuthRequest, @Query() query: ListFeedDto) {
    return this.svc.listExplore(req.user.id, query.limit, query.cursor);
  }

  /** Posts carrying a video. The top bar's Videos tab. */
  @Get('videos')
  videos(@Req() req: AuthRequest, @Query() query: ListFeedDto) {
    return this.svc.listVideos(req.user.id, query.limit, query.cursor);
  }

  /** One account's posts -- what a profile screen's Posts tab reads. */
  @Get('users/:userId/posts')
  byAuthor(
    @Req() req: AuthRequest,
    @Param('userId', ParseUUIDPipe) userId: string,
    @Query() query: ListFeedDto,
  ) {
    return this.svc.listByAuthor(
      userId,
      req.user.id,
      query.limit,
      query.cursor,
      query.has,
    );
  }

  /** Your liked posts. Always your own -- there is no id in the path. */
  @Get('liked')
  liked(@Req() req: AuthRequest, @Query() query: ListFeedDto) {
    return this.svc.listLiked(req.user.id, query.limit, query.cursor);
  }

  @Get('folders')
  folders(@Req() req: AuthRequest) {
    return this.svc.folders(req.user.id);
  }

  @Post('folders')
  createFolder(@Req() req: AuthRequest, @Body() body: SaveFolderDto) {
    return this.svc.writeFolder(req.user.id, body.name);
  }

  @Patch('folders/:id')
  renameFolder(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: SaveFolderDto,
  ) {
    return this.svc.writeFolder(req.user.id, body.name, id);
  }

  @Delete('folders/:id')
  deleteFolder(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.svc.deleteFolder(req.user.id, id);
  }

  @Get('folders/:id/posts')
  folderPosts(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Query() query: ListFeedDto,
  ) {
    return this.svc.folderPosts(req.user.id, id, query.limit, query.cursor);
  }

  @Get('posts/:id/folder')
  currentFolder(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.svc.currentFolder(req.user.id, id);
  }

  @Put('posts/:id/folder/:folderId')
  filePost(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Param('folderId', ParseUUIDPipe) folderId: string,
  ) {
    return this.svc.filePost(req.user.id, id, folderId);
  }

  @Delete('posts/:id/folder')
  unfilePost(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.unfilePost(req.user.id, id);
  }

  /** Your saved posts. Saves are private, so likewise only ever your own. */
  @Get('saved')
  saved(@Req() req: AuthRequest, @Query() query: ListFeedDto) {
    return this.svc.listSaved(req.user.id, query.limit, query.cursor);
  }

  /** Your saved comments, each with the post it answers. Yours only. */
  @Get('saved/comments')
  savedComments(@Req() req: AuthRequest, @Query() query: ListFeedDto) {
    return this.svc.listSavedComments(req.user.id, query.limit, query.cursor);
  }

  /** One post on its own, for the screen that shows it with its thread. */
  @Get('posts/:id')
  post(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.getPost(id, req.user.id);
  }

  @Get('posts/:id/comments')
  comments(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Query() query: ListCommentsDto,
  ) {
    return this.svc.listComments(
      id,
      req.user.id,
      query.limit,
      query.cursor,
      query.sort ?? 'top',
    );
  }

  @Post('posts/:id/comments')
  addComment(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: CreateCommentDto,
  ) {
    // The author is the token's subject, exactly as it is for a post.
    return this.svc.addComment(
      id,
      req.user.id,
      dto.content,
      dto.parentId,
      dto.media,
      dto.clientRequestId,
      ...(dto.music != null ? [dto.music] : []),
    );
  }

  @Get('comments/:id/replies')
  replies(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Query() query: ListFeedDto,
  ) {
    return this.svc.listReplies(id, req.user.id, query.limit, query.cursor);
  }

  /**
   * One comment and everything under it, for the page a reply opens.
   *
   * Declared above the ':id' routes below it for the usual reason: a fixed
   * segment after a parameter is fine, but two parameterised routes at the
   * same depth are matched in declaration order.
   */
  @Get('comments/:id/thread')
  thread(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.commentThread(req.user.id, id);
  }

  @Put('comments/:id/like')
  likeComment(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.setCommentLike(req.user.id, id, true);
  }

  @Delete('comments/:id/like')
  unlikeComment(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.svc.setCommentLike(req.user.id, id, false);
  }

  @Put('comments/:id/save')
  saveComment(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.setCommentSaved(req.user.id, id, true);
  }

  @Delete('comments/:id/save')
  unsaveComment(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.svc.setCommentSaved(req.user.id, id, false);
  }

  @Delete('comments/:id')
  async removeComment(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    await this.svc.deleteComment(req.user.id, id);
    return { ok: true };
  }

  /**
   * Records that this reader opened the post, or how long they stayed.
   *
   * Called twice per read: once on the way in with no body, and once on the
   * way out carrying `dwellMs`. Reach is still one row per reader either way.
   */
  @Put('posts/:id/view')
  async view(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: RecordViewDto,
  ) {
    await this.svc.recordView(id, req.user.id, dto.dwellMs);
    return { ok: true };
  }

  /**
   * Posts that have been on the reader's screen in a feed. What For You uses
   * to move on from what somebody has already scrolled past; read by nothing
   * else, and never counted as a view.
   */
  @Post('impressions')
  async impressions(
    @Req() req: AuthRequest,
    @Body() dto: RecordImpressionsDto,
  ) {
    await this.svc.recordImpressions(req.user.id, dto.postIds);
    return { ok: true };
  }

  /** How a post is doing. Answers 404 to anyone but its author. */
  @Get('posts/:id/analytics')
  analytics(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.analytics(id, req.user.id);
  }

  @Put('posts/:id/like')
  like(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.setLiked(req.user.id, id, true);
  }

  @Delete('posts/:id/like')
  unlike(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.setLiked(req.user.id, id, false);
  }

  @Put('posts/:id/repost')
  repost(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.setReposted(req.user.id, id, true);
  }

  @Delete('posts/:id/repost')
  unrepost(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.setReposted(req.user.id, id, false);
  }

  /** The hashtags being used right now, most used first. */
  @Get('trending/tags')
  trending(@Req() req: AuthRequest, @Query() query: ListFeedDto) {
    return this.svc.trendingTags(req.user.id, query.limit);
  }

  /**
   * Posts by the people who follow a topic.
   *
   * Declared above `tags/:tag` only for readability -- the two prefixes cannot
   * collide -- and both above nothing that could swallow them.
   */
  @Get('topics/:slug')
  byTopic(
    @Req() req: AuthRequest,
    @Param('slug') slug: string,
    @Query() query: ListFeedDto,
  ) {
    return this.svc.listByTopic(slug, req.user.id, query.limit, query.cursor);
  }

  /** Posts carrying a hashtag. The tag may be given with or without its #. */
  @Get('tags/:tag')
  byHashtag(
    @Req() req: AuthRequest,
    @Param('tag') tag: string,
    @Query() query: ListFeedDto,
  ) {
    return this.svc.listByHashtag(tag, req.user.id, query.limit, query.cursor);
  }

  @Put('posts/:id/save')
  save(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.setSaved(req.user.id, id, true);
  }

  @Delete('posts/:id/save')
  unsave(@Req() req: AuthRequest, @Param('id', ParseUUIDPipe) id: string) {
    return this.svc.setSaved(req.user.id, id, false);
  }

  @Patch('posts/:id/reply-policy')
  replyPolicy(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: ReplyPolicyDto,
  ) {
    return this.svc.setReplyPolicy(req.user.id, id, dto.replyPolicy);
  }

  /** New words for your own post, in the minutes after it went out. */
  @Patch('posts/:id')
  edit(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: EditPostDto,
  ) {
    return this.svc.editPost(req.user.id, id, dto);
  }

  @Delete('posts/:id')
  async remove(
    @Req() req: AuthRequest,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    await this.svc.deletePost(req.user.id, id);
    return { ok: true };
  }
}
