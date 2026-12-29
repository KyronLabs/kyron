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
 * Editing a post against a real Postgres: the window, the hashtags filed
 * again, and mentions told once. Skipped unless MODERATION_TEST_DATABASE_URL
 * names a migrated database (see docs/MODERATION.md), because CI has none.
 */
const url = process.env.MODERATION_TEST_DATABASE_URL;
const run = url ? describe : describe.skip;

run('editing a post, against a real database', () => {
  let prisma: PrismaClient;
  let feed: FeedService;
  let delivery: RecordingDelivery;
  const stamp = Date.now();
  const [ada, ben, cy] = [0, 1, 2].map(() => randomUUID());
  const names = {
    [ada]: `ada${stamp}`,
    [ben]: `ben${stamp}`,
    [cy]: `cy${stamp}`,
  };

  beforeAll(async () => {
    prisma = new PrismaClient({ datasources: { db: { url } } });
    delivery = new RecordingDelivery();
    feed = new FeedService(
      prisma as PrismaService,
      new ModerationService(
        prisma as PrismaService,
        {
          uploadGated: () => Promise.resolve(false),
        } as unknown as EnforcementService,
      ),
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

  it('preserves a signed clip across retries, edits and viewers', async () => {
    const original = process.env;
    const music = 'v6:76543:30:0';
    process.env = {
      ...original,
      KYRON_MUSIC_PREVIEW: 'true',
      KYRON_MUSIC_CATALOGUE: 'false',
      KYRON_VK_MUSIC: 'true',
      KYRON_VK_HOST: 'abcdefghijklmnopqrst.supabase.co',
      KYRON_VK_STORAGE_KEY: 'fixture',
      KYRON_VK_CATALOGUE: JSON.stringify([
        {
          id: 76543,
          documentId: '123',
          title: 'Fixture',
          artist: 'Test',
          credit: 'Test',
          worldwideInteractive: true,
          licenseId: 'test-only',
          expiresAtMs: Date.now() + 3600000,
          bytes: 720000,
          sha256: 'b'.repeat(64),
        },
      ]),
    };
    try {
      const input = { content: '', music, clientRequestId: randomUUID() };
      const post = await feed.createPost(ada, input);
      expect((await feed.createPost(ada, input)).id).toBe(post.id);
      expect((await feed.getPost(post.id, ben)).music).toBe(music);
      await feed.editPost(ada, post.id, { content: 'Listen' });
      await feed.editPost(ada, post.id, { content: '' });
      expect((await feed.getPost(post.id, cy)).music).toBe(music);
    } finally {
      process.env = original;
    }
  });

  it('keeps a note through a caption edit and a retried send', async () => {
    const note = {
      title: 'A day',
      body: 'First line\nSecond line',
      paper: 'pine',
      format: [0, 161, 166, 3],
    };
    const input = { content: '', note, clientRequestId: randomUUID() };
    const post = await feed.createPost(ada, input);
    expect(post.note).toEqual(note);
    expect((await feed.createPost(ada, input)).id).toBe(post.id);
    await feed.editPost(ada, post.id, { content: 'A caption' });
    const edited = await feed.editPost(ada, post.id, { content: '' });
    expect(edited.note).toEqual(note);
    expect((await feed.getPost(post.id, ben)).note).toEqual(note);
  });

  it('rejects an empty note with no caption', async () => {
    await expect(
      feed.createPost(ada, {
        content: '',
        note: { title: 'Title', body: '   ', paper: 'classic' },
      }),
    ).rejects.toThrow('Invalid note length');
  });

  it('changes the words and marks it edited, inside the window', async () => {
    const post = await feed.createPost(ada, {
      content: `first take #dawn with @${names[ben]}`,
    });
    const at = new Date(post.createdAt.getTime() + 5 * 60_000);

    const edited = await feed.editPost(
      ada,
      post.id,
      { content: `second take #dusk with @${names[cy]}` },
      at,
    );

    expect(edited.content).toBe(`second take #dusk with @${names[cy]}`);
    expect(edited.editedAt?.getTime()).toBe(at.getTime());
    // Filed under its new tag only.
    const tags = await prisma.postHashtag.findMany({
      where: { postId: post.id },
      select: { hashtag: { select: { tag: true } } },
    });
    expect(tags.map((t) => t.hashtag.tag)).toEqual(['dusk']);
    // Ben is no longer named; Cy is, and is told.
    const mentioned = await prisma.mention.findMany({
      where: { postId: post.id },
      select: { userId: true },
    });
    expect(mentioned.map((m) => m.userId)).toEqual([cy]);
  });

  it('tells nobody twice', async () => {
    const post = await feed.createPost(ada, {
      content: `hello @${names[ben]}`,
    });
    const before = await prisma.mention.count({ where: { postId: post.id } });
    await feed.editPost(ada, post.id, {
      content: `hello again @${names[ben]}`,
    });
    expect(await prisma.mention.count({ where: { postId: post.id } })).toBe(
      before,
    );
  });

  it('refuses after the window, and refuses anybody else', async () => {
    const post = await feed.createPost(ada, { content: 'settled' });
    const late = new Date(post.createdAt.getTime() + 16 * 60_000);

    await expect(
      feed.editPost(ada, post.id, { content: 'changed' }, late),
    ).rejects.toThrow('first 15 minutes');
    await expect(
      feed.editPost(ben, post.id, { content: 'mine now' }),
    ).rejects.toThrow('Post not found');
  });
});
