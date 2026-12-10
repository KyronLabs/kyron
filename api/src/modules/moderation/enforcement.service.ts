import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import {
  AccountStatus,
  AppealStatus,
  MediaKind,
  ModerationKind,
  Prisma,
  ReportReason,
  ReportStatus,
  ReportTarget,
  UserRole,
} from '@prisma/client';

import { emailHash } from '../../common/guards/standing';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { SupabaseService } from '../../infrastructure/supabase/supabase.service';
import { DeliveryService } from '../push/delivery.service';
import type { PushKey } from '../push/copy/en';
import { type PushText, say } from '../push/push-text';

/** Who is asking, as AuthGuard resolved them. */
export interface Staff {
  id: string;
  role: UserRole;
}

/** An account as the team sees it beside a case. */
export interface AccountSummary {
  id: string;
  name: string | null;
  username: string | null;
  avatarUrl: string | null;
  role: UserRole;
  status: AccountStatus;
  suspendedUntil: Date | null;
  createdAt: Date;
  /** Carries the verified badge. */
  verified: boolean;
  /** Decisions against it that still stand. */
  standingActions: number;
}

/** One reported thing, with everything said about it. */
export interface QueueItem {
  target: ReportTarget;
  targetId: string;
  /** Whose it is: the author, or the account itself. Null once deleted. */
  subject: AccountSummary | null;
  /** What it says now. Null when it has been deleted. */
  content: string | null;
  /** What it said when it was first reported. */
  snapshot: string | null;
  /** The post a comment is on, so the app can open it in place. */
  postId: string | null;
  /**
   * What a reported community chat message carried, with links that last
   * a quarter of an hour. The team cannot open the chat -- they are not in
   * the community -- and a photo reported as abuse is judged by looking at
   * it. Kept through a community moderator's delete, which keeps the files
   * for this. Empty for anything else.
   */
  media: { id: string; kind: MediaKind; url: string }[];
  /**
   * What a reported community chat message said before each of its edits,
   * oldest first. An edit after a report would otherwise quietly replace
   * the words being judged; the case shows what was there. Empty for
   * anything that keeps no edit history.
   */
  edits: { body: string; editedAt: Date }[];
  reasons: { reason: ReportReason; count: number }[];
  reports: {
    id: string;
    reason: ReportReason;
    detail: string | null;
    createdAt: Date;
    /** Null when the machine filed it and no person is behind it. */
    reporter: { id: string; username: string | null } | null;
  }[];
  firstAt: Date;
  lastAt: Date;
  /** Somebody may be at risk. Read first. */
  urgent: boolean;
  /**
   * Why this case jumped its arrival time, when it did: `reports` for a
   * crowd reporting the same thing within an hour, `reach` for a post too
   * widely seen to leave waiting. Urgent cases read before these; these
   * before everything else.
   */
  boost: 'reports' | 'reach' | null;
}

/** A decision as the account it is about sees it. */
export interface ActionView {
  id: string;
  number: number;
  kind: ModerationKind;
  rule: ReportReason;
  message: string;
  target: ReportTarget | null;
  targetId: string | null;
  snapshot: string | null;
  endsAt: Date | null;
  createdAt: Date;
  seen: boolean;
  reversedAt: Date | null;
  reversal: string | null;
  appeal: {
    status: AppealStatus;
    statement: string;
    response: string | null;
    createdAt: Date;
    decidedAt: Date | null;
  } | null;
  /** Until when an appeal will be taken. Null when one cannot be made. */
  appealBy: Date | null;
}

/** What the team additionally sees about a decision. */
export interface StaffActionView extends ActionView {
  note: string | null;
  moderator: { id: string; username: string | null } | null;
  subject: AccountSummary | null;
}

export interface ActInput {
  subjectId?: string;
  kind: ModerationKind;
  rule: ReportReason;
  message: string;
  note?: string;
  target?: ReportTarget;
  targetId?: string;
  /** Whether the content comes down too. Default yes. */
  removeContent?: boolean;
  days?: number;
}

const STAFF: ReadonlySet<UserRole> = new Set([
  UserRole.ADMIN,
  UserRole.MODERATOR,
]);

/** Reasons that mean somebody may be in danger: they go to the top. */
const URGENT: ReadonlySet<ReportReason> = new Set([
  ReportReason.CHILD_SAFETY,
  ReportReason.SELF_HARM,
  ReportReason.VIOLENCE,
]);

const OPEN = [ReportStatus.RECEIVED, ReportStatus.REVIEWING];

const DAY = 86_400_000;

/** Rules, as a notice names them. */
/** Each rule as a push names it, in the reader's language: the app's own
 * names for them. Anything else is "Kyron's rules", said as a sentence. */
const RULE_KEYS: Record<Exclude<ReportReason, 'SOMETHING_ELSE'>, PushKey> = {
  SPAM: 'rule_spam',
  HARASSMENT: 'rule_harassment',
  HATE: 'rule_hate',
  VIOLENCE: 'rule_violence',
  SELF_HARM: 'rule_self_harm',
  SEXUAL_CONTENT: 'rule_sexual_content',
  CHILD_SAFETY: 'rule_child_safety',
  MISINFORMATION: 'rule_misinformation',
  IMPERSONATION: 'rule_impersonation',
  INTELLECTUAL_PROPERTY: 'rule_intellectual_property',
  ILLEGAL_GOODS: 'rule_illegal_goods',
};

/** What the machine asks [EnforcementService] to do, without a person. */
export interface AutoActInput {
  /** Whose account the decision is about, when it is about an account. */
  subjectId?: string;
  kind: ModerationKind;
  rule: ReportReason;
  /** What the account is told, in Kyron's words. */
  message: string;
  /** For the team only: what the machine saw, and why it acted. */
  note: string;
  /** The content the decision is about, when it is about one. */
  target?: ReportTarget;
  targetId?: string;
}

/**
 * Enforcing the rules: deciding about reports, telling the account why,
 * and hearing its appeal.
 *
 * Kyron had a report button and nothing behind it -- reports were written
 * down and never read, the account status column was set by nothing, and a
 * suspended account could do everything. See docs/MODERATION.md for the
 * policy; this is what carries it out.
 *
 * Everything an account is told comes from here, in the words of whoever
 * decided, with the rule it broke and what it said. Nothing is done to an
 * account that it is not told about, and nothing it is told cannot be
 * appealed.
 */
@Injectable()
export class EnforcementService {
  private readonly logger = new Logger(EnforcementService.name);

  /**
   * How long a decision can be appealed. Six months: the EU's Digital
   * Services Act asks platforms it covers for at least that, and nothing
   * about a smaller service makes a shorter window fairer.
   */
  static readonly APPEAL_DAYS = 180;

  /** The longest suspension. Anything longer is a ban, and should say so. */
  static readonly MAX_SUSPENSION_DAYS = 365;

  /**
   * How far back a decision still counts as a strike against its account.
   * Long, on purpose: the point is the pattern, and a warning from six
   * weeks ago is the same account as this one.
   */
  static readonly strikeWindowDays = Number(
    process.env.MODERATION_STRIKES_WINDOW_DAYS || 180,
  );

  /**
   * At this many strikes the machine proposes that a person reviews the
   * account. It proposes: the case waits in the queue, and only a person
   * can suspend anybody.
   */
  static readonly strikesForReview = Number(
    process.env.MODERATION_STRIKES_FOR_REVIEW || 3,
  );

