import { randomUUID } from 'node:crypto';

import { PrismaClient } from '@prisma/client';

import type { PrismaService } from '../../infrastructure/prisma/prisma.service';
import type { EnforcementService } from '../moderation/enforcement.service';
import { ModerationService } from '../moderation/moderation.service';
import { RecordingDelivery } from '../push/delivery.test-double';
import { FeedService } from './feed.service';
import { RankingService } from './ranking.service';
import { MediaScanQueue } from '../media/media-scan-queue.service';

/**
 * Hiding and blocking against a real Postgres, because both turned on what
 * SQL does with null and with rows a mock would not have. Skipped unless
 * MODERATION_TEST_DATABASE_URL names a migrated database.
 */
const url = process.env.MODERATION_TEST_DATABASE_URL;
const run = url ? describe : describe.skip;

run('hidden posts and blocks, against a real database', () => {
  let prisma: PrismaClient;
  let feed: FeedService;
  let moderation: ModerationService;
  let delivery: RecordingDelivery;
  const stamp = Date.now();
  const [ada, ben, cy] = [0, 1, 2].map(() => randomUUID());
  const names = {
    [ada]: `adab${stamp}`,
    [ben]: `benb${stamp}`,
    [cy]: `cyb${stamp}`,
  };

  beforeAll(async () => {
    prisma = new PrismaClient({ datasources: { db: { url } } });
    delivery = new RecordingDelivery();
    moderation = new ModerationService(
      prisma as PrismaService,
      {
        uploadGated: () => Promise.resolve(false),
      } as unknown as EnforcementService,
    );
    feed = new FeedService(
      prisma as PrismaService,
      moderation,
      new RankingService(),
      delivery,
      new MediaScanQueue(prisma as PrismaService),
    );
    for (const id of [ada, ben, cy]) {
      await prisma.user.create({
        data: { id, username: names[id], email: `${names[id]}@example.test` },
      });
    }
  });

  afterAll(async () => {
    await prisma?.user.deleteMany({ where: { id: { in: [ada, ben, cy] } } });
    await prisma?.$disconnect();
  });

  it('keeps folders private and preserves the save across moves and deletion', async () => {
    const post = await feed.createPost(ada, { content: 'keep this one' });
    const a = await feed.writeFolder(cy, 'Reading');
    const b = await feed.writeFolder(cy, 'Books');
    await expect(feed.filePost(ben, post.id, a.id)).rejects.toThrow(
      'Folder not found.',
    );
    await expect(feed.folderPosts(ben, a.id)).rejects.toThrow();
    await expect(feed.writeFolder(ben, 'Other', a.id)).rejects.toThrow();
    expect((await feed.deleteFolder(ben, a.id)).count).toBe(0);
    await feed.filePost(cy, post.id, a.id);
    await feed.filePost(cy, post.id, b.id);
    expect((await feed.folderPosts(cy, a.id)).items).toHaveLength(0);
    expect((await feed.folderPosts(cy, b.id)).items[0].id).toBe(post.id);
    await feed.deleteFolder(cy, b.id);
    expect((await feed.currentFolder(cy, post.id)).folderId).toBeNull();
    expect((await feed.listSaved(cy)).items).toHaveLength(1);
    await feed.filePost(cy, post.id, a.id);
    await feed.unfilePost(cy, post.id);
    expect((await feed.listSaved(cy)).items).toHaveLength(1);
    await feed.setSaved(cy, post.id, false);
    expect((await feed.listSaved(cy)).items).toHaveLength(0);
  });

  it('pages past a moved or unfiled save', async () => {
    const source = await feed.writeFolder(cy, 'Source');
    const other = await feed.writeFolder(cy, 'Other');
    const foreign = await feed.writeFolder(ben, 'Private');
    for (const content of ['first', 'second', 'third']) {
      const post = await feed.createPost(ada, { content });
      await feed.filePost(cy, post.id, source.id);
    }
    const list = (id?: string) => feed.folderPosts(cy, source.id, 1, id);
    const all = await feed.folderPosts(cy, source.id);
    const first = await list();
    const cursor = first.nextCursor!;
    await expect(feed.folderPosts(ben, foreign.id, 1, cursor)).rejects.toThrow(
      'That page no longer exists.',
    );
    await feed.filePost(cy, first.items[0].id, other.id);
    const second = await list(cursor);
    expect(second.items[0].id).toBe(all.items[1].id);
    await feed.unfilePost(cy, second.items[0].id);
    const third = await list(second.nextCursor!);
    expect(third.items[0].id).toBe(all.items[2].id);
    expect(third.nextCursor).toBeNull();
  });

  it('hiding one post leaves an ordinary post in the feed', async () => {
    const hidden = await feed.createPost(ada, { content: 'hide me' });
    const plain = await feed.createPost(ada, { content: 'quotes nothing' });
    const quote = await feed.createPost(ada, {
      content: 'quoting the hidden one',
      quotedPostId: hidden.id,
    });
    await moderation.setHidden(cy, hidden.id, true);

    const where = await feed.visibleWhere({ authorId: ada }, cy);
    const ids = (
      await prisma.post.findMany({ where, select: { id: true } })
    ).map((post) => post.id);

    expect(ids).toContain(plain.id);
    expect(ids).not.toContain(hidden.id);
    expect(ids).not.toContain(quote.id);
  });

  it('a blocked account cannot like, repost, save or quote', async () => {
    const post = await feed.createPost(ada, { content: 'mine' });
    await moderation.setBlocked(ada, ben, true);

    await expect(feed.setLiked(ben, post.id, true)).rejects.toThrow(
      'Post not found.',
    );
    await expect(feed.setReposted(ben, post.id, true)).rejects.toThrow(
      'Post not found.',
    );
    await expect(feed.setSaved(ben, post.id, true)).rejects.toThrow(
      'Post not found.',
    );
    await expect(
      feed.createPost(ben, { content: 'look at this', quotedPostId: post.id }),
    ).rejects.toThrow('Post not found.');

    const after = await prisma.post.findUniqueOrThrow({
      where: { id: post.id },
      select: { likeCount: true, repostCount: true },
    });
    expect(after).toEqual({ likeCount: 0, repostCount: 0 });
    // Somebody not involved in the block is unaffected.
    await expect(feed.setLiked(cy, post.id, true)).resolves.toMatchObject({
      liked: true,
    });
  });

  it('cannot answer a comment by somebody who blocked them', async () => {
    const post = await feed.createPost(cy, { content: 'a third person' });
    const comment = await feed.addComment(post.id, ada, 'ada says');

    await expect(
      feed.addComment(post.id, ben, 'ben answers', comment.id),
    ).rejects.toThrow('Comment not found.');
  });

  it('refuses the muted word past the ceiling', async () => {
    await prisma.mute.createMany({
      data: Array.from({ length: ModerationService.maxMutes.WORD }, (_, i) => ({
        userId: cy,
        kind: 'WORD' as const,
        phrase: `word${i}`,
      })),
    });
    await expect(moderation.mutePhrase(cy, 'one more', true)).rejects.toThrow(
      /as many/,
    );
    // Muting one already muted is not a new one.
    await expect(moderation.mutePhrase(cy, 'word3', true)).resolves.toEqual({
      muted: true,
    });
  });
});
