import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';
import { BadRequestException, NotFoundException } from '@nestjs/common';
import { InterestKind, Prisma } from '@prisma/client';

import { InterestTaste, TasteSignal } from './interest-taste';
import { Test } from '@nestjs/testing';
import { ListFeedDto } from './dto/list-feed.dto';
import { FeedService, topGifts } from './feed.service';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { ModerationService } from '../moderation/moderation.service';
import { MediaService } from '../media/media.service';
import { MediaScanQueue } from '../media/media-scan-queue.service';
import {
  RankingCandidate,
  RankingService,
  RankingViewer,
} from './ranking.service';
import { DeliveryService } from '../push/delivery.service';
import { RecordingDelivery } from '../push/delivery.test-double';

/** One row in the shape the service selects. */
const row = (id: string, createdAt = new Date()) => ({
  id,
  content: `post ${id}`,
  createdAt,
  author: {
    id: 'author-1',
    name: 'Author',
    username: 'author',
    profile: { avatarUrl: 'https://example.test/a.png' },
  },
  replyPolicy: 'EVERYONE' as const,
  likeCount: 0,
  commentCount: 0,
  repostCount: 0,
  // Empty means the reader has not liked or saved it: the relation is filtered
  // to their own row, so at most one ever comes back.
  likes: [] as { id: string }[],
  saves: [] as { id: string }[],
  reposts: [] as { id: string }[],
  // Filtered to this reader too, and it carries the count rather than just
  // existing: ranking needs a first look told apart from a fourth.
  views: [] as { count: number; lastViewedAt?: Date }[],
  // Every time a feed has put it on this reader's screen, opened or not.
  impressions: [] as { count: number; lastAt: Date; prevAt: Date | null }[],
  topics: [] as { interestId: string }[],
  media: [] as never[],
  quotedPost: null,
  // Null unless a test puts the post in one: most posts go to the wall.
  community: null as {
    id: string;
    slug: string;
    name: string;
    avatarUrl: string | null;
  } | null,
});

const VIEWER = 'viewer-1';

type Row = ReturnType<typeof row>;