  /** How far back a confirmed removal keeps an account's uploads gated. */
  static readonly gateWindowDays = Number(
    process.env.MODERATION_GATE_WINDOW_DAYS || 90,
  );

  /**
   * At this many live removals in the gate window, what the account posts
   * next waits for its scan before anyone but the author sees it.
   */
  static readonly gateAfter = Number(process.env.MODERATION_GATE_AFTER || 2);

  /**
   * How many reports within the same hour make a case jump the line. Each
   * person's report counts once, so this is a crowd, not a brigade of one.
   * 0 keeps the queue in arrival order.
   */
  static readonly reportBurst = Number(
    process.env.MODERATION_REPORT_BURST || 5,
  );

  /**
   * A post seen by this many distinct accounts makes whatever is said about
   * it worth reading sooner: reach is what turns a bad post into an
   * incident. 0 keeps the queue in arrival order.
   */
  static readonly viralViews = Number(
    process.env.MODERATION_VIRAL_VIEWS || 10_000,
  );

  constructor(
    private readonly prisma: PrismaService,
    private readonly delivery: DeliveryService,
    // Optional so a spec that does not look at chat media can build this
    // without a store; the app always has one (ModerationModule).
    @Optional() private readonly storage?: SupabaseService,
  ) {}

  static isStaff(role: UserRole): boolean {
    return STAFF.has(role);
  }

  // ---- The queue ------------------------------------------------------------

  /**
   * Open reports, one entry per reported thing.
   *
   * Grouped because ten people reporting one post is one decision, not ten,
   * and the count is part of what the reviewer needs to see. Urgent reasons
   * first, then oldest first: the longest wait is the one owed an answer.
   */
  async reportQueue(staff: Staff): Promise<{ items: QueueItem[] }> {
    this.assertStaff(staff);

    const reports = await this.prisma.report.findMany({
      where: { status: { in: OPEN } },
      orderBy: { createdAt: 'asc' },
      take: 500,
      select: {
        id: true,
        target: true,
        targetId: true,
        reason: true,
        detail: true,
        snapshot: true,
        createdAt: true,
        reporter: { select: { id: true, username: true } },
      },
    });

    const groups = new Map<string, typeof reports>();
    for (const report of reports) {
      const key = `${report.target}:${report.targetId}`;
      groups.set(key, [...(groups.get(key) ?? []), report]);
    }

    const ids = (target: ReportTarget) =>
      [...groups.values()]
        .filter((g) => g[0].target === target)
        .map((g) => g[0].targetId);
    const [posts, comments, chatMessages] = await Promise.all([
      this.prisma.post.findMany({
        where: { id: { in: ids(ReportTarget.POST) } },
        select: { id: true, authorId: true, content: true, deletedAt: true },
      }),
      this.prisma.comment.findMany({
        where: { id: { in: ids(ReportTarget.COMMENT) } },
        select: {
          id: true,
          authorId: true,
          content: true,
          deletedAt: true,
          postId: true,
        },
      }),
      this.prisma.communityChatMessage.findMany({
        where: { id: { in: ids(ReportTarget.COMMUNITY_MESSAGE) } },
        select: {
          id: true,
          senderId: true,
          body: true,
          deletedAt: true,
          media: {
            orderBy: { position: 'asc' },
            select: { id: true, kind: true, privatePath: true },
          },
          edits: {
            orderBy: { editedAt: 'asc' },
            select: { body: true, editedAt: true },
          },
        },
      }),
    ]);
    const chatMediaOf = await this.chatMediaLinks(chatMessages);
    const postById = new Map(posts.map((p) => [p.id, p]));

    // What makes a case jump the line it arrived in: a crowd saying the same
    // thing within an hour, or a post too widely seen to leave waiting. The
    // impressions table already counted the reach; this only reads it. See
    // docs/MODERATION_AUTOMATION.md, Phase 5.
    const hourAgo = new Date(Date.now() - 3_600_000);
    const viewsOf = new Map<string, number>();
    if (EnforcementService.viralViews > 0) {
      const postIds = [...groups.values()]
        .filter((g) => g[0].target === ReportTarget.POST)
        .map((g) => g[0].targetId);
      if (postIds.length > 0) {
        const viewed = await this.prisma.postImpression.groupBy({
          by: ['postId'],
          where: { postId: { in: postIds } },
          _count: { postId: true },
        });
        for (const v of viewed) viewsOf.set(v.postId, v._count.postId);
      }
    }
    const commentById = new Map(comments.map((c) => [c.id, c]));
    const chatMessageById = new Map(chatMessages.map((m) => [m.id, m]));

    const subjectOf = (
      target: ReportTarget,
      id: string,
    ): string | undefined => {
      switch (target) {
        case ReportTarget.USER:
          return id;
        case ReportTarget.POST:
          return postById.get(id)?.authorId;
        case ReportTarget.COMMENT:
          return commentById.get(id)?.authorId;
        case ReportTarget.COMMUNITY_MESSAGE:
          return chatMessageById.get(id)?.senderId;
        default:
          return unreachable(target);
      }
    };
    const subjectIds = [
      ...new Set(
        [...groups.values()]
          .map((g) => subjectOf(g[0].target, g[0].targetId))
          .filter((id): id is string => !!id),
      ),
    ];
    const subjects = new Map(
      (await this.summaries(subjectIds)).map((s) => [s.id, s]),
    );

    const items = [...groups.values()].map((group): QueueItem => {
      const { target, targetId } = group[0];
      const post = postById.get(targetId);
      const comment = commentById.get(targetId);
      const chatMessage = chatMessageById.get(targetId);
      const live = (() => {
        switch (target) {
          case ReportTarget.POST:
            return post && !post.deletedAt ? post.content : null;
          case ReportTarget.COMMENT:
            return comment && !comment.deletedAt ? comment.content : null;
          case ReportTarget.COMMUNITY_MESSAGE:
            return chatMessage && !chatMessage.deletedAt
              ? chatMessage.body
              : null;
          case ReportTarget.USER:
            return null;
          default:
            return unreachable(target);
        }
      })();
      const subjectId = subjectOf(target, targetId);

      const counts = new Map<ReportReason, number>();
      for (const r of group)
        counts.set(r.reason, (counts.get(r.reason) ?? 0) + 1);

      return {
        target,
        targetId,
        subject: subjectId ? (subjects.get(subjectId) ?? null) : null,
        content: live,
        snapshot: readable(group[0].snapshot),
        media: chatMediaOf.get(targetId) ?? [],
        edits: chatMessage?.edits ?? [],
        postId:
          target === ReportTarget.POST
            ? targetId
            : target === ReportTarget.COMMENT
              ? (comment?.postId ?? null)
              : null,
        reasons: [...counts.entries()]
          .map(([reason, count]) => ({ reason, count }))
          .sort((a, b) => b.count - a.count),
        reports: group.map((r) => ({
          id: r.id,
          reason: r.reason,
          detail: r.detail,
          createdAt: r.createdAt,
          reporter: r.reporter,
        })),
        firstAt: group[0].createdAt,
        lastAt: group[group.length - 1].createdAt,
        urgent: group.some((r) => URGENT.has(r.reason)),
        boost:
          EnforcementService.reportBurst > 0 &&
          group.filter((r) => r.createdAt >= hourAgo).length >=
            EnforcementService.reportBurst
            ? 'reports'
            : target === ReportTarget.POST &&
                EnforcementService.viralViews > 0 &&
                (viewsOf.get(targetId) ?? 0) >= EnforcementService.viralViews
              ? 'reach'
              : null,
      };
    });

    items.sort(
      (a, b) =>
        Number(b.urgent) - Number(a.urgent) ||
        Number(b.boost !== null) - Number(a.boost !== null) ||
        a.firstAt.getTime() - b.firstAt.getTime(),
    );
    return { items };
  }

