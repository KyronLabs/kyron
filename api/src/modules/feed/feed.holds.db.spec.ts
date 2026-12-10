import { randomUUID } from 'node:crypto';

import { PrismaClient } from '@prisma/client';
import { NotFoundException } from '@nestjs/common';

import type { PrismaService } from '../../infrastructure/prisma/prisma.service';
import type { EnforcementService } from '../moderation/enforcement.service';
import { ModerationService } from '../moderation/moderation.service';
import { MediaScanQueue } from '../media/media-scan-queue.service';
import { RecordingDelivery } from '../push/delivery.test-double';
import { FeedService } from './feed.service';
import { RankingService } from './ranking.service';

/**
 * What a hold does to the listings, against a real Postgres: the machine's
 * doubt keeps a post out of the feeds until a person looks, and its author
 * still sees their own. Skipped unless MODERATION_TEST_DATABASE_URL names a
 * migrated database.
 */
const url = process.env.MODERATION_TEST_DATABASE_URL;
const run = url ? describe : describe.skip;

run('held posts and comments, against a real database', () => {
  let prisma: PrismaClient;
  let feed: FeedService;
  const stamp = Date.now();
  const [author, viewer] = [randomUUID(), randomUUID()];

  let heldPost = '';
  let openPost = '';
  let heldComment = '';

  beforeAll(async () => {
    prisma = new PrismaClient({ datasources: { db: { url } } });
    const moderation = new ModerationService(
      prisma as PrismaService,
      {
        uploadGated: () => Promise.resolve(false),
      } as unknown as EnforcementService,
    );
    feed = new FeedService(
      prisma as PrismaService,
      moderation,
      new RankingService(),
      new RecordingDelivery(),
      new MediaScanQueue(prisma as PrismaService),
    );
    for (const [id, name] of [
      [author, `holda${stamp}`],
      [viewer, `holdv${stamp}`],
    ] as const) {
      await prisma.user.create({
        data: {
          id,
          email: `${name}@example.test`,
          username: name.slice(0, 30),
        },
      });
    }
    heldPost = (
      await prisma.post.create({
        data: { authorId: author, content: 'the machine doubted this' },
      })
    ).id;
    openPost = (
      await prisma.post.create({
        data: { authorId: author, content: 'nobody doubted this' },
      })
    ).id;
    heldComment = (
      await prisma.comment.create({
        data: {
          postId: openPost,
          authorId: author,
          content: 'a doubtful reply',
        },
      })
    ).id;
    await prisma.post.update({
      where: { id: heldPost },
      data: { heldAt: new Date() },
    });
    await prisma.comment.update({
      where: { id: heldComment },
      data: { heldAt: new Date() },
    });
  });

  afterAll(async () => {
    await prisma?.$disconnect();
  });

  it('a held post is out of the feeds for everybody but its author', async () => {
    const theirs = await feed.visibleWhere({}, viewer);
    const seen = await prisma.post.findMany({ where: theirs });
    expect(seen.map((p) => p.id)).toContain(openPost);
    expect(seen.map((p) => p.id)).not.toContain(heldPost);

    // The author still sees their own held post: they wrote it, it is not
    // gone, and a person has not said it was.
    const own = await feed.visibleWhere({}, author);
    const mine = await prisma.post.findMany({ where: own });
    expect(mine.map((p) => p.id)).toContain(heldPost);
  });

  it('the same is true of the author page, which skips withFilters', async () => {
    const theirs = await feed.listByAuthor(author, viewer);
    expect(theirs.items.map((p) => p.id)).not.toContain(heldPost);

    const mine = await feed.listByAuthor(author, author);
    expect(mine.items.map((p) => p.id)).toContain(heldPost);
  });

  it('a held comment waits where its author can see it, and nobody else', async () => {
    // A comment nobody else may see yet is still there for the hand that
    // wrote it, marked as waiting -- the same rule a held post reads.
    const page = await feed.listComments(openPost, viewer);
    expect(page.items.map((c) => c.id)).not.toContain(heldComment);

    const mine = await feed.listComments(openPost, author);
    expect(mine.items.map((c) => c.id)).toContain(heldComment);
    expect(mine.items.find((c) => c.id === heldComment)?.held).toBe(true);
  });

  it("a held comment cannot be opened by its address but its author's", async () => {
    await expect(feed.commentThread(viewer, heldComment)).rejects.toThrow(
      NotFoundException,
    );
    expect((await feed.commentThread(author, heldComment)).root.held).toBe(
      true,
    );
  });

  it('the hold lifting puts everything back exactly as it was', async () => {
    await prisma.post.update({
      where: { id: heldPost },
      data: { heldAt: null },
    });
    const seen = await prisma.post.findMany({
      where: await feed.visibleWhere({}, viewer),
    });
    expect(seen.map((p) => p.id)).toContain(heldPost);
  });
});