describe('FeedService', () => {
  // Typed so the awaited results are not `any`, which would let a wrong shape
  // through these assertions silently.
  const post = {
    create: jest.fn<Promise<Row>, [unknown]>(),
    findMany: jest.fn<Promise<Row[]>, [unknown]>(),
    findFirst: jest.fn<Promise<Record<string, unknown> | null>, [unknown]>(),
    findUnique: jest.fn<Promise<{ id: string } | null>, [unknown]>(),
    updateMany: jest.fn<Promise<{ count: number }>, [unknown]>(),
    update: jest.fn<Promise<Record<string, number>>, [unknown]>(),
  };

  /**
   * The argument of the last post.create, narrowed to the parts these tests
   * assert on.
   *
   * Prisma's own create type is a deep generic keyed off the model; naming
   * only the columns and selections under test says what is being checked
   * without dragging that in.
   */
  interface CreateArg {
    data: {
      media: { create: Record<string, unknown>[] };
      poll?: {
        create: {
          options: { create: { text: string; position: number }[] };
        };
      };
    };
    select: {
      media: { select: Record<string, boolean> };
      poll?: unknown;
    };
  }

  const lastCreate = () => post.create.mock.calls.at(-1)![0] as CreateArg;

  /** A comment row in the shape commentShape selects. */
  const commentRow = (id: string, parentId: string | null = null) => ({
    id,
    content: `comment ${id}`,
    createdAt: new Date(),
    parentId,
    authorId: 'author-1',
    author: {
      id: 'author-1',
      name: 'Author',
      username: 'author',
      profile: { avatarUrl: null },
    },
    _count: { replies: 0 },
  });

  type CommentRow = ReturnType<typeof commentRow>;

  const comment = {
    create: jest.fn<Promise<CommentRow>, [unknown]>(),
    findMany: jest.fn<Promise<CommentRow[]>, [unknown]>(),
    findFirst: jest.fn<
      Promise<{
        id?: string;
        parentId?: string | null;
        // Read on the way to a soft delete, so the post's counter can move
        // with the row: a soft delete gives nothing back to say which post.
        postId?: string;
      } | null>,
      [unknown]
    >(),
    findUnique: jest.fn<Promise<{ id: string } | null>, [unknown]>(),
    updateMany: jest.fn<Promise<{ count: number }>, [unknown]>(),
    count: jest.fn<Promise<number>, [unknown]>(),
  };

  const postView = {
    upsert: jest.fn<Promise<unknown>, [unknown]>(),
    count: jest.fn<Promise<number>, [unknown]>(),
    findMany: jest.fn<
      Promise<{ createdAt?: Date; post?: { authorId: string } }[]>,
      [unknown]
    >(),
  };

  const interestSignal = {
    findMany: jest.fn<
      Promise<TasteSignal[]>,
      [{ where: { createdAt: { gte: Date; lt: Date } } }]
    >(),
  };

  const hashtag = {
    upsert: jest.fn<Promise<{ id: string }>, [unknown]>(),
  };

  const block = {
    findFirst: jest.fn<Promise<{ id: string } | null>, [unknown]>(),
  };

  const follow = {
    findFirst: jest.fn<Promise<{ id: string } | null>, [unknown]>(),
    // Ranking asks who the reader follows.
    findMany: jest.fn<Promise<{ followingId: string }[]>, [unknown]>(),
  };

  const userInterest = {
    findMany: jest.fn<Promise<{ interestId: string }[]>, [unknown]>(),
  };

  const user = {
    findUnique: jest.fn<
      Promise<{ username: string | null } | null>,
      [unknown]
    >(),
  };

  /** Nothing blocked, muted or hidden unless a test says otherwise. */
  const moderation = {
    filtersFor: jest.fn(() =>
      Promise.resolve({
        blockedUserIds: [] as string[],
        mutedUserIds: [] as string[],
        mutedPostIds: [] as string[],
        hiddenPostIds: [] as string[],
        mutedPhrases: [] as string[],
      }),
    ),
    // Nobody is behind the strike gate unless a test says so.
    uploadGated: jest.fn(() => Promise.resolve(false)),
  };

  const relation = () => ({
    findMany: jest.fn<Promise<{ id: string; post: Row }[]>, [unknown]>(),
    findUnique: jest.fn<Promise<{ id: string } | null>, [unknown]>(),
    upsert: jest.fn<Promise<unknown>, [unknown]>(),
    // Answers how many rows it actually wrote, which is what the counters are
    // moved by. Defaulted to one so a test that does not care need not say.
    createMany: jest.fn<Promise<{ count: number }>, [unknown]>(() =>
      Promise.resolve({ count: 1 }),
    ),
    deleteMany: jest.fn<Promise<{ count: number }>, [unknown]>(() =>
      Promise.resolve({ count: 1 }),
    ),
    count: jest.fn<Promise<number>, [unknown]>(),
  });

  let postLike = relation();
  let postSave = relation();
  let repost = relation();

  /// Which communities the reader is in. Empty unless a test says otherwise:
  /// the home feed reads this to decide whose community posts belong in it.
  const communityMember = {
    findMany: jest.fn<Promise<{ communityId: string }[]>, [unknown]>(() =>
      Promise.resolve([]),
    ),
  };

  /** What the service under test told people, push included. */
  let delivery: RecordingDelivery;

  const service = async (extra: Record<string, unknown> = {}) => {
    const prisma: Record<string, unknown> = {
      post,
      postLike,
      postSave,
      comment,
      postView,
      interestSignal,
      hashtag,
      block,
      follow,
      user,
      userInterest,
      repost,
      communityMember,
      ...extra,
    };
    // The real client takes either an array of queries or a callback handed
    // an interactive client. The reply-face batch uses the first; the
    // engagement counters use the second, and both have to work or half the
    // service is untestable. The callback gets this same double, so a write
    // inside a transaction is recorded on the same spies as one outside.
    prisma.$transaction = (
      arg: Promise<unknown>[] | ((tx: unknown) => Promise<unknown>),
    ) => (typeof arg === 'function' ? arg(prisma) : Promise.all(arg));

    // The scan queue is only ever enqueued into; the specs below that pass
    // through a create read it to say a post or comment was queued.
    const scans = { enqueue: jest.fn(() => Promise.resolve()) };

    const moduleRef = await Test.createTestingModule({
      providers: [
        FeedService,
        RankingService,
        { provide: PrismaService, useValue: prisma },
        { provide: ModerationService, useValue: moderation },
        { provide: DeliveryService, useValue: delivery },
        { provide: MediaScanQueue, useValue: scans },
      ],
    }).compile();
    return moduleRef.get(FeedService);
  };

  beforeEach(() => {
    jest.resetAllMocks();
    delivery = new RecordingDelivery();
    postLike = relation();
    postSave = relation();
    repost = relation();
    // Ranking reads these on every feed request. Empty is the default: a
    // reader who follows nobody and has liked nothing still gets a feed.
    follow.findMany.mockResolvedValue([]);
    postLike.findMany.mockResolvedValue([]);
    userInterest.findMany.mockResolvedValue([]);
    interestSignal.findMany.mockResolvedValue([]);
    postView.findMany.mockResolvedValue([]);
    // In no communities unless a test joins one.
    communityMember.findMany.mockResolvedValue([]);
    moderation.filtersFor.mockResolvedValue({
      blockedUserIds: [],
      mutedUserIds: [],
      mutedPostIds: [],
      hiddenPostIds: [],
      mutedPhrases: [],
    });
  });

  describe('createPost', () => {
    it('accepts only bundled 30s music selections when enabled', async () => {
      const previous = process.env.KYRON_MUSIC_PREVIEW;
      try {
        const feed = await service();
        const music = 'v1:0:15:1';
        delete process.env.KYRON_MUSIC_PREVIEW;
        await expect(
          feed.createPost('u', { content: '', music }),
        ).rejects.toThrow('Invalid music attachment');
        process.env.KYRON_MUSIC_PREVIEW = 'true';
        for (const invalid of ['v1:0:16:1', 'v1:1:0:1', 'v1:2:0:0', 'url']) {
          await expect(
            feed.createPost('u', { content: '', music: invalid }),
          ).rejects.toThrow('Invalid music attachment');
        }
        expect(post.create).not.toHaveBeenCalled();
        const musicRow = { ...row('p1'), music };
        post.create.mockResolvedValue(musicRow);
        const saved = await feed.createPost('u', { content: '', music });
        expect(saved.music).toBe(music);
        expect(post.create).toHaveBeenCalledWith(
          expect.objectContaining({
            data: expect.objectContaining({ music }) as unknown,
          }),
        );
      } finally {
        if (previous === undefined) delete process.env.KYRON_MUSIC_PREVIEW;
        else process.env.KYRON_MUSIC_PREVIEW = previous;
      }
    });

    it('takes the author from its argument, never from the caller', async () => {
      // The route used to accept authorId in the body while unguarded, so any
      // caller could post as anyone. The author is now the token's subject and
      // there is no path for a request to influence it.
      post.create.mockResolvedValue(row('p1'));
      await (await service()).createPost('user-42', { content: 'hello' });

      expect(post.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({ authorId: 'user-42' }) as unknown,
        }),
      );
    });

    it('trims the content', async () => {
      post.create.mockResolvedValue(row('p1'));
      await (await service()).createPost('u', { content: '  padded  ' });

      expect(post.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({ content: 'padded' }) as unknown,
        }),
      );
    });

    it('flattens the author profile into the post', async () => {
      post.create.mockResolvedValue(row('p1'));
      const created = await (
        await service()
      ).createPost('u', { content: 'hi' });

      expect(created.author.avatarUrl).toBe('https://example.test/a.png');
    });
  });

  describe('idempotent sends', () => {
    // A v4 the client could have generated.
    const requestId = '5f0c9d4e-1111-4222-8333-444455556666';

    const raced = () =>
      new Prisma.PrismaClientKnownRequestError('Unique constraint failed', {
        code: 'P2002',
        clientVersion: 'test',
      });

    it('answers a repeated post send with the first post, not a second one', async () => {
      post.findFirst.mockResolvedValue(row('p1'));

      const created = await (
        await service()
      ).createPost('u', {
        content: 'hello',
        clientRequestId: requestId,
      });

      expect(created.id).toBe('p1');
      expect(post.create).not.toHaveBeenCalled();
    });

    it('does not look for a send id the client never sent', async () => {
      post.create.mockResolvedValue(row('p1'));
      await (await service()).createPost('u', { content: 'hello' });

      expect(post.findFirst).not.toHaveBeenCalled();
    });

    it('answers a send that lost the race for its own id with the post that won', async () => {
      post.findFirst
        .mockResolvedValueOnce(null)
        .mockResolvedValueOnce(row('p1'));
      post.create.mockRejectedValue(raced());

      const created = await (
        await service()
      ).createPost('u', {
        content: 'hello',
        clientRequestId: requestId,
      });

      expect(created.id).toBe('p1');
    });

    it('answers a repeated reply with the first comment', async () => {
      comment.findFirst.mockResolvedValue(commentRow('c1'));
      post.findUnique.mockResolvedValue({
        id: 'p1',
        authorId: 'u9',
      } as unknown as { id: string });

      const reply = await (
        await service()
      ).addComment('p1', 'u', 'hi', undefined, [], requestId);

      expect(reply.id).toBe('c1');
      expect(comment.create).not.toHaveBeenCalled();
    });

    it('answers a reply that lost the race for its own id with the comment that won', async () => {
      post.findFirst.mockResolvedValue({
        authorId: 'u9',
        replyPolicy: 'EVERYONE',
        content: '',
      });
      comment.findFirst
        .mockResolvedValueOnce(null)
        .mockResolvedValueOnce(commentRow('c1'));
      comment.create.mockRejectedValue(raced());

      const reply = await (
        await service()
      ).addComment('p1', 'u', 'hi', undefined, [], requestId);

      expect(reply.id).toBe('c1');
    });
  });

  describe('listRecent', () => {
    /** The `where` the ranking pool was read with. */
    const listedWhere = async () => {
      post.findMany.mockResolvedValue([]);
      await (await service()).listRecent(VIEWER);
      const [args] = post.findMany.mock.calls[0] as [
        { where: Record<string, unknown> },
      ];
      return args.where;
    };

    it('excludes soft-deleted posts', async () => {
      expect((await listedWhere()).deletedAt).toBeNull();
    });

    it('shows only wall posts to a reader in no communities', async () => {
      communityMember.findMany.mockResolvedValue([]);

      // A community post was written into a named place with its own members.
      // Pushing it at everybody is what makes people stop posting in them.
      expect((await listedWhere()).OR).toEqual([{ communityId: null }]);
    });

    it("includes posts from the reader's own communities", async () => {
      // And hiding them from the members too is what made joining a community
      // mean remembering to go and look at it.
      communityMember.findMany.mockResolvedValue([
        { communityId: 'c1' },
        { communityId: 'c2' },
      ]);

      expect((await listedWhere()).OR).toEqual([
        { communityId: null },
        { communityId: { in: ['c1', 'c2'] } },
      ]);
    });

    it('keeps them out of Following too, which is the other half of Home', async () => {
      user.findUnique.mockResolvedValueOnce({
        communityPostsInHome: false,
      } as never);
      follow.findMany.mockResolvedValue([] as never);
      post.findMany.mockResolvedValue([]);

      await (await service()).listFollowing(VIEWER);

      const [args] = post.findMany.mock.calls[0] as [
        { where: Record<string, unknown> },
      ];
      expect(args.where.communityId).toBeNull();
    });

    it('keeps community posts out when the reader asked for that', async () => {
      // Settings, Communities: their posts stay in Communities.
      user.findUnique.mockResolvedValueOnce({
        communityPostsInHome: false,
      } as never);
      communityMember.findMany.mockResolvedValue([{ communityId: 'c1' }]);

      expect((await listedWhere()).OR).toEqual([{ communityId: null }]);
    });

    it('asks only for the communities this reader is in', async () => {
      communityMember.findMany.mockResolvedValue([{ communityId: 'c1' }]);
      await listedWhere();

      expect(communityMember.findMany).toHaveBeenCalledWith(
        expect.objectContaining({ where: { userId: VIEWER } }),
      );
    });

    it('carries the community on every post it returns', async () => {
      // Without it a community post in the home feed reads as somebody
      // posting to everybody.
      const community = {
        id: 'c1',
        slug: 'gardeners',
        name: 'Gardeners',
        avatarUrl: null,
      };
      post.findMany.mockResolvedValue([{ ...row('p1'), community }]);

      const page = await (await service()).listRecent(VIEWER);

      expect(page.items[0].community).toEqual(community);
    });

    it('leaves the community null on a post to the wall', async () => {
      post.findMany.mockResolvedValue([{ ...row('p1'), community: null }]);

      const page = await (await service()).listRecent(VIEWER);

      expect(page.items[0].community).toBeNull();
    });

    it('reads a pool to rank, not a page to return', async () => {
      // The rows the query asks for are candidates. Taking exactly one page
      // would mean ranking whatever twenty happened to be newest, which is
      // the ordering this replaces.
      post.findMany.mockResolvedValue([]);
      await (await service()).listRecent(VIEWER, 20);

      expect(post.findMany).toHaveBeenCalledWith(
        expect.objectContaining({ take: FeedService.candidatePool }),
      );
    });

    it('bounds the pool by size, never by age', async () => {
      // It was the newest four hundred of the last fourteen days, which on a
      // network writing a couple of posts a day was about twenty: For You
      // held nineteen posts and ended, and nothing older could reach it.
      post.findMany.mockResolvedValue([]);
      await (await service()).listRecent(VIEWER);

      const [args] = post.findMany.mock.calls[0] as [
        {
          where: { createdAt?: { gte?: Date; lte?: Date } };
          take: number;
        },
      ];
      expect(args.where.createdAt?.gte).toBeUndefined();
      expect(args.take).toBe(FeedService.candidatePool);
    });

    it('returns a page and a cursor that carries the session', async () => {
      post.findMany.mockResolvedValue([row('a'), row('b'), row('c')]);
      const page = await (await service()).listRecent(VIEWER, 2);

      expect(page.items).toHaveLength(2);
      // Not a post id: a ranking is recomputed per request, so an id names a
      // position that may not exist next time. The cursor carries the seed
      // and the offset instead.
      // And the moment the session began, which every later page is ranked
      // as of.
      expect(page.nextCursor).toMatch(/^r\d+-2-\d+$/);
    });

    it('writes a cursor the feed endpoint accepts back', async () => {
      // The shape test above passed for eleven days while the endpoint's own
      // validation refused this exact cursor, and For You stopped at twenty
      // posts. So: the cursor this writes, through the class that guards it.
      post.findMany.mockResolvedValue([row('a'), row('b'), row('c')]);
      const page = await (await service()).listRecent(VIEWER, 2);

      const query = plainToInstance(ListFeedDto, {
        cursor: page.nextCursor,
        limit: '2',
      });
      expect(await validate(query)).toEqual([]);
    });

    it('reports no cursor once the pool is exhausted', async () => {
      post.findMany.mockResolvedValue([row('a'), row('b')]);
      const page = await (await service()).listRecent(VIEWER, 2);

      expect(page.items).toHaveLength(2);
      expect(page.nextCursor).toBeNull();
    });

    it('continues the same ranking on the next page', async () => {
      const rows = [row('a'), row('b'), row('c'), row('d')];
      post.findMany.mockResolvedValue(rows);

      const svc = await service();
      const first = await svc.listRecent(VIEWER, 2);
      const second = await svc.listRecent(VIEWER, 2, first.nextCursor!);

      const seen = [...first.items, ...second.items].map((i) => i.id);
      // The seed travels in the cursor, so page two continues page one
      // rather than reshuffling and repeating a post.
      expect(new Set(seen).size).toBe(seen.length);
    });

    it('gives two sessions different orders from the same posts', async () => {
      // The complaint this answers: the same posts in the same sequence every
      // time. Enough candidates that a difference is not chance.
      const rows = Array.from({ length: 40 }, (_, i) => row(`p${i}`));
      post.findMany.mockResolvedValue(rows);

      const svc = await service();
      const runs = await Promise.all(
        Array.from({ length: 6 }, () => svc.listRecent(VIEWER, 10)),
      );
      const orders = new Set(
        runs.map((page) => page.items.map((i) => i.id).join(',')),
      );

      expect(orders.size).toBeGreaterThan(1);
    });

    it('takes an unreadable cursor as a fresh start, not an error', async () => {
      // A stale client should get a feed, not a 400.
      post.findMany.mockResolvedValue([row('a')]);

      await expect(
        (await service()).listRecent(VIEWER, 20, 'nonsense'),
      ).resolves.toMatchObject({
        items: [expect.objectContaining({ id: 'a' })],
      });
    });
  });

  describe('viewer state on a post', () => {
    it("reports a post the reader has liked, and the post's total", async () => {
      post.findMany.mockResolvedValue([
        {
          ...row('a'),
          likeCount: 7,
          commentCount: 2,
          repostCount: 1,
          likes: [{ id: 'like-1' }],
        },
      ]);
      const page = await (await service()).listRecent(VIEWER, 20);

      expect(page.items[0].likes).toBe(7);
      expect(page.items[0].comments).toBe(2);
      expect(page.items[0].reposts).toBe(1);
      expect(page.items[0].likedByViewer).toBe(true);
      expect(page.items[0].savedByViewer).toBe(false);
    });

    it('scopes the like and save relations to the reader', async () => {
      // Without the filter every post would come back carrying everyone's
      // likes, and the reader's own flag would be "did anybody like this".
      post.findMany.mockResolvedValue([row('p1')]);
      await (await service()).listRecent(VIEWER, 20);

      // The second query: the first ranks, this one loads what is shown.
      const args = post.findMany.mock.calls[1][0] as {
        select: {
          likes: { where: { userId: string } };
          saves: { where: { userId: string } };
        };
      };
      expect(args.select.likes.where).toEqual({ userId: VIEWER });
      expect(args.select.saves.where).toEqual({ userId: VIEWER });
    });

    it('ranks on a narrow projection and loads the post only for the page', async () => {
      // Selecting the whole post shape for all four hundred candidates and
      // throwing away three hundred and eighty of them made this the slowest
      // thing the app does -- 69ms uncontended against 4ms for a profile, and
      // 550ms at sixteen concurrent readers, on the screen that opens first.
      post.findMany.mockResolvedValue([row('p1')]);
      await (await service()).listRecent(VIEWER, 20);

      const ranking = post.findMany.mock.calls[0][0] as {
        take: number;
        select: Record<string, unknown>;
      };
      expect(ranking.take).toBe(FeedService.candidatePool);
      // What scoring needs.
      expect(Object.keys(ranking.select).sort()).toEqual([
        'authorId',
        'commentCount',
        'createdAt',
        'demotedAt',
        'hashtags',
        'id',
        'impressions',
        'likeCount',
        'repostCount',
        'topics',
        'views',
      ]);
      // And nothing that only a rendered post needs -- nor a relation
      // `_count`, which Prisma compiles into an unfiltered GROUP BY over the
      // whole of PostLike and joins to the page.
      for (const heavy of [
        'media',
        'quotedPost',
        'poll',
        'author',
        'likes',
        '_count',
      ]) {
        expect(ranking.select[heavy]).toBeUndefined();
      }
    });

    it('keeps the ranked order the second query does not preserve', async () => {
      // `IN` answers in whatever order it likes, and the ordering is the
      // entire point of this endpoint.
      post.findMany
        .mockResolvedValueOnce([row('a'), row('b'), row('c')])
        .mockResolvedValueOnce([row('c'), row('a'), row('b')]);

      const page = await (await service()).listRecent(VIEWER, 20);
      const ranked = (
        post.findMany.mock.calls[1][0] as { where: { id: { in: string[] } } }
      ).where.id.in;

      expect(page.items.map((item) => item.id)).toEqual(ranked);
    });

    it('does not ask for a page when nothing was ranked', async () => {
      post.findMany.mockResolvedValue([]);

      const page = await (await service()).listRecent(VIEWER, 20);

      expect(page.items).toEqual([]);
      expect(post.findMany).toHaveBeenCalledTimes(1);
    });
  });

  describe('listByAuthor', () => {
    it('filters to that author and still excludes deleted posts', async () => {
      post.findMany.mockResolvedValue([]);
      await (await service()).listByAuthor('author-9', VIEWER, 20);

      expect(post.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: {
            authorId: 'author-9',
            deletedAt: null,
            author: { status: { not: 'BANNED' } },
            // Held posts are spelled here, since this listing skips
            // withFilters; the viewer sees none of them.
            AND: [{ OR: [{ heldAt: null }, { authorId: VIEWER }] }],
          },
        }),
      );
    });
  });

  describe('setLiked', () => {
    /** The `data` of the last post.update, which is where a counter moves. */
    const counterMove = () =>
      (post.update.mock.calls.at(-1)?.[0] as { data: Record<string, unknown> })
        .data;

    it('writes the row only when it is not already there', async () => {
      // `createMany({ skipDuplicates: true })` rather than an upsert, because
      // its answer says whether a row was written -- and that is what the
      // counter moves by. An upsert cannot tell a first tap from a second.
      post.findFirst.mockResolvedValue({ id: 'p1' });
      post.update.mockResolvedValue({ likeCount: 1 });
      await (await service()).setLiked(VIEWER, 'p1', true);

      expect(postLike.createMany).toHaveBeenCalledWith(
        expect.objectContaining({
          data: { userId: VIEWER, postId: 'p1' },
          skipDuplicates: true,
        }),
      );
    });

    it('adds nothing on a double tap', async () => {
      // The row was already there, so nothing was written and nothing counted.
      post.findFirst.mockResolvedValue({ id: 'p1' });
      post.update.mockResolvedValue({ likeCount: 1 });
      postLike.createMany.mockResolvedValue({ count: 0 });

      await (await service()).setLiked(VIEWER, 'p1', true);

      expect(counterMove()).toEqual({ likeCount: { increment: 0 } });
    });

    it('takes one off only when a row was actually removed', async () => {
      post.findFirst.mockResolvedValue({ id: 'p1' });
      post.update.mockResolvedValue({ likeCount: 0 });
      postLike.deleteMany.mockResolvedValue({ count: 0 });

      await (await service()).setLiked(VIEWER, 'p1', false);

      expect(counterMove()).toEqual({ likeCount: { increment: -0 } });
    });

    it('returns the count the post now carries', async () => {
      post.findFirst.mockResolvedValue({ id: 'p1' });
      post.update.mockResolvedValue({ likeCount: 4 });

      await expect(
        (await service()).setLiked(VIEWER, 'p1', true),
      ).resolves.toEqual({ liked: true, likes: 4 });
    });

    it('never reports a negative, whatever the column says', async () => {
      // A negative would be a real bug and belongs in the database where it
      // can be seen and recounted -- but it is not a number to show anybody.
      post.findFirst.mockResolvedValue({ id: 'p1' });
      post.update.mockResolvedValue({ likeCount: -2 });

      await expect(
        (await service()).setLiked(VIEWER, 'p1', false),
      ).resolves.toEqual({ liked: false, likes: 0 });
    });

    it('tells the author with the post in the push, so a tap opens it', async () => {
      // It used to carry only the kind, and the app could do no better than
      // open the notifications page.
      post.findFirst.mockResolvedValue({ id: 'p1', authorId: 'author' });
      post.update.mockResolvedValue({ likeCount: 1 });
      postLike.createMany.mockResolvedValue({ count: 1 });

      await (await service()).setLiked(VIEWER, 'p1', true);

      expect(delivery.told).toHaveLength(1);
      expect(delivery.told[0].userIds).toEqual(['author']);
      // The push itself -- who, which post, the data a tap opens -- is
      // ActivityPushService's, worked out after this answers.
      expect(delivery.activities).toEqual([
        {
          userId: 'author',
          activity: { kind: 'like', actorId: VIEWER, postId: 'p1' },
        },
      ]);
    });

    it('refuses to like a post that is deleted or missing', async () => {
      post.findFirst.mockResolvedValue(null);

      await expect(
        (await service()).setLiked(VIEWER, 'gone', true),
      ).rejects.toThrow(NotFoundException);
      expect(postLike.createMany).not.toHaveBeenCalled();
    });
  });

  describe('listExplore', () => {
    const HOUR = 3_600_000;
    const candidate = (
      id: string,
      authorId: string,
      hoursAgo: number,
      likes = 0,
    ) =>
      ({
        ...row(id, new Date(Date.now() - hoursAgo * HOUR)),
        authorId,
        likeCount: likes,
      }) as unknown as Row;

    it('asks for picture and video posts that are not the reader’s own', async () => {
      post.findMany.mockResolvedValueOnce([]);
      follow.findMany.mockResolvedValue([]);
      await (await service()).listExplore(VIEWER, 20);

      const where = (post.findMany.mock.calls[0][0] as { where: unknown })
        .where;
      expect(where).toEqual(
        expect.objectContaining({
          deletedAt: null,
          NOT: [{ authorId: VIEWER }],
          media: { some: { kind: { in: ['IMAGE', 'VIDEO'] } } },
        }),
      );
    });

    it('puts strangers before the people the reader follows, best first', async () => {
      // Explore is for finding; the people they follow are already in Home.
      post.findMany
        .mockResolvedValueOnce([
          candidate('followed-hit', 'friend', 1, 50),
          candidate('stranger-new', 'stranger', 1, 0),
          candidate('stranger-hit', 'stranger', 30, 40),
          candidate('stranger-old', 'stranger', 300, 0),
        ])
        .mockImplementationOnce((args: unknown) => {
          const ids = (args as { where: { id: { in: string[] } } }).where.id.in;
          // Out of order on purpose: the page keeps the ranking's order.
          return Promise.resolve([...ids].reverse().map((id) => row(id)));
        });
      follow.findMany.mockResolvedValue([{ followingId: 'friend' }]);

      const page = await (await service()).listExplore(VIEWER, 20);

      expect(page.items.map((p) => p.id)).toEqual([
        'stranger-hit',
        'stranger-new',
        'stranger-old',
        'followed-hit',
      ]);
      expect(page.nextCursor).toBeNull();
    });

    it('pages against the clock of the first page, so nothing reshuffles', async () => {
      const pool = Array.from({ length: 5 }, (_, i) =>
        candidate(`p${i}`, 'stranger', i + 1),
      );
      post.findMany
        .mockResolvedValueOnce(pool)
        .mockImplementationOnce((args: unknown) =>
          Promise.resolve(
            (args as { where: { id: { in: string[] } } }).where.id.in.map(
              (id) => row(id),
            ),
          ),
        );
      follow.findMany.mockResolvedValue([]);

      const first = await (await service()).listExplore(VIEWER, 2);
      expect(first.items.map((p) => p.id)).toEqual(['p0', 'p1']);
      expect(first.nextCursor).toMatch(/^r\d+-2$/);
      expect(
        await validate(
          plainToInstance(ListFeedDto, { cursor: first.nextCursor }),
        ),
      ).toEqual([]);

      post.findMany
        .mockResolvedValueOnce(pool)
        .mockImplementationOnce((args: unknown) =>
          Promise.resolve(
            (args as { where: { id: { in: string[] } } }).where.id.in.map(
              (id) => row(id),
            ),
          ),
        );
      const second = await (
        await service()
      ).listExplore(VIEWER, 2, first.nextCursor!);
      expect(second.items.map((p) => p.id)).toEqual(['p2', 'p3']);
      // Same minute carried forward.
      expect(second.nextCursor?.split('-')[0]).toBe(
        first.nextCursor?.split('-')[0],
      );
    });

    it('scores a reply or a repost above a like, and newness above nothing', () => {
      const now = Date.now();
      const at = new Date(now - 10 * HOUR);
      const base = {
        createdAt: at,
        likeCount: 0,
        commentCount: 0,
        repostCount: 0,
      };
      expect(
        FeedService.exploreScore({ ...base, commentCount: 1 }, now),
      ).toBeGreaterThan(
        FeedService.exploreScore({ ...base, likeCount: 1 }, now),
      );
      expect(
        FeedService.exploreScore({ ...base, createdAt: new Date(now) }, now),
      ).toBeGreaterThan(FeedService.exploreScore(base, now));
    });
  });

  describe('listSaved', () => {
    it("reads only the reader's own saves, newest first", async () => {
      postSave.findMany.mockResolvedValue([]);
      await (await service()).listSaved(VIEWER, 20);

      expect(postSave.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: {
            userId: VIEWER,
            // A banned account's posts leave the list too.
            post: { deletedAt: null, author: { status: { not: 'BANNED' } } },
          },
          orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
        }),
      );
    });

    it('cursors on the save, not on the post', async () => {
      // The list is ordered by when you saved, so a post-id cursor would point
      // into a different ordering and skip or repeat rows.
      postSave.findMany.mockResolvedValue([
        { id: 'save-a', post: row('p1') },
        { id: 'save-b', post: row('p2') },
        { id: 'save-c', post: row('p3') },
      ]);
      const page = await (await service()).listSaved(VIEWER, 2);

      expect(page.items.map((i) => i.id)).toEqual(['p1', 'p2']);
      expect(page.nextCursor).toBe('save-b');
    });

    it('answers 404 for a cursor that no longer exists', async () => {
      postSave.findUnique.mockResolvedValue(null);

      await expect(
        (await service()).listSaved(VIEWER, 20, 'gone'),
      ).rejects.toThrow(NotFoundException);
      expect(postSave.findMany).not.toHaveBeenCalled();
    });
  });

  describe('addComment', () => {
    it('keeps a comment to four attachments while a post takes ten', async () => {
      await expect(
        (await service()).addComment(
          'p1',
          'u',
          'look',
          undefined,
          Array.from({ length: FeedService.maxCommentMedia + 1 }, () => ({
            url: 'https://example.test/a.jpg',
          })),
        ),
      ).rejects.toThrow(BadRequestException);
      expect(FeedService.maxCommentMedia).toBeLessThan(FeedService.maxMedia);
    });

    it('takes the author from its argument and trims the content', async () => {
      post.findFirst.mockResolvedValue({
        authorId: 'user-9',
        replyPolicy: 'EVERYONE',
        content: '',
      });
      comment.create.mockResolvedValue(commentRow('c1'));
      await (await service()).addComment('p1', 'user-9', '  hi  ');

      expect(comment.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({
            postId: 'p1',
            authorId: 'user-9',
            content: 'hi',
            parentId: null,
          }) as unknown,
        }),
      );
    });

    it('hangs a reply under the comment it was written under', async () => {
      post.findFirst.mockResolvedValue({
        authorId: 'u',
        replyPolicy: 'EVERYONE',
        content: '',
      });
      // The comment being replied to is itself a reply, under 'top'. The
      // reply belongs to it, not beside it under 'top': re-hanging it there
      // is what addressed replies to the wrong person.
      comment.findFirst
        .mockResolvedValueOnce({ id: 'c2', parentId: 'top' })
        .mockResolvedValueOnce({ id: 'c2', parentId: 'top' })
        .mockResolvedValueOnce({ id: 'top', parentId: null });
      comment.create.mockResolvedValue(commentRow('c3', 'c2'));

      await (await service()).addComment('p1', 'u', 'nested', 'c2');

      expect(comment.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({ parentId: 'c2' }) as unknown,
        }),
      );
    });

    it('stops nesting at the depth the thread reader can walk', async () => {
      post.findFirst.mockResolvedValue({
        authorId: 'u',
        replyPolicy: 'EVERYONE',
        content: '',
      });
      // A chain past what the reader walks: d9 <- d8 <- ... <- d0, so a reply
      // under d9 would sit at depth 10 and never be drawn.
      const depth = FeedService.maxThreadDepth + 2;
      const parentOf: Record<string, string | null> = { d0: null };
      for (let i = 1; i < depth; i++) parentOf[`d${i}`] = `d${i - 1}`;

      comment.findFirst.mockImplementation((args: unknown) => {
        const id = (args as { where: { id: string } }).where.id;
        return Promise.resolve({ id, parentId: parentOf[id] ?? null });
      });
      comment.create.mockResolvedValue(commentRow('new', 'd7'));

      await (await service()).addComment('p1', 'u', 'deep', `d${depth - 1}`);

      // Clamped to the deepest ancestor a new child still fits under, so the
      // reply lands as close to where it was aimed as the walk allows rather
      // than back at the top of the thread.
      expect(comment.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({ parentId: 'd7' }) as unknown,
        }),
      );
    });

    it('refuses a parent comment that belongs to another post', async () => {
      // Scoped by postId, so an id lifted from a different thread matches
      // nothing rather than being grafted on.
      post.findFirst.mockResolvedValue({
        authorId: 'u',
        replyPolicy: 'EVERYONE',
        content: '',
      });
      comment.findFirst.mockResolvedValue(null);

      await expect(
        (await service()).addComment('p1', 'u', 'hi', 'elsewhere'),
      ).rejects.toThrow(NotFoundException);
      expect(comment.create).not.toHaveBeenCalled();
    });

    it('refuses to comment on a post that is deleted or missing', async () => {
      post.findFirst.mockResolvedValue(null);

      await expect(
        (await service()).addComment('gone', 'u', 'hi'),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('listComments', () => {
    it('reads the top comments first, top level only', async () => {
      post.findFirst.mockResolvedValue({ id: 'p1' });
      comment.findMany.mockResolvedValue([]);
      await (await service()).listComments('p1', VIEWER, 20);

      expect(comment.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: {
            postId: 'p1',
            parentId: null,
            deletedAt: null,
            // A held comment waits for its person -- who alone still sees it.
            OR: [{ heldAt: null }, { authorId: VIEWER }],
            // Nor anything by a banned account.
            author: { status: { not: 'BANNED' } },
          },
          // The most liked, then the most answered, then the first there.
          orderBy: [
            { likes: { _count: 'desc' } },
            { replies: { _count: 'desc' } },
            { createdAt: 'asc' },
            { id: 'asc' },
          ],
          skip: 0,
        }),
      );
    });

    it('pages top comments by position, since likes move them', async () => {
      post.findFirst.mockResolvedValue({ id: 'p1' });
      comment.findMany.mockResolvedValue(
        ['c1', 'c2', 'c3'].map((id) => commentRow(id)),
      );
      const first = await (await service()).listComments('p1', VIEWER, 2);
      expect(first.nextCursor).toBe('t2');

      comment.findMany.mockResolvedValue([commentRow('c3')]);
      await (await service()).listComments('p1', VIEWER, 2, 't2');
      // The page itself; the reply faces read after it are another query.
      expect(comment.findMany).toHaveBeenCalledWith(
        expect.objectContaining({ skip: 2, cursor: undefined, take: 3 }),
      );
    });

    it('reads recent comments newest first', async () => {
      post.findFirst.mockResolvedValue({ id: 'p1' });
      comment.findMany.mockResolvedValue([]);
      await (
        await service()
      ).listComments('p1', VIEWER, 20, undefined, 'recent');

      expect(comment.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
        }),
      );
    });

    it('marks the reader own comments so they can delete them', async () => {
      post.findFirst.mockResolvedValue({ id: 'p1' });
      comment.findMany.mockResolvedValue([
        commentRow('c1'),
        { ...commentRow('c2'), authorId: VIEWER },
      ]);

      const page = await (await service()).listComments('p1', VIEWER, 20);

      expect(page.items.map((c) => c.mine)).toEqual([false, true]);
    });
  });

  describe('deleteComment', () => {
    it('soft deletes, scoped to the author', async () => {
      comment.findFirst.mockResolvedValue({ postId: 'p1' });
      comment.updateMany.mockResolvedValue({ count: 1 });
      await (await service()).deleteComment('user-1', 'c1');

      expect(comment.updateMany).toHaveBeenCalledWith({
        where: { id: 'c1', authorId: 'user-1', deletedAt: null },
        data: { deletedAt: expect.any(Date) as unknown },
      });
    });

    it('takes the comment off the number as well as out of the list', async () => {
      // The `_count` this replaced counted soft-deleted rows, so a post could
      // say five comments and show four.
      comment.findFirst.mockResolvedValue({ postId: 'p1' });
      comment.updateMany.mockResolvedValue({ count: 1 });

      await (await service()).deleteComment('user-1', 'c1');

      expect(post.update).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { id: 'p1' },
          data: { commentCount: { decrement: 1 } },
        }),
      );
    });

    it('does not double count two taps on delete', async () => {
      // The second finds nothing left to soft delete, so nothing comes off.
      comment.findFirst.mockResolvedValue({ postId: 'p1' });
      comment.updateMany.mockResolvedValue({ count: 0 });

      await (await service()).deleteComment('user-1', 'c1');

      expect(post.update).not.toHaveBeenCalled();
    });

    it("reports not found for someone else's comment", async () => {
      comment.findFirst.mockResolvedValue(null);
      comment.updateMany.mockResolvedValue({ count: 0 });

      await expect(
        (await service()).deleteComment('someone-else', 'c1'),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('recordView', () => {
    /** The single argument the service passed to upsert. */
    const upserted = () =>
      postView.upsert.mock.calls[0][0] as {
        where: unknown;
        create: Record<string, unknown>;
        update: Record<string, unknown>;
      };

    it('counts a reader once, however many times they open it', async () => {
      post.findFirst.mockResolvedValue({ authorId: 'someone-else' });
      await (await service()).recordView('p1', VIEWER);

      // One row per person: reach is the number of rows, so an upsert on the
      // pair is what keeps a reader who refreshes from counting twice.
      expect(upserted().where).toEqual({
        postId_viewerId: { postId: 'p1', viewerId: VIEWER },
      });
    });

    it('counts the opens on the row it already had', async () => {
      // Ranking has to tell a glance apart from a fourth read, and the update
      // used to be `{}` -- every open after the first was thrown away.
      post.findFirst.mockResolvedValue({ authorId: 'someone-else' });
      await (await service()).recordView('p1', VIEWER);

      expect(upserted().update).toMatchObject({ count: { increment: 1 } });
    });

    it("does not count the author's own opens as reach", async () => {
      post.findFirst.mockResolvedValue({ authorId: VIEWER });
      await (await service()).recordView('p1', VIEWER);

      expect(postView.upsert).not.toHaveBeenCalled();
    });

    it('adds time to the row without adding an open', async () => {
      // The dwell report is the second half of one read, not another one.
      post.findFirst.mockResolvedValue({ authorId: 'someone-else' });
      await (await service()).recordView('p1', VIEWER, 12_000);

      expect(upserted().update).toMatchObject({
        dwellMs: { increment: 12_000 },
      });
      expect(upserted().update).not.toHaveProperty('count');
    });

    it('clamps a dwell a phone in somebody pocket would claim', async () => {
      post.findFirst.mockResolvedValue({ authorId: 'someone-else' });
      await (await service()).recordView('p1', VIEWER, 9 * 60 * 60_000);

      expect(upserted().update).toMatchObject({
        dwellMs: { increment: FeedService.dwellCeilingMs },
      });
    });

    it('refuses a negative dwell rather than crediting it', async () => {
      post.findFirst.mockResolvedValue({ authorId: 'someone-else' });
      await (await service()).recordView('p1', VIEWER, -5000);

      expect(upserted().update).toMatchObject({ dwellMs: { increment: 0 } });
    });

    it('still records one read when only the dwell arrives', async () => {
      // The open request can be dropped. The row it would have made is still
      // one read, so the dwell creates it as one rather than as zero.
      post.findFirst.mockResolvedValue({ authorId: 'someone-else' });
      await (await service()).recordView('p1', VIEWER, 9_000);

      expect(upserted().create).toMatchObject({ dwellMs: 9_000 });
      expect(upserted().create).not.toHaveProperty('count');
    });
  });

  describe('the signals ranking reads', () => {
    /** Runs one feed request and hands back the candidates it scored. */
    const rankedWith = async (cursor?: string) => {
      const ranker = new RankingService();
      const seen = jest.spyOn(ranker, 'rank');
      const moduleRef = await Test.createTestingModule({
        providers: [
          FeedService,
          { provide: RankingService, useValue: ranker },
          {
            provide: PrismaService,
            useValue: {
              post,
              postLike,
              postSave,
              comment,
              postView,
              interestSignal,
              hashtag,
              block,
              follow,
              user,
              userInterest,
              repost: relation(),
              communityMember,
              $transaction: (calls: Promise<unknown>[]) => Promise.all(calls),
            },
          },
          { provide: ModerationService, useValue: moderation },
          { provide: DeliveryService, useValue: new RecordingDelivery() },
          { provide: MediaScanQueue, useValue: { enqueue: jest.fn() } },
        ],
      }).compile();

      await moduleRef.get(FeedService).listRecent(VIEWER, 20, cursor);
      return seen.mock.calls[0] as [
        RankingCandidate[],
        RankingViewer,
        { seed: number; offset: number; now: Date },
      ];
    };

    it('carries how many times the reader opened each post', async () => {
      post.findMany.mockResolvedValue([
        { ...row('p1'), views: [{ count: 3 }] },
      ]);

      const [candidates] = await rankedWith();

      // `seen` was a bit, so a post read three times ranked exactly where one
      // glanced at once did.
      expect(candidates[0].seenCount).toBe(3);
    });

    it('treats a post with no view row as unseen', async () => {
      post.findMany.mockResolvedValue([{ ...row('p1'), views: [] }]);

      const [candidates] = await rankedWith();

      expect(candidates[0].seenCount).toBe(0);
    });

    it('reads "not interested" as what the post was about, and gently its author', async () => {
      const day = 86_400_000;
      interestSignal.findMany.mockResolvedValue([
        {
          kind: InterestKind.LESS,
          createdAt: new Date(Date.now() - day),
          post: {
            authorId: 'friend',
            topics: [{ interestId: 'football' }],
            hashtags: [{ hashtagId: 'derby' }],
          },
        },
      ]);
      post.findMany.mockResolvedValue([row('p1')]);

      const [, viewer] = await rankedWith();

      // The tap was recorded and read by nothing before the ranking read
      // it; now it lands on the topic and tag, and only as a nudge on the
      // friend who wrote it.
      expect(viewer.taste.topics.get('football')).toBeLessThan(-0.9);
      expect(viewer.taste.hashtags.get('derby')).toBeLessThan(-0.9);
      expect(viewer.taste.authors.get('friend')).toBeLessThan(-0.9);
      expect(viewer.affinity.has('friend')).toBe(false);
    });

    it('fades a signal with age, and stops reading it', async () => {
      interestSignal.findMany.mockResolvedValue([]);
      post.findMany.mockResolvedValue([row('p1')]);

      await rankedWith();

      // Asked for only inside the window: tastes move, and a tap from last
      // spring should not still be steering the feed.
      const where = interestSignal.findMany.mock.calls[0][0].where;
      const window =
        where.createdAt.lt.getTime() - where.createdAt.gte.getTime();
      expect(window).toBe(InterestTaste.windowDays * 86_400_000);
    });

    it('counts time spent towards the author, below a like', async () => {
      // Reading something is not endorsing it -- people read what infuriates
      // them too -- so it weighs less than the like it sits beside.
      postView.findMany.mockResolvedValue([{ post: { authorId: 'read' } }]);
      postLike.findMany.mockResolvedValue([
        { id: 'l1', post: { authorId: 'liked' } as unknown as Row },
      ]);
      post.findMany.mockResolvedValue([row('p1')]);

      const [, viewer] = await rankedWith();

      expect(viewer.affinity.get('read')).toBeLessThan(
        viewer.affinity.get('liked')!,
      );
    });

    it('asks only for views the reader actually stayed on', async () => {
      post.findMany.mockResolvedValue([row('p1')]);

      await rankedWith();

      expect(postView.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: expect.objectContaining({
            dwellMs: { gte: FeedService.dwellReadMs },
          }) as unknown,
        }),
      );
    });

    it("reads only the reader's own signals, from before the session", async () => {
      post.findMany.mockResolvedValue([row('p1')]);

      await rankedWith();

      const [args] = interestSignal.findMany.mock.calls[0] as [
        { where: { userId: string; createdAt: { gte: Date; lt: Date } } },
      ];
      expect(args.where.userId).toBe(VIEWER);
      // Bounded above by the session's start, so asking for less on page one
      // does not reorder page two; below by the fade's window.
      expect(args.where.createdAt.lt).toBeInstanceOf(Date);
    });

    it('carries how often each post has been on screen, and when', async () => {
      const lastAt = new Date(Date.now() - 3_600_000);
      post.findMany.mockResolvedValue([
        { ...row('p1'), impressions: [{ count: 3, lastAt, prevAt: null }] },
      ]);

      const [candidates] = await rankedWith();

      // Before this the ranking knew only what was opened, so a post
      // scrolled past every day looked unseen and headed every session.
      expect(candidates[0].shownCount).toBe(3);
      expect(candidates[0].lastShownAt).toEqual(lastAt);
    });

    it('reads page two as the world stood when page one was ranked', async () => {
      const started = new Date(Date.now() - 60_000);
      const before = new Date(started.getTime() - 86_400_000);
      const during = new Date(started.getTime() + 30_000);
      post.findMany.mockResolvedValue([
        {
          ...row('p1'),
          // Shown and opened on page one, after the session began.
          impressions: [{ count: 2, lastAt: during, prevAt: before }],
          views: [{ count: 1, lastViewedAt: during }],
        },
      ]);

      const [candidates, , options] = await rankedWith(
        `r7-20-${started.getTime()}`,
      );

      // Page one's own reports are undone. Counted, they would move page
      // one's posts down the order and the offset for page two would land
      // past posts nobody had been shown.
      expect(candidates[0].shownCount).toBe(1);
      expect(candidates[0].lastShownAt).toEqual(before);
      expect(candidates[0].seenCount).toBe(0);
      expect(options).toMatchObject({ seed: 7, offset: 20, now: started });

      // And nothing written since joins the pool part way through.
      const [args] = post.findMany.mock.calls[0] as [
        { where: { createdAt: { lte: Date } } },
      ];
      expect(args.where.createdAt.lte).toEqual(started);
    });

    it('will not take a session start from the future', async () => {
      post.findMany.mockResolvedValue([row('p1')]);
      const later = Date.now() + 86_400_000;

      const [, , options] = await rankedWith(`r7-20-${later}`);

      expect(options.now.getTime()).toBeLessThanOrEqual(Date.now());
    });

    it('still reads a cursor from before the session start was carried', async () => {
      post.findMany.mockResolvedValue([row('p1')]);

      const [, , options] = await rankedWith('r7-20');

      expect(options).toMatchObject({ seed: 7, offset: 20 });
    });
  });

  describe('analytics', () => {
    /** A post nobody has sent a gift. */
    const noGifts = () => ({
      groupBy: jest.fn(() => Promise.resolve([])),
    });

    const author = () =>
      post.findFirst.mockResolvedValue({
        id: 'p1',
        authorId: VIEWER,
        createdAt: new Date('2026-08-30T00:00:00Z'),
      });

    it('answers 404 to anyone but the author', async () => {
      // Forbidden would confirm the post exists to someone with no business
      // knowing its reach.
      post.findFirst.mockResolvedValue({
        id: 'p1',
        authorId: 'someone-else',
        createdAt: new Date(),
      });

      await expect((await service()).analytics('p1', VIEWER)).rejects.toThrow(
        NotFoundException,
      );
    });

    it('groups views by day, oldest first', async () => {
      post.findFirst.mockResolvedValue({
        id: 'p1',
        authorId: VIEWER,
        createdAt: new Date('2026-08-30T00:00:00Z'),
      });
      postView.count.mockResolvedValue(3);
      postLike.count.mockResolvedValue(1);
      postSave.count.mockResolvedValue(0);
      comment.count.mockResolvedValue(2);
      postView.findMany.mockResolvedValue([
        { createdAt: new Date('2026-08-30T09:00:00Z') },
        { createdAt: new Date('2026-08-30T18:00:00Z') },
        { createdAt: new Date('2026-08-31T07:00:00Z') },
      ]);

      const report = await (
        await service({ gift: noGifts() })
      ).analytics('p1', VIEWER);

      expect(report.views).toBe(3);
      expect(report.comments).toBe(2);
      expect(report.timeline).toEqual([
        { date: '2026-08-30', views: 2 },
        { date: '2026-08-31', views: 1 },
      ]);
      expect(report.gifts).toBe(0);
      expect(report.giftCoins).toBe(0);
      expect(report.giftsByType).toEqual([]);
    });

    it('reports gifts: how many, what they carried, from how many people', async () => {
      author();
      for (const counter of [postView, postLike, postSave, comment]) {
        counter.count.mockResolvedValue(0);
      }
      postView.findMany.mockResolvedValue([]);
      const groupBy = jest.fn((args: { by: string[] }) =>
        Promise.resolve(
          args.by[0] === 'type'
            ? [
                { type: 'rose', _count: { _all: 3 }, _sum: { coins: 9 } },
                { type: 'rocket', _count: { _all: 1 }, _sum: { coins: 100 } },
                { type: 'retired', _count: { _all: 1 }, _sum: { coins: 4 } },
              ]
            : [{ senderId: 'a' }, { senderId: 'b' }],
        ),
      );

      const report = await (
        await service({ gift: { groupBy } })
      ).analytics('p1', VIEWER);

      expect(report.gifts).toBe(5);
      expect(report.giftCoins).toBe(113);
      expect(report.gifters).toBe(2);
      // The most valuable first, named from the catalogue; a kind no longer
      // in it keeps its key rather than vanishing from the author's history.
      expect(report.giftsByType.map((g) => g.type)).toEqual([
        'rocket',
        'rose',
        'retired',
      ]);
      expect(report.giftsByType[0]).toMatchObject({
        name: 'Rocket',
        count: 1,
        coins: 100,
      });
      expect(report.giftsByType[2].name).toBe('retired');
      // A sender who deleted their account is not a person to count.
      expect(groupBy).toHaveBeenCalledWith(
        expect.objectContaining({
          by: ['senderId'],
          where: { postId: 'p1', commentId: null, senderId: { not: null } },
        }),
      );
      // The post's own gifts only: one sent to a reply is the reply's.
      expect(groupBy).toHaveBeenCalledWith(
        expect.objectContaining({
          by: ['type'],
          where: { postId: 'p1', commentId: null },
        }),
      );
    });
  });

  describe('topGifts', () => {
    it('stacks the most valuable first, three at most, each once', () => {
      expect(topGifts(['spark', 'rose', 'rocket', 'rose', 'gem'])).toEqual([
        'rocket',
        'gem',
        'rose',
      ]);
    });

    it('puts a kind no longer sold last rather than dropping it', () => {
      expect(topGifts(['retired', 'spark'])).toEqual(['spark', 'retired']);
    });

    it('is empty for a post nobody has given anything', () => {
      expect(topGifts([])).toEqual([]);
    });
  });

  describe('hashtagsIn', () => {
    it('finds tags and lower-cases them', () => {
      expect(FeedService.hashtagsIn('Hello #Kyron and #running')).toEqual([
        'kyron',
        'running',
      ]);
    });

    it('counts a tag once however often it appears', () => {
      expect(FeedService.hashtagsIn('#a #A #a')).toEqual(['a']);
    });

    it('ignores a hash that is not at a word boundary', () => {
      // A colour and an id fragment are not topics.
      expect(FeedService.hashtagsIn('colour #fff in the#middle')).toEqual([
        'fff',
      ]);
      expect(FeedService.hashtagsIn('email a#b')).toEqual([]);
    });

    it('ignores a purely numeric tag', () => {
      // "ranked #1" is not a topic.
      expect(FeedService.hashtagsIn('ranked #1 of #2026things')).toEqual([
        '2026things',
      ]);
    });

    it('reads tags in other scripts', () => {
      expect(FeedService.hashtagsIn('#naija #日本')).toEqual(['naija', '日本']);
    });
  });

  describe('createPost', () => {
    it('refuses a post with neither text nor an attachment', async () => {
      await expect(
        (await service()).createPost('u', { content: '   ' }),
      ).rejects.toThrow(BadRequestException);
      expect(post.create).not.toHaveBeenCalled();
    });

    it('accepts a post that is only an attachment', async () => {
      hashtag.upsert.mockResolvedValue({ id: 'h1' });
      post.create.mockResolvedValue(row('p1'));

      await (
        await service()
      ).createPost('u', {
        content: '',
        media: [{ url: 'https://example.test/a.jpg' }],
      });

      expect(post.create).toHaveBeenCalled();
    });

    it('refuses more attachments than the limit', async () => {
      await expect(
        (await service()).createPost('u', {
          content: 'hi',
          media: Array.from({ length: FeedService.maxMedia + 1 }, () => ({
            url: 'https://example.test/a.jpg',
          })),
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('takes ten, now that the grid counts what it cannot show', async () => {
      hashtag.upsert.mockResolvedValue({ id: 'h1' });
      post.create.mockResolvedValue(row('p1'));

      await (
        await service()
      ).createPost('u', {
        content: 'a walk',
        media: Array.from({ length: 10 }, (_, i) => ({
          url: `https://example.test/${i}.jpg`,
        })),
      });

      expect(post.create).toHaveBeenCalled();
    });

    it('indexes the tags the text actually contains', async () => {
      // Extracted server-side. Taking them from the client would let a post be
      // filed under anything its author names in a field nobody sees.
      hashtag.upsert.mockResolvedValue({ id: 'h1' });
      post.create.mockResolvedValue(row('p1'));

      await (await service()).createPost('u', { content: 'about #kyron' });

      expect(hashtag.upsert).toHaveBeenCalledWith(
        expect.objectContaining({ where: { tag: 'kyron' } }),
      );
    });

    it('stores the still that came up with a clip', async () => {
      // Without it every list drawing the post has to open a decoder for the
      // clip, and a phone runs out of those long before it runs out of posts.
      hashtag.upsert.mockResolvedValue({ id: 'h1' });
      post.create.mockResolvedValue(row('p1'));

      await (
        await service()
      ).createPost('u', {
        content: '',
        media: [
          {
            url: 'https://example.test/a.mp4',
            kind: 'VIDEO',
            thumbnailUrl: 'https://example.test/a.jpg',
            width: 720,
            height: 1280,
          },
        ],
      });

      const written = lastCreate();
      expect(written.data.media.create[0]).toMatchObject({
        url: 'https://example.test/a.mp4',
        thumbnailUrl: 'https://example.test/a.jpg',
        width: 720,
        height: 1280,
      });
      // And read back, or the composer's own copy of the post has no still
      // and the list it goes into opens a decoder anyway.
      expect(written.select.media.select.thumbnailUrl).toBe(true);
    });
  });

  describe('a poll on a post', () => {
    /** A poll row in the shape shapeFor selects. */
    const pollRow = (closesAt: Date) => ({
      id: 'poll-1',
      closesAt,
      _count: { votes: 3 },
      options: [
        { id: 'o1', text: 'Yes', _count: { votes: 2 } },
        { id: 'o2', text: 'No', _count: { votes: 1 } },
      ],
      votes: [{ optionId: 'o1' }],
    });

    it('writes the answers with the post and reads them back', async () => {
      // The whole round trip in one test: a poll that is sent, stored and
      // returned. A post that comes back without the poll it was created with
      // renders as its question and nothing else.
      hashtag.upsert.mockResolvedValue({ id: 'h1' });
      const closesAt = new Date(Date.now() + 60 * 60 * 1000);
      post.create.mockResolvedValue({
        ...row('p1'),
        poll: pollRow(closesAt),
      } as unknown as Row);

      const created = await (
        await service()
      ).createPost('u', {
        content: 'Which one?',
        poll: { options: ['Yes', 'No'], durationMinutes: 60 },
      });

      const written = lastCreate();
      expect(written.data.poll?.create.options.create).toEqual([
        { text: 'Yes', position: 0 },
        { text: 'No', position: 1 },
      ]);
      expect(written.select.poll).toBeDefined();

      expect(created.poll).toEqual({
        id: 'poll-1',
        closesAt,
        closed: false,
        totalVotes: 3,
        votedOptionId: 'o1',
        options: [
          { id: 'o1', text: 'Yes', votes: 2 },
          { id: 'o2', text: 'No', votes: 1 },
        ],
      });
    });

    it("closes a poll against the server clock, not the reader's", async () => {
      hashtag.upsert.mockResolvedValue({ id: 'h1' });
      post.create.mockResolvedValue({
        ...row('p1'),
        poll: pollRow(new Date(Date.now() - 1000)),
      } as unknown as Row);

      const created = await (
        await service()
      ).createPost('u', {
        content: 'Which one?',
        poll: { options: ['Yes', 'No'], durationMinutes: 60 },
      });

      expect(created.poll?.closed).toBe(true);
    });

    it('a post with no poll says so rather than inventing one', async () => {
      hashtag.upsert.mockResolvedValue({ id: 'h1' });
      post.create.mockResolvedValue({ ...row('p1'), poll: null } as Row);

      const created = await (
        await service()
      ).createPost('u', { content: 'no poll here' });

      expect(created.poll).toBeNull();
    });

    it('refuses a poll with one answer', async () => {
      await expect(
        (await service()).createPost('u', {
          content: 'Which one?',
          poll: { options: ['Yes', '  '], durationMinutes: 60 },
        }),
      ).rejects.toThrow(BadRequestException);
      expect(post.create).not.toHaveBeenCalled();
    });

    it('refuses two answers that read the same', async () => {
      await expect(
        (await service()).createPost('u', {
          content: 'Which one?',
          poll: { options: ['Yes', 'YES'], durationMinutes: 60 },
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('refuses a poll that would run for a year', async () => {
      await expect(
        (await service()).createPost('u', {
          content: 'Which one?',
          poll: { options: ['Yes', 'No'], durationMinutes: 60 * 24 * 365 },
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('refuses a poll with no question above it', async () => {
      // A set of buttons with nothing over them is not a poll.
      await expect(
        (await service()).createPost('u', {
          content: '   ',
          poll: { options: ['Yes', 'No'], durationMinutes: 60 },
        }),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('taking a vote back', () => {
    const pollModel = () => ({
      findUnique: jest.fn<Promise<unknown>, [unknown]>(),
    });
    const voteModel = () => ({
      create: jest.fn<Promise<unknown>, [unknown]>(),
      deleteMany: jest.fn<Promise<{ count: number }>, [unknown]>(),
    });

    const open = (closesAt: Date) => ({
      id: 'poll-1',
      closesAt,
      post: { deletedAt: null },
    });

    it('removes the vote and answers with the poll as it now stands', () => {
      // A poll with no way out punishes a mistap: the row is written the
      // instant an option is touched, and there was nothing to undo it with.
      const poll = pollModel();
      const pollVote = voteModel();
      poll.findUnique.mockResolvedValue(open(new Date(Date.now() + 60_000)));
      pollVote.deleteMany.mockResolvedValue({ count: 1 });
      post.findFirst.mockResolvedValue(row('p1'));

      return service({ poll, pollVote }).then(async (svc) => {
        await svc.retractVote(VIEWER, 'p1');

        expect(pollVote.deleteMany).toHaveBeenCalledWith({
          where: { pollId: 'poll-1', userId: VIEWER },
        });
      });
    });

    it('is content for there to be no vote to remove', async () => {
      // deleteMany, not delete: taking back a vote you never cast leaves you
      // exactly where you asked to be.
      const poll = pollModel();
      const pollVote = voteModel();
      poll.findUnique.mockResolvedValue(open(new Date(Date.now() + 60_000)));
      pollVote.deleteMany.mockResolvedValue({ count: 0 });
      post.findFirst.mockResolvedValue(row('p1'));

      await expect(
        (await service({ poll, pollVote })).retractVote(VIEWER, 'p1'),
      ).resolves.toBeDefined();
    });

    it('refuses once voting has closed', async () => {
      // A closed poll is a result, and a result that can be changed afterwards
      // is not one.
      const poll = pollModel();
      const pollVote = voteModel();
      poll.findUnique.mockResolvedValue(open(new Date(Date.now() - 1000)));

      await expect(
        (await service({ poll, pollVote })).retractVote(VIEWER, 'p1'),
      ).rejects.toThrow(BadRequestException);
      expect(pollVote.deleteMany).not.toHaveBeenCalled();
    });

    it('reports a poll that is not there', async () => {
      const poll = pollModel();
      const pollVote = voteModel();
      poll.findUnique.mockResolvedValue(null);

      await expect(
        (await service({ poll, pollVote })).retractVote(VIEWER, 'p1'),
      ).rejects.toThrow(NotFoundException);
    });

    it('will not touch a poll on a deleted post', async () => {
      const poll = pollModel();
      const pollVote = voteModel();
      poll.findUnique.mockResolvedValue({
        id: 'poll-1',
        closesAt: new Date(Date.now() + 60_000),
        post: { deletedAt: new Date() },
      });

      await expect(
        (await service({ poll, pollVote })).retractVote(VIEWER, 'p1'),
      ).rejects.toThrow(NotFoundException);
      expect(pollVote.deleteMany).not.toHaveBeenCalled();
    });
  });

  describe("the feed applies the reader's filters", () => {
    it('excludes blocked and muted accounts in the query', async () => {
      // Filtered server-side: hiding a blocked account's posts after they have
      // been sent is not blocking.
      moderation.filtersFor.mockResolvedValue({
        blockedUserIds: ['blocked-1'],
        mutedUserIds: ['muted-1'],
        mutedPostIds: [],
        hiddenPostIds: [],
        mutedPhrases: [],
      });
      post.findMany.mockResolvedValue([]);

      await (await service()).listRecent(VIEWER, 20);

      expect(post.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: expect.objectContaining({
            authorId: { notIn: ['blocked-1', 'muted-1'] },
          }) as unknown,
        }),
      );
    });

    it('excludes hidden posts and anything quoting them', async () => {
      moderation.filtersFor.mockResolvedValue({
        blockedUserIds: [],
        mutedUserIds: [],
        mutedPostIds: ['thread-1'],
        hiddenPostIds: ['hidden-1'],
        mutedPhrases: [],
      });
      post.findMany.mockResolvedValue([]);

      await (await service()).listRecent(VIEWER, 20);

      const args = post.findMany.mock.calls[0][0] as {
        where: { AND: { id?: { notIn: string[] } }[] };
      };
      // AND[0] is the hold clause; what the reader hid comes after it.
      expect(args.where.AND[1].id).toEqual({
        notIn: ['hidden-1', 'thread-1'],
      });
    });

    it('matches a muted word case-insensitively, as a substring', async () => {
      // Someone muting a word should not have to guess its plural.
      moderation.filtersFor.mockResolvedValue({
        blockedUserIds: [],
        mutedUserIds: [],
        mutedPostIds: [],
        hiddenPostIds: [],
        mutedPhrases: ['spoiler'],
      });
      post.findMany.mockResolvedValue([]);

      await (await service()).listRecent(VIEWER, 20);

      const args = post.findMany.mock.calls[0][0] as {
        where: { AND: { NOT?: unknown }[] };
      };
      // NOT at the clause level: Prisma's NestedStringFilter has no `mode`, so
      // `content: { not: { contains, mode } }` is rejected at query time and
      // every feed request 500s once a word is muted. AND[0] is the hold.
      const match = { contains: 'spoiler', mode: 'insensitive' };
      expect(args.where.AND[1].NOT).toEqual({
        OR: [
          { content: match },
          { noteBody: { not: null, ...match } },
          { noteTitle: { not: null, ...match } },
        ],
      });
    });

    it('does not filter a profile, which was asked for by name', async () => {
      moderation.filtersFor.mockResolvedValue({
        blockedUserIds: ['blocked-1'],
        mutedUserIds: [],
        mutedPostIds: [],
        hiddenPostIds: [],
        mutedPhrases: [],
      });
      post.findMany.mockResolvedValue([]);

      await (await service()).listByAuthor('author-9', VIEWER, 20);

      expect(post.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: {
            authorId: 'author-9',
            deletedAt: null,
            author: { status: { not: 'BANNED' } },
            // Held posts are spelled here, since this listing skips
            // withFilters; the viewer sees none of them.
            AND: [{ OR: [{ heldAt: null }, { authorId: VIEWER }] }],
          },
        }),
      );
    });
  });

  describe('searchPosts', () => {
    it('matches every word of the query, not the whole phrase', async () => {
      // "kyron wallet" has to find "the wallet for Kyron": a whole-phrase
      // contains would miss it, which is why the search once came back empty
      // for posts that plainly matched.
      post.findMany.mockResolvedValue([]);

      await (await service()).searchPosts(VIEWER, { q: 'kyron wallet' });

      const args = post.findMany.mock.calls[0][0] as {
        where: { AND: unknown[] };
      };
      // The hold clause leads the AND; the words are the rest.
      expect(args.where.AND).toEqual([
        { OR: [{ heldAt: null }, { authorId: VIEWER }] },
        { content: { contains: 'kyron', mode: 'insensitive' } },
        { content: { contains: 'wallet', mode: 'insensitive' } },
      ]);
    });

    it('caps how many words become filters', async () => {
      // A pasted paragraph is one query, not a hundred clauses.
      post.findMany.mockResolvedValue([]);

      const query = Array.from({ length: 12 }, (_, i) => `word${i}`).join(' ');
      await (await service()).searchPosts(VIEWER, { q: query });

      const args = post.findMany.mock.calls[0][0] as {
        where: { AND: unknown[] };
      };
      // Seven words, plus the hold clause ahead of them.
      expect(args.where.AND).toHaveLength(8 + 1);
      expect(args.where.AND[0]).toEqual({
        OR: [{ heldAt: null }, { authorId: VIEWER }],
      });
      expect(args.where.AND[8]).toEqual({
        content: { contains: 'word7', mode: 'insensitive' },
      });
    });

    it('keeps the has: link filter beside the words', async () => {
      post.findMany.mockResolvedValue([]);

      await (
        await service()
      ).searchPosts(VIEWER, {
        q: 'reading list',
        has: 'link',
      });

      const args = post.findMany.mock.calls[0][0] as {
        where: { AND: unknown[] };
      };
      expect(args.where.AND).toEqual([
        { OR: [{ heldAt: null }, { authorId: VIEWER }] },
        { content: { contains: 'reading', mode: 'insensitive' } },
        { content: { contains: 'list', mode: 'insensitive' } },
        { content: { contains: 'http', mode: 'insensitive' } },
      ]);
    });
  });

  describe('reply policy', () => {
    const policy = (replyPolicy: string, content = '') => ({
      authorId: 'author-1',
      replyPolicy,
      content,
    });

    it('lets anyone reply when the policy is EVERYONE', async () => {
      post.findFirst.mockResolvedValue(policy('EVERYONE'));
      block.findFirst.mockResolvedValue(null);
      comment.create.mockResolvedValue(commentRow('c1'));

      await expect(
        (await service()).addComment('p1', 'stranger', 'hi'),
      ).resolves.toBeDefined();
    });

    it('refuses everyone but the author when the policy is NOBODY', async () => {
      post.findFirst.mockResolvedValue(policy('NOBODY'));
      block.findFirst.mockResolvedValue(null);

      await expect(
        (await service()).addComment('p1', 'stranger', 'hi'),
      ).rejects.toThrow(BadRequestException);
    });

    it('still lets the author reply under their own NOBODY policy', async () => {
      post.findFirst.mockResolvedValue(policy('NOBODY'));
      comment.create.mockResolvedValue(commentRow('c1'));

      await expect(
        (await service()).addComment('p1', 'author-1', 'hi'),
      ).resolves.toBeDefined();
      expect(block.findFirst).not.toHaveBeenCalled();
    });

    it('requires a follow when the policy is FOLLOWERS', async () => {
      post.findFirst.mockResolvedValue(policy('FOLLOWERS'));
      block.findFirst.mockResolvedValue(null);
      follow.findFirst.mockResolvedValue(null);

      await expect(
        (await service()).addComment('p1', 'stranger', 'hi'),
      ).rejects.toThrow(BadRequestException);
    });

    it('requires a mention when the policy is MENTIONED', async () => {
      post.findFirst.mockResolvedValue(policy('MENTIONED', 'hello @ada'));
      block.findFirst.mockResolvedValue(null);
      user.findUnique.mockResolvedValue({ username: 'bob' });

      await expect(
        (await service()).addComment('p1', 'bob-id', 'hi'),
      ).rejects.toThrow(BadRequestException);

      user.findUnique.mockResolvedValue({ username: 'ada' });
      comment.create.mockResolvedValue(commentRow('c1'));
      await expect(
        (await service()).addComment('p1', 'ada-id', 'hi'),
      ).resolves.toBeDefined();
    });

    it('answers not found, not forbidden, when the two have blocked', async () => {
      // Forbidden would confirm the post exists to someone shut out of it.
      post.findFirst.mockResolvedValue(policy('EVERYONE'));
      block.findFirst.mockResolvedValue({ id: 'b1' });

      await expect(
        (await service()).addComment('p1', 'blocked', 'hi'),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('setReposted', () => {
    it('writes the row only when it is not already there', async () => {
      post.findFirst.mockResolvedValue({ id: 'p1' });
      post.update.mockResolvedValue({ repostCount: 1 });

      await (await service()).setReposted(VIEWER, 'p1', true);

      expect(repost.createMany).toHaveBeenCalledWith(
        expect.objectContaining({
          data: { userId: VIEWER, postId: 'p1' },
          skipDuplicates: true,
        }),
      );
    });

    it('adds nothing on a double tap', async () => {
      post.findFirst.mockResolvedValue({ id: 'p1' });
      post.update.mockResolvedValue({ repostCount: 1 });
      repost.createMany.mockResolvedValue({ count: 0 });

      await (await service()).setReposted(VIEWER, 'p1', true);

      expect(
        (post.update.mock.calls.at(-1)?.[0] as { data: unknown }).data,
      ).toEqual({ repostCount: { increment: 0 } });
    });
  });

  describe('MediaService limits', () => {
    it('states one maximum, which the multipart plugin is configured from', () => {
      // The plugin rejects an oversized upload before any handler runs, so a
      // lower limit there makes this check unreachable -- which is exactly
      // what made every video upload answer 413 with nothing to act on.
      expect(MediaService.maxBytes).toBe(25 * 1024 * 1024);
    });
  });

  describe('setReplyPolicy', () => {
    it('is scoped to the author', async () => {
      post.updateMany.mockResolvedValue({ count: 1 });
      await (await service()).setReplyPolicy('user-1', 'p1', 'NOBODY' as never);

      expect(post.updateMany).toHaveBeenCalledWith({
        where: { id: 'p1', authorId: 'user-1', deletedAt: null },
        data: { replyPolicy: 'NOBODY' },
      });
    });

    it("reports not found for someone else's post, not forbidden", async () => {
      // Distinguishing the two would confirm the post exists to a caller who
      // is not allowed to know that.
      post.updateMany.mockResolvedValue({ count: 0 });

      await expect(
        (await service()).setReplyPolicy(
          'someone-else',
          'p1',
          'NOBODY' as never,
        ),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('deletePost', () => {
    it('soft deletes, scoped to the author', async () => {
      post.updateMany.mockResolvedValue({ count: 1 });
      await (await service()).deletePost('user-1', 'post-1');

      expect(post.updateMany).toHaveBeenCalledWith({
        where: { id: 'post-1', authorId: 'user-1', deletedAt: null },
        data: { deletedAt: expect.any(Date) as unknown },
      });
    });

    it("reports not found for someone else's post, not forbidden", async () => {
      // Distinguishing the two would confirm the post exists to a caller who
      // is not allowed to know that.
      post.updateMany.mockResolvedValue({ count: 0 });

      await expect(
        (await service()).deletePost('someone-else', 'post-1'),
      ).rejects.toThrow(NotFoundException);
    });
  });
});