  /**
   * Links, a quarter of an hour long, to what reported chat messages carry,
   * by message. Signed together. If the store cannot be reached the queue
   * still opens, without them.
   */
  private async chatMediaLinks(
    messages: {
      id: string;
      media: { id: string; kind: MediaKind; privatePath: string | null }[];
    }[],
  ): Promise<Map<string, QueueItem['media']>> {
    const byMessage = new Map<string, QueueItem['media']>();
    const paths = messages
      .flatMap((m) => m.media.map((f) => f.privatePath))
      .filter((p): p is string => !!p);
    if (paths.length === 0 || !this.storage) return byMessage;
    let links = new Map<string, string>();
    try {
      links = await this.storage.signPrivateMany(paths, 15 * 60);
    } catch (error) {
      this.logger.warn(`could not sign reported media: ${String(error)}`);
      return byMessage;
    }
    for (const message of messages) {
      byMessage.set(
        message.id,
        message.media
          .map((f) => ({
            id: f.id,
            kind: f.kind,
            url: (f.privatePath && links.get(f.privatePath)) ?? '',
          }))
          .filter((f) => f.url),
      );
    }
    return byMessage;
  }

  /** One account, with every decision about it and what is open against it. */
  async account(staff: Staff, subjectId: string) {
    this.assertStaff(staff);
    const [summary] = await this.summaries([subjectId]);
    if (!summary) throw new NotFoundException('No such account.');

    const [actions, reports] = await Promise.all([
      this.prisma.moderationAction.findMany({
        where: { subjectId },
        orderBy: { createdAt: 'desc' },
        include: actionInclude,
      }),
      this.prisma.report.count({
        where: {
          status: { in: OPEN },
          target: ReportTarget.USER,
          targetId: subjectId,
        },
      }),
    ]);

    return {
      account: summary,
      openReports: reports,
      actions: actions.map((a) => this.staffView(a, summary)),
    };
  }

  /** Closes the reports about one thing without doing anything to it. */
  async dismiss(
    staff: Staff,
    target: ReportTarget,
    targetId: string,
  ): Promise<{ dismissed: number }> {
    this.assertStaff(staff);
    const open = await this.prisma.report.findMany({
      where: { target, targetId, status: { in: OPEN } },
      select: { reporterId: true },
    });
    const { count } = await this.prisma.report.updateMany({
      where: { target, targetId, status: { in: OPEN } },
      data: {
        status: ReportStatus.DISMISSED,
        resolvedAt: new Date(),
        resolvedById: staff.id,
      },
    });
    this.tellReporters(
      open.map((r) => r.reporterId).filter((id): id is string => !!id),
      say('report_dismissed'),
    );
    // A person looked and found nothing: the hold the machine left while it
    // waited for exactly that answer lifts with the case, and the author,
    // who has been able to see their own post the whole time, is told it is
    // out.
    await this.releaseHold(target, targetId);
    return { dismissed: count };
  }

  /**
   * The wait is over: a person dismissed the case, or a clean scan let a
   * gate-held row out, and the hold lifts. The author is told their post or
   * reply is up -- the other half of the "being checked" the app shows
   * them -- but nothing more: nothing here says why the wait happened,
   * because nothing about the row was ever decided. A row with no hold
   * tells nobody. See docs/SENDING.md and
   * docs/MODERATION_AUTOMATION.md, Phases 2 and 4.
   */
  async releaseHold(target: ReportTarget, targetId: string): Promise<void> {
    if (target === ReportTarget.POST) {
      const lifted = await this.prisma.post.updateMany({
        where: { id: targetId, heldAt: { not: null } },
        data: { heldAt: null },
      });
      if (lifted.count === 0) return;
      const post = await this.prisma.post.findUnique({
        where: { id: targetId },
        select: { authorId: true },
      });
      if (post) {
        this.tellSubject(post.authorId, {
          title: 'Kyron',
          body: say('mod_held_post_up'),
        });
      }
    } else if (target === ReportTarget.COMMENT) {
      const lifted = await this.prisma.comment.updateMany({
        where: { id: targetId, heldAt: { not: null } },
        data: { heldAt: null },
      });
      if (lifted.count === 0) return;
      const comment = await this.prisma.comment.findUnique({
        where: { id: targetId },
        select: { authorId: true },
      });
      if (comment) {
        this.tellSubject(comment.authorId, {
          title: 'Kyron',
          body: say('mod_held_reply_up'),
        });
      }
    }
  }

  // ---- Deciding --------------------------------------------------------------

  /**
   * One decision: content taken down, an account warned, suspended or
   * banned -- or content taken down and the account restricted, as one
   * decision with one notice and one appeal.
   */
  async act(staff: Staff, input: ActInput): Promise<StaffActionView> {
    this.assertStaff(staff);

    const content =
      input.target && input.target !== ReportTarget.USER
        ? await this.contentOf(input.target, input.targetId)
        : null;
    if (
      input.kind === ModerationKind.REMOVE &&
      (!content || input.removeContent === false)
    ) {
      throw new BadRequestException('Say which post or comment to remove.');
    }
    const subjectId = content?.authorId ?? input.subjectId;
    if (!subjectId) throw new BadRequestException('Say whose account.');
    if (content && input.subjectId && input.subjectId !== content.authorId) {
      throw new BadRequestException(
        'That post or comment belongs to a different account.',
      );
    }
    if (input.kind === ModerationKind.SUSPEND) {
      const days = input.days ?? 0;
      if (
        !Number.isInteger(days) ||
        days < 1 ||
        days > EnforcementService.MAX_SUSPENSION_DAYS
      ) {
        throw new BadRequestException(
          `A suspension is 1 to ${EnforcementService.MAX_SUSPENSION_DAYS} days.`,
        );
      }
    }

    const subject = await this.prisma.user.findUnique({
      where: { id: subjectId },
      select: { id: true, role: true, status: true, email: true },
    });
    if (!subject || subject.status === AccountStatus.DELETED) {
      throw new NotFoundException('That account no longer exists.');
    }
    this.assertMayAct(staff, subject);

    const now = new Date();
    const action = await this.prisma.$transaction(async (tx) => {
      const removed =
        content &&
        input.target &&
        input.targetId &&
        input.removeContent !== false
          ? await this.takeDown(tx, input.target, input.targetId)
          : false;

      const created = await tx.moderationAction.create({
        data: {
          subjectId,
          moderatorId: staff.id,
          kind: input.kind,
          rule: input.rule,
          message: input.message.trim(),
          note: input.note?.trim() || null,
          target: content ? input.target : null,
          targetId: content ? input.targetId : null,
          removedContent: removed,
          snapshot: content?.text ?? null,
          endsAt:
            input.kind === ModerationKind.SUSPEND
              ? new Date(now.getTime() + (input.days ?? 0) * DAY)
              : null,
        },
      });

      if (input.kind === ModerationKind.BAN) {
        await tx.bannedIdentity.upsert({
          where: { emailHash: emailHash(subject.email) },
          create: { emailHash: emailHash(subject.email), actionId: created.id },
          update: { actionId: created.id },
        });
      }
      // Whatever the machine held this content back with is spent: a
      // person's decision supersedes the wait it was holding for.
      if (content && input.targetId && input.target === ReportTarget.POST) {
        await tx.post.updateMany({
          where: { id: input.targetId, heldAt: { not: null } },
          data: { heldAt: null },
        });
      } else if (
        content &&
        input.targetId &&
        input.target === ReportTarget.COMMENT
      ) {
        await tx.comment.updateMany({
          where: { id: input.targetId, heldAt: { not: null } },
          data: { heldAt: null },
        });
      }
      await this.applyStanding(tx, subjectId);

      // Every open report this answers: the ones about the content, and,
      // for a decision about the account, the ones about the account.
      const answered: Prisma.ReportWhereInput[] = [];
      if (content && input.targetId) {
        answered.push({ target: input.target, targetId: input.targetId });
      }
      if (input.kind !== ModerationKind.REMOVE) {
        answered.push({ target: ReportTarget.USER, targetId: subjectId });
      }
      const reporters = answered.length
        ? await tx.report.findMany({
            where: { status: { in: OPEN }, OR: answered },
            select: { reporterId: true },
          })
        : [];
      if (answered.length) {
        await tx.report.updateMany({
          where: { status: { in: OPEN }, OR: answered },
          data: {
            status: ReportStatus.ACTIONED,
            actionId: created.id,
            resolvedAt: now,
            resolvedById: staff.id,
          },
        });
      }

      return {
        created,
        reporters: reporters
          .map((r) => r.reporterId)
          .filter((id): id is string => !!id),
      };
    });

    this.logger.log(
      `case ${action.created.number}: ${input.kind} ${subjectId} for ` +
        `${input.rule} by ${staff.id}`,
    );
    this.tellSubject(subjectId, noticeFor(action.created));
    this.tellReporters(action.reporters, say('report_actioned'));
    // The decision stands whatever the escalation does: the strike ladder is
    // a consequence of the record, not part of writing it, so a failure in
    // it is logged and left for the next decision to catch up on.
    await this.escalate(subjectId, subject.role).catch((error) =>
      this.logger.error(
        `escalation after case ${action.created.number} failed: ${String(error)}`,
      ),
    );

    return this.staffAction(action.created.id);
  }

