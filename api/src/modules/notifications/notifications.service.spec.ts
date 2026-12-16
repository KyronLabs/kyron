import { NotificationsService } from './notifications.service';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';

const ME = 'me';

function actor(id: string) {
  return { id, name: id, username: id, profile: { avatarUrl: null } };
}

function at(minutesAgo: number): Date {
  return new Date(Date.now() - minutesAgo * 60_000);
}

interface Rows {
  likes?: unknown[];
  comments?: unknown[];
  reposts?: unknown[];
  follows?: unknown[];
  mentions?: unknown[];
  gifts?: unknown[];
  purchases?: unknown[];
  refunds?: unknown[];
  withdrawals?: unknown[];
  decisions?: unknown[];
  dismissed?: { notificationId: string }[];
  blocks?: { blockerId: string; blockedId: string }[];
  seenAt?: Date | null;
  counts?: Partial<
    Record<
      | 'like'
      | 'comment'
      | 'repost'
      | 'follow'
      | 'gift'
      | 'purchase'
      | 'refund'
      | 'withdrawal',
      number
    >
  >;
}

function serviceWith(rows: Rows = {}) {
  const where: Record<string, unknown> = {};

  const capture =
    (key: string, result: unknown[]) =>
    (args: { where?: unknown }): Promise<unknown[]> => {
      where[key] = args?.where;
      return Promise.resolve(result);
    };

  const prisma = {
    user: {
      findUnique: jest
        .fn()
        .mockResolvedValue({ notificationsSeenAt: rows.seenAt ?? null }),
      update: jest.fn().mockResolvedValue({}),
    },
    block: {
      findMany: jest.fn().mockResolvedValue(rows.blocks ?? []),
    },
    notificationDismissal: {
      findMany: jest.fn().mockResolvedValue(rows.dismissed ?? []),
      upsert: jest.fn().mockResolvedValue({}),
    },
    mention: {
      findMany: jest.fn(capture('mention', rows.mentions ?? [])),
      count: jest.fn().mockResolvedValue(0),
    },
    moderationAction: {
      findMany: jest.fn(capture('decision', rows.decisions ?? [])),
    },
    appeal: {
      findMany: jest.fn().mockResolvedValue([]),
    },
    report: {
      findMany: jest.fn().mockResolvedValue([]),
    },
    postLike: {
      findMany: jest.fn(capture('like', rows.likes ?? [])),
      count: jest.fn().mockResolvedValue(rows.counts?.like ?? 0),
    },
    comment: {
      findMany: jest.fn(capture('comment', rows.comments ?? [])),
      count: jest.fn().mockResolvedValue(rows.counts?.comment ?? 0),
    },
    repost: {
      findMany: jest.fn(capture('repost', rows.reposts ?? [])),
      count: jest.fn().mockResolvedValue(rows.counts?.repost ?? 0),
    },
    follow: {
      findMany: jest.fn(capture('follow', rows.follows ?? [])),
      count: jest.fn().mockResolvedValue(rows.counts?.follow ?? 0),
    },
    gift: {
      findMany: jest.fn(capture('gift', rows.gifts ?? [])),
      count: jest.fn().mockResolvedValue(rows.counts?.gift ?? 0),
    },
    googlePlayPurchase: {
      // Also the order lookup behind refund rows; a test with both set
      // would see the orders overwrite the capture, and reads none.
      findMany: jest.fn(capture('purchase', rows.purchases ?? [])),
      count: jest.fn().mockResolvedValue(rows.counts?.purchase ?? 0),
    },
    financialSourceRecord: {
      findMany: jest.fn(capture('refund', rows.refunds ?? [])),
      count: jest.fn().mockResolvedValue(rows.counts?.refund ?? 0),
    },
    creatorWithdrawal: {
      findMany: jest.fn(capture('withdrawal', rows.withdrawals ?? [])),
      count: jest.fn().mockResolvedValue(rows.counts?.withdrawal ?? 0),
    },
  };

  return {
    svc: new NotificationsService(prisma as unknown as PrismaService),
    prisma,
    where,
  };
}

