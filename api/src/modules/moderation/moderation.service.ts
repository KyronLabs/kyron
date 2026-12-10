import {
  BadRequestException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import {
  InterestKind,
  MuteKind,
  ReportReason,
  ReportTarget,
} from '@prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { EnforcementService } from './enforcement.service';
import { InterestTaste } from '../feed/interest-taste';

/** One "show more" or "not interested", as Settings lists it. */
export interface InterestSignalView {
  postId: string;
  kind: InterestKind;
  givenAt: string;
  /** How much of it the rankings still read: 1 when new, fading to 0. */
  strength: number;
  excerpt: string;
  author: {
    id: string;
    name: string | null;
    username: string | null;
    avatarUrl: string | null;
  };
  topics: string[];
  hashtags: string[];
}

/** Everything one reader has asked not to see, read in a single round trip. */
export interface FeedFilters {
  blockedUserIds: string[];
  mutedUserIds: string[];
  mutedPostIds: string[];
  hiddenPostIds: string[];
  mutedPhrases: string[];
}

@Injectable()
export class ModerationService {
  private readonly logger = new Logger(ModerationService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly enforcement: EnforcementService,
  ) {}

  /**
   * The reader's filters, gathered once per feed request.
   *
   * Applied in the query rather than in the client. Hiding a blocked account's
   * posts after they have been sent is not blocking -- the content still
   * arrived, and anything that reads the response can see it.
   */
  /**
   * Whether what this account posts next waits for its scan before anyone
   * but the author sees it: the strike system's throttle-first step. See
   * EnforcementService.uploadGated and docs/MODERATION_AUTOMATION.md,
   * Phase 4.
   */
  async uploadGated(userId: string): Promise<boolean> {
    return this.enforcement.uploadGated(userId);
  }

  /**
   * The reader's filters, gathered once per feed request.
   *
   * Applied in the query rather than in the client. Hiding a blocked account's
   * posts after they have been sent is not blocking -- the content still
   * arrived, and anything that reads the response can see it.
   */
  async filtersFor(userId: string): Promise<FeedFilters> {
    const [blocks, blockedBy, mutes, hidden] = await Promise.all([
      this.prisma.block.findMany({
        where: { blockerId: userId },
        select: { blockedId: true },
      }),
      // Blocking cuts both ways: someone who blocked you does not appear in
      // your feed either, or blocking would be a one-way mute.
      this.prisma.block.findMany({
        where: { blockedId: userId },
        select: { blockerId: true },
      }),
      this.prisma.mute.findMany({
        where: { userId },
        select: {
          kind: true,
          targetUserId: true,
          targetPostId: true,
          phrase: true,
        },
      }),
      this.prisma.hiddenPost.findMany({
        where: { userId },
        select: { postId: true },
      }),
    ]);

    return {
      blockedUserIds: [
        ...blocks.map((b) => b.blockedId),
        ...blockedBy.map((b) => b.blockerId),
      ],
      mutedUserIds: mutes
        .filter((m) => m.kind === MuteKind.USER && m.targetUserId)
        .map((m) => m.targetUserId as string),
      mutedPostIds: mutes
        .filter((m) => m.kind === MuteKind.THREAD && m.targetPostId)
        .map((m) => m.targetPostId as string),
      mutedPhrases: mutes
        .filter((m) => m.kind === MuteKind.WORD && m.phrase)
        .map((m) => m.phrase as string),
      hiddenPostIds: hidden.map((h) => h.postId),
    };
  }

  async setBlocked(userId: string, targetId: string, blocked: boolean) {
    if (userId === targetId) {
      throw new NotFoundException('You cannot block yourself.');
    }

    if (blocked) {
      await this.requireRoom(
        this.prisma.block.count({ where: { blockerId: userId } }),
        ModerationService.maxBlocks,
        'You have blocked as many accounts as Kyron allows. Unblock one first.',
      );
      await this.prisma.block.upsert({
        where: {
          blockerId_blockedId: { blockerId: userId, blockedId: targetId },
        },
        create: { blockerId: userId, blockedId: targetId },
        update: {},
      });
      // Blocking severs the follow in both directions, or the block would
      // leave a follower who cannot see anything but is still counted.
      await this.prisma.follow.deleteMany({
        where: {
          OR: [
            { followerId: userId, followingId: targetId },
            { followerId: targetId, followingId: userId },
          ],
        },
      });
    } else {
      await this.prisma.block.deleteMany({
        where: { blockerId: userId, blockedId: targetId },
      });
    }

    return { blocked };
  }

  async muteUser(userId: string, targetId: string, muted: boolean) {
    if (userId === targetId) {
      throw new NotFoundException('You cannot mute yourself.');
    }
    return this.setMute(
      userId,
      MuteKind.USER,
      { targetUserId: targetId },
      muted,
    );
  }

  async muteThread(userId: string, postId: string, muted: boolean) {
    return this.setMute(
      userId,
      MuteKind.THREAD,
      { targetPostId: postId },
      muted,
    );
  }

  /** Words and tags share a mechanism: both are matched against post text. */
  async mutePhrase(userId: string, phrase: string, muted: boolean) {
    const normalised = phrase.trim().toLowerCase();
    if (!normalised) throw new NotFoundException('Nothing to mute.');
    return this.setMute(userId, MuteKind.WORD, { phrase: normalised }, muted);
  }

  async listMutedPhrases(userId: string) {
    const rows = await this.prisma.mute.findMany({
      where: { userId, kind: MuteKind.WORD },
      select: { id: true, phrase: true, createdAt: true },
      orderBy: { createdAt: 'desc' },
    });
    return { items: rows };
  }

  async listMutedUsers(userId: string) {
    const rows = await this.prisma.mute.findMany({
      where: { userId, kind: MuteKind.USER },
      select: {
        id: true,
        createdAt: true,
        targetUser: {
          select: {
            id: true,
            name: true,
            username: true,
            verifiedAt: true,
            profile: { select: { avatarUrl: true } },
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    return {
      items: rows
        .filter((row) => row.targetUser)
        .map((row) => ({
          id: row.targetUser!.id,
          name: row.targetUser!.name,
          username: row.targetUser!.username,
          avatarUrl: row.targetUser!.profile?.avatarUrl ?? null,
          verified: !!row.targetUser!.verifiedAt,
          mutedAt: row.createdAt,
        })),
    };
  }

  async listBlockedUsers(userId: string) {
    const rows = await this.prisma.block.findMany({
      where: { blockerId: userId },
      select: {
        createdAt: true,
        blocked: {
          select: {
            id: true,
            name: true,
            username: true,
            verifiedAt: true,
            profile: { select: { avatarUrl: true } },
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    return {
      items: rows.map((row) => ({
        id: row.blocked.id,
        name: row.blocked.name,
        username: row.blocked.username,
        avatarUrl: row.blocked.profile?.avatarUrl ?? null,
        verified: !!row.blocked.verifiedAt,
        blockedAt: row.createdAt,
      })),
    };
  }

  async setHidden(userId: string, postId: string, hidden: boolean) {
    if (hidden) {
      await this.prisma.hiddenPost.upsert({
        where: { userId_postId: { userId, postId } },
        create: { userId, postId },
        update: {},
      });
      // Hiding is a passing gesture, so it never refuses: past the ceiling
      // the oldest ones lapse instead. They are long off the feed by then.
      const stale = await this.prisma.hiddenPost.findMany({
        where: { userId },
        orderBy: { createdAt: 'desc' },
        skip: ModerationService.maxHiddenPosts,
        select: { id: true },
      });
      if (stale.length) {
        await this.prisma.hiddenPost.deleteMany({
          where: { id: { in: stale.map((row) => row.id) } },
        });
      }
    } else {
      await this.prisma.hiddenPost.deleteMany({ where: { userId, postId } });
    }
    return { hidden };
  }

  /**
   * "Show more posts like this" or "Not interested in this".
   *
   * Read by the Home and Explore rankings, mostly as what the post was about
   * and gently as who wrote it, and fading with age (InterestTaste). Giving
   * one again renews it: the date it is faded from is the last tap, not the
   * first. "Not interested" also hides the post that prompted it, which is
   * the part the reader can see working.
   */
  async setInterest(userId: string, postId: string, kind: InterestKind) {
    await this.prisma.interestSignal.upsert({
      where: { userId_postId: { userId, postId } },
      create: { userId, postId, kind },
      update: { kind, createdAt: new Date() },
    });

    if (kind === InterestKind.LESS) {
      await this.setHidden(userId, postId, true);
    }
    return { kind };
  }

  /**
   * Takes a signal back: the toast's Undo, and Settings.
   *
   * Undoing "not interested" brings the post back too. It was hidden by
   * that tap and by nothing else the reader can see, so leaving it hidden
   * would be undoing half of what they did.
   */
  async clearInterest(userId: string, postId: string) {
    const signal = await this.prisma.interestSignal.findUnique({
      where: { userId_postId: { userId, postId } },
      select: { kind: true },
    });
    if (!signal) return { cleared: false };

    await this.prisma.interestSignal.deleteMany({ where: { userId, postId } });
    if (signal.kind === InterestKind.LESS) {
      await this.setHidden(userId, postId, false);
    }
    return { cleared: true };
  }

  /**
   * The reader's signals still shaping their feeds, newest first, each with
   * enough of its post to recognise it and how much is left of it.
   *
   * So "not interested" is never a setting nobody can find: everything the
   * rankings are reading about the reader from these two buttons is here,
   * and each can be taken back.
   */
  async listInterest(userId: string): Promise<InterestSignalView[]> {
    const now = new Date();
    const rows = await this.prisma.interestSignal.findMany({
      where: { userId, createdAt: { gte: InterestTaste.since(now) } },
      orderBy: { createdAt: 'desc' },
      take: ModerationService.signalsListed,
      select: {
        kind: true,
        createdAt: true,
        post: {
          select: {
            id: true,
            content: true,
            deletedAt: true,
            author: {
              select: {
                id: true,
                name: true,
                username: true,
                profile: { select: { avatarUrl: true } },
              },
            },
            topics: { select: { interest: { select: { name: true } } } },
            hashtags: { select: { hashtag: { select: { tag: true } } } },
          },
        },
      },
    });

    return rows.flatMap((row) => {
      const post = row.post;
      if (!post || post.deletedAt) return [];
      return [
        {
          postId: post.id,
          kind: row.kind,
          givenAt: row.createdAt.toISOString(),
          strength: InterestTaste.weight(row.createdAt, now),
          excerpt: ModerationService.excerpt(post.content),
          author: {
            id: post.author.id,
            name: post.author.name,
            username: post.author.username,
            avatarUrl: post.author.profile?.avatarUrl ?? null,
          },
          topics: post.topics.map((t) => t.interest.name),
          hashtags: post.hashtags.map((h) => h.hashtag.tag),
        },
      ];
    });
  }

  /** How many signals Settings lists. More than anybody taps in a window. */
  static readonly signalsListed = 200;

  /** The first line or so of a post, to recognise it by. */
  static excerpt(content: string): string {
    const flat = content.replace(/\s+/g, ' ').trim();
    return flat.length <= 140 ? flat : `${flat.slice(0, 139).trimEnd()}…`;
  }

  static readonly maxBlocks = 2000;
  static readonly maxHiddenPosts = 1000;
  static readonly maxMutes: Record<MuteKind, number> = {
    [MuteKind.WORD]: 200,
    [MuteKind.THREAD]: 500,
    [MuteKind.USER]: 1000,
  };

  private async requireRoom(
    count: Promise<number>,
    ceiling: number,
    message: string,
  ): Promise<void> {
    if ((await count) >= ceiling) throw new BadRequestException(message);
  }

  private async setMute(
    userId: string,
    kind: MuteKind,
    target: { targetUserId?: string; targetPostId?: string; phrase?: string },
    muted: boolean,
  ) {
    const where = {
      userId,
      kind,
      targetUserId: target.targetUserId ?? null,
      targetPostId: target.targetPostId ?? null,
      phrase: target.phrase ?? null,
    };

    if (muted) {
      // Every one of these goes into every feed query this account makes
      // (FeedService.withFilters), a muted word as a scan of its own. Without
      // a ceiling one account could make its own requests as slow as it
      // liked.
      await this.requireRoom(
        this.prisma.mute.count({ where: { userId, kind, NOT: where } }),
        ModerationService.maxMutes[kind],
        'You have muted as many of these as Kyron allows. Remove one first.',
      );
      // deleteMany then create rather than upsert: the unique index spans four
      // nullable columns, and Prisma cannot address a compound unique whose
      // members are null.
      await this.prisma.mute.deleteMany({ where });
      await this.prisma.mute.create({ data: where });
    } else {
      await this.prisma.mute.deleteMany({ where });
    }
    return { muted };
  }

  /**
   * Files a report.
   *
   * The reported content is copied into the report as it stood. Without that a
   * report becomes unreviewable the moment its subject edits or deletes what
   * was reported, which is the first thing anyone does.
   */
  async report(
    reporterId: string,
    target: ReportTarget,
    targetId: string,
    reason: ReportReason,
    detail?: string,
  ) {
    const snapshot = await this.snapshotOf(reporterId, target, targetId);
    if (snapshot === null) throw new NotFoundException('Nothing to report.');

    const report = await this.prisma.report.upsert({
      where: {
        reporterId_target_targetId: { reporterId, target, targetId },
      },
      // A second report of the same thing by the same person is the same
      // complaint. Updating rather than inserting keeps one report per person,
      // so a repeat cannot make one objection look like many.
      create: { reporterId, target, targetId, reason, detail, snapshot },
      update: { reason, detail },
      select: { id: true, status: true, createdAt: true },
    });

    this.logger.log(`report ${report.id}: ${target} ${targetId} (${reason})`);
    // Somebody on the team hears it arrived. A report used to be written
    // down here and read by nobody: one sat unopened for as long as there
    // was nobody whose job it was, and no screen to open it on.
    await this.enforcement.reportFiled(reason).catch(() => undefined);
    return report;
  }

  private async snapshotOf(
    reporterId: string,
    target: ReportTarget,
    targetId: string,
  ): Promise<string | null> {
    if (target === ReportTarget.COMMUNITY_MESSAGE) {
      // Only by somebody who could read it: a member of the community it was
      // said in, while it is still up. Anybody else is reporting an id.
      const message = await this.prisma.communityChatMessage.findFirst({
        where: {
          id: targetId,
          deletedAt: null,
          chat: {
            deletedAt: null,
            community: {
              deletedAt: null,
              members: { some: { userId: reporterId } },
            },
          },
        },
        select: {
          body: true,
          senderId: true,
          chat: {
            select: { name: true, community: { select: { slug: true } } },
          },
          media: { select: { kind: true } },
          poll: {
            select: {
              options: { orderBy: { position: 'asc' }, select: { text: true } },
            },
          },
        },
      });
      if (!message) return null;
      // What it carried, in words, so the record says a picture or a poll
      // was there even after the message is gone -- and a poll's answers,
      // which can be the abuse as much as its question.
      const carried = [
        message.media.length > 0
          ? `[${message.media.map((m) => m.kind.toLowerCase()).join(', ')}]`
          : '',
        message.poll
          ? `[poll: ${message.poll.options.map((o) => o.text).join(' / ')}]`
          : '',
      ]
        .filter(Boolean)
        .join(' ');
      return (
        `community chat message by ${message.senderId} in ` +
        `c/${message.chat.community.slug} › ${message.chat.name}: ${message.body}` +
        (carried ? ` ${carried}` : '')
      );
    }
    if (target === ReportTarget.POST) {
      const post = await this.prisma.post.findUnique({
        where: { id: targetId },
        select: { content: true, authorId: true },
      });
      return post ? `post by ${post.authorId}: ${post.content}` : null;
    }
    if (target === ReportTarget.COMMENT) {
      const comment = await this.prisma.comment.findUnique({
        where: { id: targetId },
        select: { content: true, authorId: true },
      });
      return comment
        ? `comment by ${comment.authorId}: ${comment.content}`
        : null;
    }
    if (target !== ReportTarget.USER) return null;
    const user = await this.prisma.user.findUnique({
      where: { id: targetId },
      select: { username: true, name: true },
    });
    return user
      ? `account @${user.username ?? '?'} (${user.name ?? '?'})`
      : null;
  }
}