  /**
   * One decision made by the machine, with nobody's name on it.
   *
   * The same record a person's decision would leave: an ordinary
   * `ModerationAction`, told about and appealable like any other, and an
   * urgent case in the same queue reports land in, filed by nobody because
   * nobody reported it. Nothing here decides about a member of the team:
   * the machine files the case and a person decides, which is the rule the
   * guard holds everybody else to too. See docs/MODERATION_AUTOMATION.md.
   */
  async autoAct(input: AutoActInput): Promise<{ decided: boolean }> {
    // The content, when this decision is about one: its author is the
    // subject, and what it said goes on the record. Gone already -- the
    // author deleted it while the machine was thinking -- is nobody to
    // decide about.
    let content: { authorId: string; text: string; deleted: boolean } | null;
    try {
      content =
        input.target && input.target !== ReportTarget.USER
          ? await this.contentOf(input.target, input.targetId)
          : null;
    } catch {
      return { decided: false };
    }
    if (content?.deleted) return { decided: false };
    const subjectId = content?.authorId ?? input.subjectId;
    if (!subjectId) return { decided: false };

    const subject = await this.prisma.user.findUnique({
      where: { id: subjectId },
      select: { id: true, role: true, status: true, email: true },
    });
    if (!subject || subject.status === AccountStatus.DELETED) {
      return { decided: false };
    }
    // Anything about the team stays human, whatever the machine saw.
    const decided = subject.role === UserRole.USER;

    const created = await this.prisma.$transaction(async (tx) => {
      type Case = {
        id: string;
        number: number;
        kind: ModerationKind;
        rule: ReportReason;
        target: ReportTarget | null;
        endsAt: Date | null;
      };
      let action: Case | null = null;
      let fresh = false;
      if (decided) {
        // A decision that already stands does not need making again: an
        // account uploading the same material again must not pile up
        // identical bans on the record, and a post is not removed twice.
        const standing = await tx.moderationAction.findFirst({
          where: {
            subjectId: subject.id,
            kind: input.kind,
            rule: input.rule,
            reversedAt: null,
            ...(content && input.target && input.targetId
              ? { target: input.target, targetId: input.targetId }
              : { target: null }),
          },
          select: {
            id: true,
            number: true,
            kind: true,
            rule: true,
            target: true,
            endsAt: true,
          },
        });
        if (standing) {
          action = standing;
        } else {
          fresh = true;
          const removed =
            content && input.target && input.targetId
              ? await this.takeDown(tx, input.target, input.targetId)
              : false;
          action = await tx.moderationAction.create({
            data: {
              subjectId: subject.id,
              moderatorId: null,
              kind: input.kind,
              rule: input.rule,
              message: input.message.trim(),
              note: input.note.trim() || null,
              target: content ? (input.target ?? null) : null,
              targetId: content ? (input.targetId ?? null) : null,
              removedContent: removed,
              snapshot: content?.text ?? null,
            },
          });
        }
        if (input.kind === ModerationKind.BAN) {
          await tx.bannedIdentity.upsert({
            where: { emailHash: emailHash(subject.email) },
            create: {
              emailHash: emailHash(subject.email),
              actionId: action.id,
            },
            update: { actionId: action.id },
          });
        }
        await this.applyStanding(tx, subject.id);

        // What the machine decided about, the machine also answered: the
        // open reports about the content, and, for a decision about the
        // account, the ones about the account. No person resolved these, so
        // no person's name goes on them.
        const answered: Prisma.ReportWhereInput[] = [];
        if (content && input.target && input.targetId) {
          answered.push({ target: input.target, targetId: input.targetId });
        }
        if (input.kind !== ModerationKind.REMOVE) {
          answered.push({ target: ReportTarget.USER, targetId: subject.id });
        }
        if (answered.length) {
          await tx.report.updateMany({
            where: { status: { in: OPEN }, OR: answered },
            data: {
              status: ReportStatus.ACTIONED,
              actionId: action.id,
              resolvedAt: new Date(),
            },
          });
        }
      }

      // The case the team works from. One machine report per thing, however
      // many uploads or scans triggered it.
      const caseTarget = content ? input.target! : ReportTarget.USER;
      const caseId = content ? input.targetId! : subject.id;
      const open = await tx.report.findFirst({
        where: {
          target: caseTarget,
          targetId: caseId,
          reason: input.rule,
          reporterId: null,
          status: { in: OPEN },
        },
        select: { id: true },
      });
      if (!open) {
        await tx.report.create({
          data: {
            reporterId: null,
            target: caseTarget,
            targetId: caseId,
            reason: input.rule,
            detail: input.note.trim(),
          },
        });
      }
      return { action, fresh };
    });

    if (created.action && created.fresh) {
      // Already-told news is not told again: the notice went out with the
      // first decision, and this upload only found it standing.
      this.logger.log(
        `case ${created.action.number}: ${input.kind} ${subject.id} for ` +
          `${input.rule} by the machine`,
      );
      this.tellSubject(subject.id, noticeFor(created.action));
    }
    await this.reportFiled(input.rule);
    // Only a fresh decision moves the count: an upload that found a
    // standing decision learned nothing the record did not already say.
    // As in act(): the decision stands whatever the escalation does.
    if (created.fresh)
      await this.escalate(subject.id, subject.role).catch((error) =>
        this.logger.error(
          `escalation after the machine's decision failed: ${String(error)}`,
        ),
      );
    return { decided: decided && !!created.action };
  }