describe('NotificationsService', () => {
  it('puts every kind on one list, newest first', async () => {
    const { svc } = serviceWith({
      likes: [
        {
          id: 'l1',
          createdAt: at(30),
          postId: 'p1',
          user: actor('ana'),
          post: { content: 'a post' },
        },
      ],
      comments: [
        {
          id: 'c1',
          createdAt: at(5),
          postId: 'p1',
          content: 'nice one',
          author: actor('bo'),
          post: { content: 'a post' },
        },
      ],
      follows: [{ id: 'f1', createdAt: at(60), follower: actor('cy') }],
    });

    const { items } = await svc.list(ME);

    expect(items.map((row) => row.id)).toEqual([
      'comment:c1',
      'like:l1',
      'follow:f1',
    ]);
    expect(items[0].content).toBe('nice one');
    expect(items[0].actor?.username).toBe('bo');
    // A reply's row carries the reply, so it can open the reply itself.
    expect(items[0].commentId).toBe('c1');
    // A follow is about the account, not about any one post.
    expect(items[2].postId).toBeNull();
  });

  it('puts a purchase and a refund on the list with what moved', async () => {
    const { svc, prisma } = serviceWith({
      purchases: [
        {
          id: 'p1',
          createdAt: at(10),
          productId: 'coins_500',
          orderId: 'GPA.3333-2069-3850-37060',
          coinAmount: 500,
        },
      ],
      refunds: [
        {
          id: 'r1',
          occurredAt: at(5),
          amount: null,
          relatedIds: { purchaseId: 'p1' },
          payload: { verifiedRefundCoins: 500 },
        },
      ],
    });
    void prisma;

    // The refund's order lookup reads the same purchase rows the purchase
    // kind does, so the order's id and product name the refund row too.
    const { items } = await svc.list(ME);

    expect(items.map((row) => row.id)).toEqual(['refund:r1', 'purchase:p1']);
    expect(items[0].kind).toBe('refund');
    expect(items[0].wallet).toEqual({
      coins: 500,
      productId: 'coins_500',
      orderId: 'GPA.3333-2069-3850-37060',
    });
    expect(items[0].actor).toBeNull();
    expect(items[1].kind).toBe('purchase');
    expect(items[1].wallet).toEqual({
      coins: 500,
      productId: 'coins_500',
      orderId: 'GPA.3333-2069-3850-37060',
    });
  });

  it('keeps ids apart when two tables share a row id', async () => {
    const { svc } = serviceWith({
      likes: [
        {
          id: 'same',
          createdAt: at(1),
          postId: 'p1',
          user: actor('ana'),
          post: { content: 'x' },
        },
      ],
      reposts: [
        {
          id: 'same',
          createdAt: at(2),
          postId: 'p1',
          user: actor('bo'),
          post: { content: 'x' },
        },
      ],
    });

    const { items } = await svc.list(ME);

    expect(new Set(items.map((row) => row.id)).size).toBe(2);
  });

  it('never reports what the reader did to their own post', async () => {
    const { svc, where } = serviceWith();

    await svc.list(ME);

    expect(where.like).toMatchObject({ userId: { not: ME } });
    expect(where.comment).toMatchObject({ authorId: { not: ME } });
    expect(where.follow).toMatchObject({ followerId: { not: ME } });
  });

  it('leaves out anybody either side has blocked', async () => {
    const { svc, where } = serviceWith({
      blocks: [
        { blockerId: ME, blockedId: 'rude' },
        { blockerId: 'hostile', blockedId: ME },
      ],
    });

    await svc.list(ME);

    expect(where.like).toMatchObject({
      userId: {
        notIn: expect.arrayContaining(['rude', 'hostile']) as string[],
      },
    });
  });

  it('is unread until the screen has been opened past it', async () => {
    const { svc } = serviceWith({
      seenAt: at(10),
      likes: [
        {
          id: 'old',
          createdAt: at(20),
          postId: 'p1',
          user: actor('ana'),
          post: { content: 'x' },
        },
        {
          id: 'new',
          createdAt: at(2),
          postId: 'p1',
          user: actor('bo'),
          post: { content: 'x' },
        },
      ],
    });

    const { items } = await svc.list(ME);

    expect(items.find((row) => row.id === 'like:new')?.unread).toBe(true);
    expect(items.find((row) => row.id === 'like:old')?.unread).toBe(false);
  });

  it('asks only the kind a tab wants', async () => {
    const { svc, prisma } = serviceWith();

    await svc.list(ME, { kind: 'follow' });

    expect(prisma.follow.findMany).toHaveBeenCalled();
    expect(prisma.postLike.findMany).not.toHaveBeenCalled();
    expect(prisma.comment.findMany).not.toHaveBeenCalled();
  });

  it('offers a cursor only while a page comes back full', async () => {
    const full = Array.from({ length: 2 }, (_, index) => ({
      id: `l${index}`,
      createdAt: at(index + 1),
      postId: 'p1',
      user: actor('ana'),
      post: { content: 'x' },
    }));

    const { svc } = serviceWith({ likes: full });
    const page = await svc.list(ME, { limit: 2 });
    expect(page.nextCursor).toBe(full[1].createdAt.toISOString());

    const { svc: shortSvc } = serviceWith({ likes: full });
    const short = await shortSvc.list(ME, { limit: 5 });
    expect(short.nextCursor).toBeNull();
  });

  it('adds the badge up across all four kinds', async () => {
    const { svc } = serviceWith({
      counts: { like: 3, comment: 2, repost: 1, follow: 4 },
    });

    await expect(svc.unreadCount(ME)).resolves.toEqual({ count: 10 });
  });

  it('trims a long post down to a snippet', async () => {
    const { svc } = serviceWith({
      likes: [
        {
          id: 'l1',
          createdAt: at(1),
          postId: 'p1',
          user: actor('ana'),
          post: { content: 'w'.repeat(200) },
        },
      ],
    });

    const { items } = await svc.list(ME);

    expect(items[0].postSnippet).toHaveLength(91);
    expect(items[0].postSnippet?.endsWith('…')).toBe(true);
  });

  it('opening the screen moves the watermark forward', async () => {
    const { svc, prisma } = serviceWith();

    const { seenAt } = await svc.markSeen(ME);

    expect(prisma.user.update).toHaveBeenCalledWith({
      where: { id: ME },
      data: { notificationsSeenAt: seenAt },
    });
  });

  describe('a dismissed row', () => {
    const like = (id: string) => ({
      id,
      createdAt: at(30),
      postId: 'p1',
      user: actor('ana'),
      post: { content: 'a post' },
    });

    it('is asked for by name: the query leaves it out, not the merge', async () => {
      const { svc, where } = serviceWith({
        likes: [like('l1'), like('l2')],
        dismissed: [{ notificationId: 'like:l1' }],
      });

      await svc.list(ME);

      expect(where.like).toMatchObject({ id: { notIn: ['l1'] } });
    });

    it('keeps its page full: the query leaves it out, not the merge', async () => {
      const { svc, where } = serviceWith({
        likes: [like('l1')],
        dismissed: [{ notificationId: 'like:l1' }],
      });

      await svc.list(ME);

      expect(where.like).toMatchObject({ id: { notIn: ['l1'] } });
    });

    it('is off the badge too', async () => {
      const { svc, prisma } = serviceWith({
        counts: { like: 3 },
        dismissed: [{ notificationId: 'like:l1' }],
      });

      await svc.unreadCount(ME);

      const [counted] = prisma.postLike.count.mock.calls as [
        [{ where?: unknown }],
      ];
      expect(counted?.[0].where).toMatchObject({ id: { notIn: ['l1'] } });
    });

    it('leaves out a dismissed mention, in the mention query itself', async () => {
      const { svc, where } = serviceWith({
        mentions: [
          { id: 'm1', createdAt: at(10), postId: 'p1', author: actor('ana') },
        ],
        dismissed: [{ notificationId: 'mention:m1' }],
      });

      await svc.list(ME, { mentions: true });

      expect(where.mention).toMatchObject({ id: { notIn: ['m1'] } });
    });

    it('leaves out a dismissed row from Kyron, whose id carries the event', async () => {
      const decision = {
        id: 'a1',
        number: 12,
        kind: 'REMOVE',
        rule: 'SPAM',
        target: 'POST',
        endsAt: null,
        createdAt: at(15),
        snapshot: null,
      };
      const { svc } = serviceWith({
        decisions: [decision],
        dismissed: [
          { notificationId: 'account:decision:a1' },
          { notificationId: 'account:reversal:a1' },
        ],
      });

      const { items } = await svc.list(ME, { moderation: true });

      expect(items).toEqual([]);
    });

    it('records the wish not to see the row again', async () => {
      const { svc, prisma } = serviceWith();

      await expect(svc.dismiss(ME, 'like:l1')).resolves.toEqual({
        dismissed: true,
      });
      const [recorded] = prisma.notificationDismissal.upsert.mock.calls as [
        [{ where?: unknown }],
      ];
      expect(recorded?.[0].where).toMatchObject({
        userId_notificationId: { userId: ME, notificationId: 'like:l1' },
      });
    });

    it('declines an id the list never served', async () => {
      const { svc, prisma } = serviceWith();

      await expect(svc.dismiss(ME, 'not-a-notification')).rejects.toThrow();
      await expect(svc.dismiss(ME, 'like:')).rejects.toThrow();
      await expect(svc.dismiss(ME, 'account:decision:')).rejects.toThrow();
      expect(prisma.notificationDismissal.upsert).not.toHaveBeenCalled();
    });
  });

  describe('gifts', () => {
    const gift = {
      id: 'g1',
      createdAt: at(2),
      postId: 'p1',
      type: 'fire',
      coins: 5,
      sender: actor('cy'),
      post: { content: 'a post' },
    };

    it('leaves them out for an app that did not ask, which would call them likes', async () => {
      const { svc, prisma } = serviceWith({
        gifts: [gift],
        counts: { gift: 3 },
      });

      const { items } = await svc.list(ME);
      const { count } = await svc.unreadCount(ME);

      expect(items).toHaveLength(0);
      expect(count).toBe(0);
      expect(prisma.gift.findMany).not.toHaveBeenCalled();
      expect(prisma.gift.count).not.toHaveBeenCalled();
    });

    it('lists them, naming the gift, for an app that asked', async () => {
      const { svc } = serviceWith({ gifts: [gift] });

      const { items } = await svc.list(ME, { gifts: true });

      expect(items).toEqual([
        expect.objectContaining({
          id: 'gift:g1',
          kind: 'gift',
          postId: 'p1',
          postSnippet: 'a post',
          gift: {
            type: 'fire',
            coins: 5,
            name: 'Fire',
            emoji: '🔥',
            onComment: false,
          },
          content: null,
        }),
      ]);
      expect(items[0].actor?.id).toBe('cy');
    });

    it('says when a gift went to your reply, and quotes the reply', async () => {
      const { svc } = serviceWith({
        gifts: [
          { ...gift, commentId: 'c7', comment: { content: 'thanks all' } },
        ],
      });

      const { items } = await svc.list(ME, { gifts: true });

      expect(items[0]).toMatchObject({
        kind: 'gift',
        postId: 'p1',
        content: 'thanks all',
        commentId: 'c7',
        gift: { onComment: true },
      });
    });

    it('counts them on the badge for an app that asked', async () => {
      const { svc } = serviceWith({ counts: { like: 1, gift: 2 } });

      expect(await svc.unreadCount(ME, { gifts: true })).toEqual({ count: 3 });
    });

    it('leaves out a gift whose sender has since gone, and anybody blocked', async () => {
      const { svc, where } = serviceWith({
        gifts: [{ ...gift, sender: null }],
        blocks: [{ blockerId: ME, blockedId: 'dee' }],
      });

      const { items } = await svc.list(ME, { gifts: true });

      expect(items).toHaveLength(0);
      expect(where.gift).toMatchObject({
        recipientId: ME,
        senderId: { not: null, notIn: [ME, 'dee'] },
      });
    });
  });

  describe('withdrawals', () => {
    const finished = (id: string, status: string, minutesAgo: number) => ({
      id,
      coinAmount: 100,
      currency: 'USD',
      fiatAmountMinor: 850n,
      status,
      completedAt: at(minutesAgo),
    });

    it('puts a paid or failed withdrawal on the list with what it was', async () => {
      const { svc } = serviceWith({
        withdrawals: [finished('w1', 'PAID', 2), finished('w2', 'FAILED', 5)],
      });

      const { items } = await svc.list(ME);

      expect(items.map((row) => row.id)).toEqual([
        'withdrawal:w1',
        'withdrawal:w2',
      ]);
      expect(items[0]).toMatchObject({
        kind: 'withdrawal',
        actor: null,
        withdrawal: {
          withdrawalId: 'w1',
          coins: 100,
          status: 'PAID',
          currency: 'USD',
          fiatAmountMinor: '850',
        },
      });
      expect(items[1].withdrawal).toMatchObject({ status: 'FAILED' });
    });

    it("asks only for this reader's finished withdrawals", async () => {
      const { svc, where } = serviceWith();

      await svc.list(ME);

      expect(where.withdrawal).toMatchObject({
        creatorId: ME,
        status: { in: ['PAID', 'FAILED', 'REVERSED'] },
      });
    });

    it('counts a fresh one on the badge', async () => {
      const { svc } = serviceWith({
        counts: { like: 1, withdrawal: 2 },
      });

      await expect(svc.unreadCount(ME)).resolves.toEqual({ count: 3 });
    });
  });
});
