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
 * The strike gate, against a real Postgres: what a gated account posts and
 * answers is born into the hold the scan stage already knows how to run --
 * the author sees it, nobody else does, and the scan's clean answer lets it
 * go. Skipped unless MODERATION_TEST_DATABASE_URL names a migrated database.
 */
const url = process.env.MODERATION_TEST_DATABASE_URL;
const run = url ? describe : describe.skip;

run('the strike gate, against a real database', () => {
  let prisma: PrismaClient;
  let feed: FeedService;
  const stamp = Date.now();
  const [gated, clean] = [randomUUID(), randomUUID()];

  beforeAll(async () => {
    prisma = new PrismaClient({ datasources: { db: { url } } });
    const moderation = new ModerationService(
      prisma as PrismaService,
      // The gate is the record's answer about one account, so the double is
      // a function of the author: one account behind the gate, one not.
      {
        uploadGated: (userId: string) => Promise.resolve(userId === gated),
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
      [gated, `gateg${stamp}`],
      [clean, `gclc${stamp}`],
    ] as const) {
      await prisma.user.create({
        data: {
          id,
          email: `${name}@example.test`,
          username: name.slice(0, 30),
        },
      });
    }
  });

  afterAll(async () => {
    await prisma?.$disconnect();
  });

  it('what a gated account posts is born held, for the scan to look at', async () => {
    const held = await feed.createPost(gated, { content: 'waiting its turn' });
    expect(
      (await prisma.post.findUniqueOrThrow({ where: { id: held.id } })).heldAt,
    ).not.toBeNull();

    const answer = await feed.addComment(held.id, gated, 'also waiting');
    expect(
      (await prisma.comment.findUniqueOrThrow({ where: { id: answer.id } }))
        .heldAt,
    ).not.toBeNull();
  });

  it('what a clean account posts is not', async () => {
    const plain = await feed.createPost(clean, { content: 'no gate here' });
    expect(
      (await prisma.post.findUniqueOrThrow({ where: { id: plain.id } })).heldAt,
    ).toBeNull();
  });

  it("the wait is the author's to see, and nobody else's", async () => {
    const mine = await feed.createPost(gated, { content: 'waiting its turn' });
    expect((await feed.getPost(mine.id, gated)).held).toBe(true);
    // A reader with the link sees the post plain: the hold is the author's
    // private wait, never a public label.
    expect((await feed.getPost(mine.id, clean)).held).toBe(false);
  });

  it('a held comment waits where its author can see it, and nobody else', async () => {
    const post = await feed.createPost(clean, { content: 'open ground' });
    const answer = await feed.addComment(post.id, gated, 'waiting its turn');
    expect(answer.held).toBe(true);

    // The author's own list and thread still carry it, marked as waiting.
    const mine = (await feed.listComments(post.id, gated)).items.find(
      (row) => row.id === answer.id,
    );
    expect(mine?.held).toBe(true);
    expect((await feed.commentThread(gated, answer.id)).root.held).toBe(true);

    // A reader sees neither the comment nor a thread to open.
    const theirs = (await feed.listComments(post.id, clean)).items.find(
      (row) => row.id === answer.id,
    );
    expect(theirs).toBeUndefined();
    await expect(feed.commentThread(clean, answer.id)).rejects.toThrow();
  });
});