  /**
   * The machine's not-quite-sure answer: the content is held back rather
   * than removed, and the case waits in the queue for a person.
   *
   * No decision is made here -- nothing restricts the account, so there is
   * nothing to appeal and nothing to be told yet. What holds the content is
   * a timestamp, and what lifts it is a person: dismissing the case, or
   * acting on it, either way the hold is over. See docs/MODERATION_AUTOMATION.md,
   * Phase 2.
   */
  async autoHold(input: {
    target: ReportTarget;
    targetId: string;
    rule: ReportReason;
    note: string;
  }): Promise<{ held: boolean }> {
    if (
      input.target !== ReportTarget.POST &&
      input.target !== ReportTarget.COMMENT
    ) {
      return { held: false };
    }
    let content: { authorId: string; text: string; deleted: boolean } | null;
    try {
      content = await this.contentOf(input.target, input.targetId);
    } catch {
      return { held: false };
    }
    if (!content || content.deleted) return { held: false };

    const held = await this.prisma.$transaction(async (tx) => {
      const now = new Date();
      const marked =
        input.target === ReportTarget.POST
          ? await tx.post.updateMany({
              where: { id: input.targetId, deletedAt: null, heldAt: null },
              data: { heldAt: now },
            })
          : await tx.comment.updateMany({
              where: { id: input.targetId, deletedAt: null, heldAt: null },
              data: { heldAt: now },
            });

      // The case that says why it is held, and only when this scan is what
      // held it: one per thing, however many scans saw the same doubt in it.
      if (marked.count > 0) {
        const open = await tx.report.findFirst({
          where: {
            target: input.target,
            targetId: input.targetId,
            reason: input.rule,
            reporterId: null,
            status: { in: OPEN },
          },
          select: { id: true },
        });
        if (!open) {
          await tx.report.create({
            data: {
              reporterId: null,
              target: input.target,
              targetId: input.targetId,
              reason: input.rule,
              detail: input.note.trim(),
            },
          });
        }
      }
      return marked.count > 0;
    });

    if (held) {
      this.logger.log(
        `${input.target.toLowerCase()} ${input.targetId} held for a person: ` +
          `${input.rule}`,
      );
      await this.reportFiled(input.rule);
    }
    return { held };
  }

  /**
   * The machine's too-doubtful-to-boost answer: the post stays up and loses
   * reach, and the account is told that and why.
   *
   * Demotion is the answer to the grey volume the other two bands would
   * otherwise pour into somebody's day: no case is filed, because there is
   * nothing for a person to decide -- nothing restricts the account, the
   * post is exactly as public as it was, and a wrongly demoted post cost a
   * little reach. What lifts it is a clean re-scan, which an edit asks for.
   * See docs/MODERATION_AUTOMATION.md, Phase 3.
   */
  async autoDemote(input: {
    targetId: string;
    rule: ReportReason;
    note: string;
  }): Promise<{ demoted: boolean }> {
    const now = new Date();
    const marked = await this.prisma.post.updateMany({
      // Not while a hold stands: a held post is already out of the feed
      // entirely, and the person who ends the hold should not inherit a
      // second judgment they were never shown.
      where: {
        id: input.targetId,
        deletedAt: null,
        heldAt: null,
        demotedAt: null,
      },
      data: { demotedAt: now },
    });
    if (marked.count === 0) return { demoted: false };

    this.logger.log(
      `post ${input.targetId} demoted: ${input.rule} (${input.note})`,
    );
    const post = await this.prisma.post.findUnique({
      where: { id: input.targetId },
      select: { authorId: true },
    });
    if (post) {
      const rule =
        input.rule === ReportReason.SOMETHING_ELSE
          ? say('mod_rules_general')
          : say('mod_rule', { rule: say(RULE_KEYS[input.rule]) });
      this.tellSubject(post.authorId, {
        title: 'Kyron',
        body: [say('mod_demoted_post'), rule],
      });
    }
    return { demoted: true };
  }

  /**
   * Whether what this account posts next waits for its scan before anyone
   * but the author sees it.
   *
   * The strike system's throttle-first step: not a punishment on the
   * record, a change to what happens between posting and being seen. The
   * account can still write everything it could, and its own posts are
   * visible to it immediately; what changes is that the machine looks
   * before the feed does.
   *
   * Derived from the record, like standing: a decision an appeal overturns
   * stops counting here the moment it is reversed. See
   * docs/MODERATION_AUTOMATION.md, Phase 4.
   */
  async uploadGated(userId: string): Promise<boolean> {
    if (EnforcementService.gateAfter <= 0) return false;
    const since = new Date(
      Date.now() - EnforcementService.gateWindowDays * DAY,
    );
    const removals = await this.prisma.moderationAction.count({
      where: {
        subjectId: userId,
        kind: ModerationKind.REMOVE,
        reversedAt: null,
        createdAt: { gte: since },
      },
    });
    return removals >= EnforcementService.gateAfter;
  }

  /**
   * What the record now says about an account, worked after a fresh
   * decision lands on it.
   *
   * Strikes are the decisions that still stand -- WARN and REMOVE alike,
   * whoever made them -- counted over the strike window. Past the review
   * line, one case is filed proposing that a person looks at the account:
   * deduplicated against the one already open, because a machine that
   * files the same proposal every time a repeat upload trips it is noise.
   * Crossing the line, or the gate's, tells the account -- both facts are
   * visible on its own record, and platforms that say nothing at the
   * threshold get the appeal only after the suspension. Nothing here
   * suspends, bans, or restricts: the case asks, a person decides.
   *
   * Called outside the decision's transaction, on purpose: the escalation
   * is a consequence of the record, not part of writing it, and a failure
   * here must not unmake a decision that stands.
   */
  private async escalate(subjectId: string, role: UserRole): Promise<void> {
    // Anything about the team stays human, whatever the record says.
    if (role !== UserRole.USER) return;

    const since = new Date(
      Date.now() - EnforcementService.strikeWindowDays * DAY,
    );
    const recent = await this.prisma.moderationAction.findMany({
      where: {
        subjectId,
        kind: { in: [ModerationKind.WARN, ModerationKind.REMOVE] },
        reversedAt: null,
        createdAt: { gte: since },
      },
      select: { number: true, kind: true, createdAt: true },
      orderBy: { createdAt: 'desc' },
    });
    const strikes = recent.length;
    const removals = recent.filter(
      (a) =>
        a.kind === ModerationKind.REMOVE &&
        a.createdAt.getTime() >=
          Date.now() - EnforcementService.gateWindowDays * DAY,
    ).length;

    if (strikes >= EnforcementService.strikesForReview) {
      const open = await this.prisma.report.findFirst({
        where: {
          target: ReportTarget.USER,
          targetId: subjectId,
          reporterId: null,
          status: { in: OPEN },
        },
        select: { id: true },
      });
      if (!open) {
        await this.prisma.report.create({
          data: {
            reporterId: null,
            target: ReportTarget.USER,
            targetId: subjectId,
            reason: ReportReason.SOMETHING_ELSE,
            detail:
              `${strikes} decisions still stand on this account within ` +
              `${EnforcementService.strikeWindowDays} days: cases ` +
              `${recent.map((a) => a.number).join(', ')}. The machine ` +
              `proposes a review; it does not suspend.`,
          },
        });
        await this.reportFiled(ReportReason.SOMETHING_ELSE);
        this.logger.log(
          `account ${subjectId} proposed for review: ${strikes} strikes`,
        );
      }
    }

    const said: PushText[] = [];
    if (strikes === EnforcementService.strikesForReview) {
      said.push(say('mod_strikes_review'));
    }
    if (removals === EnforcementService.gateAfter) {
      said.push(say('mod_gate_start'));
    }
    if (said.length > 0) {
      this.tellSubject(subjectId, { title: 'Kyron', body: said });
    }
  }

