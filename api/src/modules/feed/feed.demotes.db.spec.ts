import { randomUUID } from 'node:crypto';

import { PrismaClient } from '@prisma/client';

import type { PrismaService } from '../../infrastructure/prisma/prisma.service';
import type { EnforcementService } from '../moderation/enforcement.service';
import { ModerationService } from '../moderation/moderation.service';
import { MediaScanQueue } from '../media/media-scan-queue.service';
import { RecordingDelivery } from '../push/delivery.test-double';
import { FeedService } from './feed.service';
import { RankingService } from './ranking.service';

/**
 * What a demotion does to the feed, against a real Postgres: the flagged
 * post is still in the feeds -- nothing is hidden, no case waits -- but it
 * ranks under its equal however new it is. Skipped unless
 * MODERATION_TEST_DATABASE_URL names a migrated database.
 */
const url = process.env.MODERATION_TEST_DATABASE_URL;
const run = url ? describe : describe.skip;

run('demoted posts, against a real database', () => {
  let prisma: PrismaClient;
  let feed: FeedService;
  const stamp = Date.now();
  const [author, viewer] = [randomUUID(), randomUUID()];

  let cleanPost = '';
  let demotedPost = '';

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
      [author, `demoa${stamp}`],
      [viewer, `demov${stamp}`],
    ] as const) {
      await prisma.user.create({
        data: {
          id,
          email: `${name}@example.test`,
          username: name.slice(0, 30),
        },
      });
    }
    // The demoted post is the newer of the two: freshness alone would put it
    // first, so whatever order comes out says what the demotion did.
    cleanPost = (
      await prisma.post.create({
        data: { authorId: author, content: 'nothing was seen in this' },
      })
    ).id;
    demotedPost = (
      await prisma.post.create({
        data: { authorId: author, content: 'the machine half-doubted this' },
      })
    ).id;
    await prisma.post.update({
      where: { id: demotedPost },
      data: { demotedAt: new Date() },
    });
  });

  afterAll(async () => {
    await prisma?.$disconnect();
  });

  it('a demoted post is still in the feeds, for everybody', async () => {
    const seen = await prisma.post.findMany({
      where: await feed.visibleWhere({}, viewer),
    });
    expect(seen.map((p) => p.id)).toContain(demotedPost);
  });

  it('a demoted post ranks under its equal, however new it is', async () => {
    const page = await feed.listRecent(viewer, 20);
    const ids = page.items.map((p) => p.id);
    expect(ids).toContain(cleanPost);
    expect(ids).toContain(demotedPost);
    expect(ids.indexOf(demotedPost)).toBeGreaterThan(ids.indexOf(cleanPost));
  });

  it('the author sees their own demoted post as it is, up', async () => {
    const mine = await feed.listByAuthor(author, author);
    expect(mine.items.map((p) => p.id)).toContain(demotedPost);
  });

  it("the reach lost is the author's to know, and nobody else's", async () => {
    const mine = await feed.listByAuthor(author, author);
    expect(mine.items.find((p) => p.id === demotedPost)!.demoted).toBe(true);
    expect(mine.items.find((p) => p.id === cleanPost)!.demoted).toBe(false);
    // A reader sees the reach, never the flag that cost it.
    const theirs = await feed.listByAuthor(author, viewer);
    expect(theirs.items.find((p) => p.id === demotedPost)!.demoted).toBe(false);
  });
});