  /**
   * Undoes a decision the team now thinks was wrong, without waiting for an
   * appeal. Content comes back, restrictions lift, and the account is told.
   */
  async reverse(
    staff: Staff,
    actionId: string,
    reason: string,
  ): Promise<StaffActionView> {
    this.assertStaff(staff);
    const action = await this.prisma.moderationAction.findUnique({
      where: { id: actionId },
      include: { subject: { select: { id: true, role: true } } },
    });
    if (!action) throw new NotFoundException('No such decision.');
    if (action.reversedAt) {
      throw new ConflictException('That decision has already been undone.');
    }
    if (action.subject) this.assertMayAct(staff, action.subject);

    await this.prisma.$transaction(async (tx) => {
      await this.undo(tx, action, staff.id, reason.trim());
      // An appeal waiting on this has its answer.
      await tx.appeal.updateMany({
        where: { actionId, status: AppealStatus.OPEN },
        data: {
          status: AppealStatus.OVERTURNED,
          reviewerId: staff.id,
          response: reason.trim(),
          decidedAt: new Date(),
        },
      });
    });

    if (action.subjectId) {
      this.tellSubject(action.subjectId, {
        title: 'Kyron',
        // The team's own words follow as they wrote them.
        body: [
          say('mod_reversed', { number: String(action.number) }),
          reason.trim(),
        ],
      });
    }
    return this.staffAction(actionId);
  }

  // ---- Appeals: the team's side ---------------------------------------------

  async appealQueue(staff: Staff) {
    this.assertStaff(staff);
    const appeals = await this.prisma.appeal.findMany({
      where: { status: AppealStatus.OPEN },
      orderBy: { createdAt: 'asc' },
      take: 200,
      include: { action: { include: actionInclude } },
    });
    const subjects = new Map(
      (
        await this.summaries(
          appeals
            .map((a) => a.action.subjectId)
            .filter((id): id is string => !!id),
        )
      ).map((s) => [s.id, s]),
    );
    return {
      items: appeals.map((a) => ({
        id: a.id,
        statement: a.statement,
        createdAt: a.createdAt,
        action: this.staffView(
          a.action,
          a.action.subjectId
            ? (subjects.get(a.action.subjectId) ?? null)
            : null,
        ),
        /** Whether this reviewer made the decision being appealed. */
        ownDecision: a.action.moderatorId === staff.id,
      })),
    };
  }

  /**
   * Decides an appeal. A moderator cannot decide an appeal against their own
   * decision -- the point of an appeal is a second pair of eyes. An admin
   * can, because a team of one has no second pair; the record shows it.
   */
  async decide(
    staff: Staff,
    appealId: string,
    overturn: boolean,
    response: string,
  ) {
    this.assertStaff(staff);
    const appeal = await this.prisma.appeal.findUnique({
      where: { id: appealId },
      include: {
        action: { include: { subject: { select: { id: true, role: true } } } },
      },
    });
    if (!appeal) throw new NotFoundException('No such appeal.');
    if (appeal.status !== AppealStatus.OPEN) {
      throw new ConflictException('That appeal has already been decided.');
    }
    if (
      appeal.action.moderatorId === staff.id &&
      staff.role !== UserRole.ADMIN
    ) {
      throw new ForbiddenException(
        'You made this decision, so somebody else has to hear its appeal.',
      );
    }
    if (appeal.action.subject) this.assertMayAct(staff, appeal.action.subject);
    if (appeal.action.reversedAt && !overturn) {
      throw new ConflictException(
        'That decision has already been undone, so it cannot be upheld.',
      );
    }

    const text = response.trim();
    await this.prisma.$transaction(async (tx) => {
      if (overturn && !appeal.action.reversedAt) {
        await this.undo(tx, appeal.action, staff.id, text);
      }
      await tx.appeal.update({
        where: { id: appealId },
        data: {
          status: overturn ? AppealStatus.OVERTURNED : AppealStatus.UPHELD,
          reviewerId: staff.id,
          response: text,
          decidedAt: new Date(),
        },
      });
    });

    this.logger.log(
      `appeal on case ${appeal.action.number} ${overturn ? 'overturned' : 'upheld'} by ${staff.id}`,
    );
    this.tellSubject(appeal.userId, {
      title: 'Kyron',
      body: say(overturn ? 'appeal_accepted' : 'appeal_upheld', {
        number: String(appeal.action.number),
      }),
    });
    return { status: overturn ? AppealStatus.OVERTURNED : AppealStatus.UPHELD };
  }

  // ---- The account's own side ----------------------------------------------

  /**
   * Everything decided about this account, and what came of what it
   * reported. Answers a banned account too: it is the screen that says why.
   */
  async standing(userId: string) {
    const [user, actions, reports] = await Promise.all([
      this.prisma.user.findUnique({
        where: { id: userId },
        select: { status: true, suspendedUntil: true },
      }),
      this.prisma.moderationAction.findMany({
        where: { subjectId: userId },
        orderBy: { createdAt: 'desc' },
        take: 100,
        include: { appeal: true },
      }),
      this.prisma.report.findMany({
        where: {
          reporterId: userId,
          createdAt: { gte: new Date(Date.now() - 90 * DAY) },
        },
        orderBy: { createdAt: 'desc' },
        take: 50,
        select: {
          id: true,
          target: true,
          reason: true,
          status: true,
          snapshot: true,
          createdAt: true,
          resolvedAt: true,
        },
      }),
    ]);
    if (!user) throw new NotFoundException('No such account.');

    const views = actions.map((a) => this.view(a));
    return {
      status: user.status,
      until: user.suspendedUntil,
      appealDays: EnforcementService.APPEAL_DAYS,
      actions: views,
      unseen:
        actions.filter((a) => !a.seenAt).length +
        actions.filter((a) => a.appeal?.decidedAt && !a.appeal.seenAt).length,
      reports: reports.map((r) => ({
        id: r.id,
        target: r.target,
        reason: r.reason,
        about: readable(r.snapshot),
        createdAt: r.createdAt,
        outcome:
          r.status === ReportStatus.ACTIONED
            ? 'ACTIONED'
            : r.status === ReportStatus.DISMISSED
              ? 'DISMISSED'
              : 'PENDING',
        resolvedAt: r.resolvedAt,
      })),
    };
  }

  /** The account has read its notices and any answers to its appeals. */
  async markSeen(userId: string): Promise<{ seen: true }> {
    const now = new Date();
    await this.prisma.$transaction([
      this.prisma.moderationAction.updateMany({
        where: { subjectId: userId, seenAt: null },
        data: { seenAt: now },
      }),
      this.prisma.appeal.updateMany({
        where: { userId, decidedAt: { not: null }, seenAt: null },
        data: { seenAt: now },
      }),
    ]);
    return { seen: true };
  }

  /** Asks for a decision to be looked at again. Once per decision. */
  async appeal(
    userId: string,
    actionId: string,
    statement: string,
  ): Promise<ActionView> {
    const action = await this.prisma.moderationAction.findUnique({
      where: { id: actionId },
      include: { appeal: true },
    });
    // Somebody else's decision is answered as missing, not forbidden, so
    // this cannot be used to learn which case numbers exist.
    if (!action || action.subjectId !== userId) {
      throw new NotFoundException('No such decision on your account.');
    }
    if (action.appeal) {
      throw new ConflictException('You have already appealed this decision.');
    }
    if (action.reversedAt) {
      throw new ConflictException('This decision has already been reversed.');
    }
    if (!this.appealBy(action)) {
      throw new BadRequestException(
        `Decisions can be appealed for ${EnforcementService.APPEAL_DAYS} ` +
          'days, and this one is older than that.',
      );
    }

    try {
      await this.prisma.appeal.create({
        data: { actionId, userId, statement: statement.trim() },
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002'
      ) {
        throw new ConflictException('You have already appealed this decision.');
      }
      throw error;
    }

    await this.tellStaff(say('staff_appeal'));
    const fresh = await this.prisma.moderationAction.findUniqueOrThrow({
      where: { id: actionId },
      include: { appeal: true },
    });
    return this.view(fresh);
  }

  /** Tells the team a report arrived. Called by ModerationService.report. */
  async reportFiled(reason: ReportReason): Promise<void> {
    await this.tellStaff(
      say(URGENT.has(reason) ? 'staff_report_urgent' : 'staff_report'),
    );
  }

  // ---- Internals --------------------------------------------------------------

  private assertStaff(staff: Staff): void {
    if (!EnforcementService.isStaff(staff.role)) {
      // Not found rather than forbidden: an ordinary account has no reason
      // to learn these routes exist.
      throw new NotFoundException();
    }
  }

  /**
   * Nobody decides about themselves, and only an admin decides about
   * somebody on the team: otherwise one moderator could ban the rest.
   */
  private assertMayAct(staff: Staff, subject: { id: string; role: UserRole }) {
    if (subject.id === staff.id) {
      throw new ForbiddenException(
        'Somebody else has to decide about your own account.',
      );
    }
    if (subject.role !== UserRole.USER && staff.role !== UserRole.ADMIN) {
      throw new ForbiddenException(
        'Only an admin can act on an account that is on the team.',
      );
    }
  }

  /**
   * Puts the account's status in step with the decisions that stand: banned
   * if any ban does, suspended until the latest suspension still running,
   * active otherwise. Worked out from the decisions every time rather than
   * stepped, so reversing one never lifts another that still applies.
   */
  private async applyStanding(
    tx: Prisma.TransactionClient,
    userId: string,
  ): Promise<void> {
    const user = await tx.user.findUnique({
      where: { id: userId },
      select: { status: true },
    });
    if (!user || user.status === AccountStatus.DELETED) return;

    const live = await tx.moderationAction.findMany({
      where: {
        subjectId: userId,
        reversedAt: null,
        kind: { in: [ModerationKind.BAN, ModerationKind.SUSPEND] },
      },
      select: { kind: true, endsAt: true },
    });
    const now = Date.now();
    const banned = live.some((a) => a.kind === ModerationKind.BAN);
    const until = live
      .filter((a) => a.kind === ModerationKind.SUSPEND && a.endsAt)
      .map((a) => a.endsAt!.getTime())
      .filter((t) => t > now)
      .sort((a, b) => b - a)[0];

    await tx.user.update({
      where: { id: userId },
      data: banned
        ? { status: AccountStatus.BANNED, suspendedUntil: null }
        : until
          ? { status: AccountStatus.SUSPENDED, suspendedUntil: new Date(until) }
          : { status: AccountStatus.ACTIVE, suspendedUntil: null },
    });
  }

  /** Reverses one decision inside [tx]. */
  private async undo(
    tx: Prisma.TransactionClient,
    action: {
      id: string;
      kind: ModerationKind;
      subjectId: string | null;
      target: ReportTarget | null;
      targetId: string | null;
      removedContent: boolean;
    },
    by: string,
    reason: string,
  ): Promise<void> {
    await tx.moderationAction.update({
      where: { id: action.id },
      data: { reversedAt: new Date(), reversedById: by, reversal: reason },
    });
    if (action.removedContent && action.target && action.targetId) {
      await this.restore(tx, action.target, action.targetId);
    }
    if (action.kind === ModerationKind.BAN) {
      await tx.bannedIdentity.deleteMany({ where: { actionId: action.id } });
    }
    if (action.subjectId) await this.applyStanding(tx, action.subjectId);
  }

  private async contentOf(
    target: ReportTarget,
    targetId: string | undefined,
  ): Promise<{ authorId: string; text: string; deleted: boolean } | null> {
    if (!targetId) throw new BadRequestException('Say which one.');
    if (target === ReportTarget.POST) {
      const post = await this.prisma.post.findUnique({
        where: { id: targetId },
        select: { authorId: true, content: true, deletedAt: true },
      });
      if (!post) throw new NotFoundException('No such post.');
      return {
        authorId: post.authorId,
        text: post.content,
        deleted: post.deletedAt !== null,
      };
    }
    if (target === ReportTarget.COMMUNITY_MESSAGE) {
      const message = await this.prisma.communityChatMessage.findUnique({
        where: { id: targetId },
        select: { senderId: true, body: true, deletedAt: true },
      });
      if (!message) throw new NotFoundException('No such message.');
      return {
        authorId: message.senderId,
        text: message.body,
        deleted: message.deletedAt !== null,
      };
    }
    if (target !== ReportTarget.COMMENT) {
      throw new BadRequestException('Say which post, comment or message.');
    }
    const comment = await this.prisma.comment.findUnique({
      where: { id: targetId },
      select: { authorId: true, content: true, deletedAt: true },
    });
    if (!comment) throw new NotFoundException('No such comment.');
    return {
      authorId: comment.authorId,
      text: comment.content,
      deleted: comment.deletedAt !== null,
    };
  }

  /**
   * Takes content down the way its author deleting it would, counts
   * included. False when it was already down: then this decision did not
   * remove it, and reversing the decision will not bring it back.
   */
  private async takeDown(
    tx: Prisma.TransactionClient,
    target: ReportTarget,
    targetId: string,
  ): Promise<boolean> {
    const now = new Date();
    if (target === ReportTarget.POST) {
      const { count } = await tx.post.updateMany({
        where: { id: targetId, deletedAt: null },
        data: { deletedAt: now },
      });
      return count > 0;
    }
    if (target === ReportTarget.COMMUNITY_MESSAGE) {
      // Its words are kept, unlike its author deleting it, so reversing the
      // decision can put it back as it was.
      const { count } = await tx.communityChatMessage.updateMany({
        where: { id: targetId, deletedAt: null },
        data: { deletedAt: now },
      });
      await tx.communityChat.updateMany({
        where: { pinnedMessageId: targetId },
        data: { pinnedMessageId: null },
      });
      return count > 0;
    }
    if (target !== ReportTarget.COMMENT) return false;
    const comment = await tx.comment.findUnique({
      where: { id: targetId },
      select: { postId: true },
    });
    if (!comment) return false;
    const { count } = await tx.comment.updateMany({
      where: { id: targetId, deletedAt: null },
      data: { deletedAt: now },
    });
    // Off the number as well as out of the thread, as FeedService does.
    if (count > 0) {
      await tx.post.update({
        where: { id: comment.postId },
        data: { commentCount: { decrement: count } },
      });
    }
    return count > 0;
  }

  /** Puts back what [takeDown] removed. */
  private async restore(
    tx: Prisma.TransactionClient,
    target: ReportTarget,
    targetId: string,
  ): Promise<void> {
    if (target === ReportTarget.POST) {
      await tx.post.updateMany({
        where: { id: targetId, deletedAt: { not: null } },
        data: { deletedAt: null },
      });
      return;
    }
    if (target === ReportTarget.COMMUNITY_MESSAGE) {
      // Only what a decision took down: its words still there, and no
      // community moderator's name on the removal.
      await tx.communityChatMessage.updateMany({
        where: {
          id: targetId,
          deletedAt: { not: null },
          deletedById: null,
          body: { not: '' },
        },
        data: { deletedAt: null },
      });
      return;
    }
    if (target !== ReportTarget.COMMENT) return;
    const comment = await tx.comment.findUnique({
      where: { id: targetId },
      select: { postId: true },
    });
    if (!comment) return;
    const { count } = await tx.comment.updateMany({
      where: { id: targetId, deletedAt: { not: null } },
      data: { deletedAt: null },
    });
    if (count > 0) {
      await tx.post.update({
        where: { id: comment.postId },
        data: { commentCount: { increment: count } },
      });
    }
  }

  private async summaries(ids: string[]): Promise<AccountSummary[]> {
    if (ids.length === 0) return [];
    const [users, standing] = await Promise.all([
      this.prisma.user.findMany({
        where: { id: { in: ids } },
        select: {
          id: true,
          name: true,
          username: true,
          role: true,
          status: true,
          suspendedUntil: true,
          createdAt: true,
          verifiedAt: true,
          profile: { select: { avatarUrl: true } },
        },
      }),
      this.prisma.moderationAction.groupBy({
        by: ['subjectId'],
        where: { subjectId: { in: ids }, reversedAt: null },
        _count: { _all: true },
      }),
    ]);
    const counts = new Map(
      standing.map((s) => [s.subjectId, s._count._all] as const),
    );
    return users.map((u) => ({
      id: u.id,
      name: u.name,
      username: u.username,
      avatarUrl: u.profile?.avatarUrl ?? null,
      verified: !!u.verifiedAt,
      role: u.role,
      status: u.status,
      suspendedUntil: u.suspendedUntil,
      createdAt: u.createdAt,
      standingActions: counts.get(u.id) ?? 0,
    }));
  }

  private appealBy(action: {
    createdAt: Date;
    reversedAt: Date | null;
    appeal?: unknown;
  }): Date | null {
    if (action.reversedAt || action.appeal) return null;
    const by = new Date(
      action.createdAt.getTime() + EnforcementService.APPEAL_DAYS * DAY,
    );
    return by.getTime() > Date.now() ? by : null;
  }

  private view(
    a: Prisma.ModerationActionGetPayload<{ include: { appeal: true } }>,
  ): ActionView {
    return {
      id: a.id,
      number: a.number,
      kind: a.kind,
      rule: a.rule,
      message: a.message,
      target: a.target,
      targetId: a.targetId,
      snapshot: a.snapshot,
      endsAt: a.endsAt,
      createdAt: a.createdAt,
      seen: a.seenAt !== null,
      reversedAt: a.reversedAt,
      reversal: a.reversal,
      appeal: a.appeal
        ? {
            status: a.appeal.status,
            statement: a.appeal.statement,
            response: a.appeal.response,
            createdAt: a.appeal.createdAt,
            decidedAt: a.appeal.decidedAt,
          }
        : null,
      appealBy: this.appealBy(a),
    };
  }

  private staffView(
    a: Prisma.ModerationActionGetPayload<{ include: typeof actionInclude }>,
    subject: AccountSummary | null,
  ): StaffActionView {
    return {
      ...this.view(a),
      note: a.note,
      moderator: a.moderator,
      subject,
    };
  }

  private async staffAction(id: string): Promise<StaffActionView> {
    const action = await this.prisma.moderationAction.findUniqueOrThrow({
      where: { id },
      include: actionInclude,
    });
    const [subject] = action.subjectId
      ? await this.summaries([action.subjectId])
      : [];
    return this.staffView(action, subject ?? null);
  }

  private tellSubject(
    userId: string,
    push: { title: PushText; body: PushText },
  ): void {
    this.delivery.tell(
      userId,
      { type: 'moderation.updated' },
      { ...push, data: { type: 'moderation' } },
    );
  }

  private tellReporters(userIds: string[], body: PushText): void {
    const unique = [...new Set(userIds)];
    if (unique.length === 0) return;
    this.delivery.tellMany(
      unique,
      { type: 'moderation.updated' },
      // About a report, so a tap opens the reader's reports rather than
      // their account's standing, which this is not about.
      { title: 'Kyron', body, data: { type: 'moderation', about: 'report' } },
    );
  }

  private async tellStaff(body: PushText): Promise<void> {
    const staff = await this.prisma.user.findMany({
      where: {
        role: { in: [...STAFF] },
        status: { notIn: [AccountStatus.BANNED, AccountStatus.DELETED] },
      },
      select: { id: true },
    });
    if (staff.length === 0) return;
    this.delivery.tellMany(
      staff.map((s) => s.id),
      { type: 'moderation.queue' },
      {
        title: say('staff_title'),
        body,
        data: { type: 'moderation.queue' },
      },
    );
  }
}

const actionInclude = {
  appeal: true,
  moderator: { select: { id: true, username: true } },
} satisfies Prisma.ModerationActionInclude;

/**
 * The notice an account gets when a decision is made about it.
 *
 * Short sentences, each a phrase of its own -- what was removed, what
 * happened to the account, the rule, the case -- so every language can say
 * each one whole. As one English sentence with clauses spliced in ("Your
 * post was removed, and your account has a warning for breaking the rule
 * on spam") it could not be translated at all.
 */
export function noticeFor(action: {
  kind: ModerationKind;
  rule: ReportReason;
  target: ReportTarget | null;
  endsAt: Date | null;
  number: number;
}): { title: PushText; body: PushText } {
  const removed: PushText | null =
    action.target === ReportTarget.COMMENT
      ? say('mod_removed_reply')
      : action.target === ReportTarget.POST
        ? say('mod_removed_post')
        : action.target === ReportTarget.COMMUNITY_MESSAGE
          ? say('mod_removed_message')
          : null;
  const account: PushText[] = (() => {
    switch (action.kind) {
      case ModerationKind.REMOVE:
        return [removed ?? say('mod_removed_other')];
      case ModerationKind.WARN:
        return [removed ?? '', say('mod_warned')];
      case ModerationKind.SUSPEND:
        return [
          removed ?? '',
          action.endsAt
            ? say('mod_suspended_until', { date: action.endsAt })
            : say('mod_warned'),
        ];
      case ModerationKind.BAN:
        return [say('mod_banned')];
    }
  })();
  const rule =
    action.rule === ReportReason.SOMETHING_ELSE
      ? say('mod_rules_general')
      : say('mod_rule', { rule: say(RULE_KEYS[action.rule]) });
  return {
    title: 'Kyron',
    body: [
      ...account,
      rule,
      say('mod_case', { number: String(action.number) }),
    ],
  };
}

/**
 * A report's snapshot, as a person would read it. The snapshot leads with
 * the author's id, which is for the record rather than for reading.
 */
function readable(snapshot: string | null): string | null {
  if (!snapshot) return null;
  return snapshot.replace(/^(post|comment) by [0-9a-f-]{36}: /, '');
}

/**
 * Where a switch over every report target ends. A target added to the enum
 * and not handled is a compile error here, rather than a case that quietly
 * falls through to somebody else's branch at run time.
 */
function unreachable(target: never): never {
  throw new Error(`Unhandled report target: ${String(target)}`);
}
