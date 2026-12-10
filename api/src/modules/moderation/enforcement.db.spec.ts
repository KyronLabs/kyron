import { randomUUID } from 'node:crypto';

import {
  AccountStatus,
  AppealStatus,
  ModerationKind,
  PrismaClient,
  ReportReason,
  ReportStatus,
  ReportTarget,
  UserRole,
} from '@prisma/client';

import { AuthGuard } from '../../common/guards/auth.guard';
import {
  emailHash,
  refuses,
  restrictionOf,
} from '../../common/guards/standing';
import type { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { AccountService } from '../account/account.service';
import { NotificationsService } from '../notifications/notifications.service';
import type { DeliveryService } from '../push/delivery.service';
import { EnforcementService } from './enforcement.service';
import { ModerationService } from './moderation.service';
import { type PushText, render } from '../push/push-text';

/**
 * The whole of enforcement against a real Postgres: every query as Postgres
 * runs it, not as a double imagines it. Skipped unless
 * MODERATION_TEST_DATABASE_URL names a database with the migrations applied,
 * because CI has none. Run it before changing anything here:
 *
 *   MODERATION_TEST_DATABASE_URL=postgresql://... npx jest enforcement.db
 */
const url = process.env.MODERATION_TEST_DATABASE_URL;
const run = url ? describe : describe.skip;

run('enforcement, against a real database', () => {
  let prisma: PrismaClient;
  let svc: EnforcementService;
  let moderation: ModerationService;
  const told: { userId: string; body?: string }[] = [];

  const ids = {
    admin: randomUUID(),
    mod: randomUUID(),
    ada: randomUUID(),
    bo: randomUUID(),
    cy: randomUUID(),
  };
  const admin = { id: ids.admin, role: UserRole.ADMIN };
  const mod = { id: ids.mod, role: UserRole.MODERATOR };
  const stamp = Date.now();
  const email = (who: string) => `${who}.${stamp}@example.test`;

  let adaPost = '';
  let boPost = '';
  let boReply = '';

  const user = (id: string) => prisma.user.findUniqueOrThrow({ where: { id } });

  beforeAll(async () => {
    prisma = new PrismaClient({ datasources: { db: { url } } });
    const delivery = {
      // As an English phone would show it.
      tell: (userId: string, _e: unknown, push?: { body: PushText }) =>
        told.push({ userId, body: push && render(push.body, 'en') }),
      tellMany: (userIds: string[], _e: unknown, push?: { body: PushText }) =>
        userIds.forEach((userId) =>
          told.push({ userId, body: push && render(push.body, 'en') }),
        ),
    } as unknown as DeliveryService;
    svc = new EnforcementService(prisma as PrismaService, delivery);
    moderation = new ModerationService(prisma as PrismaService, svc);

    for (const [who, id] of Object.entries(ids)) {
      await prisma.user.create({
        data: {
          id,
          email: email(who),
          username: `${who}_${stamp}`.slice(0, 30),
          role:
            who === 'admin'
              ? UserRole.ADMIN
              : who === 'mod'
                ? UserRole.MODERATOR
                : UserRole.USER,
        },
      });
    }
    adaPost = (
      await prisma.post.create({
        data: { authorId: ids.ada, content: 'buy followers cheap' },
      })
    ).id;
    boPost = (
      await prisma.post.create({
        data: { authorId: ids.bo, content: 'a perfectly fine post' },
      })
    ).id;
    boReply = (
      await prisma.comment.create({
        data: { postId: adaPost, authorId: ids.bo, content: 'you are awful' },
      })
    ).id;
    await prisma.post.update({
      where: { id: adaPost },
      data: { commentCount: 1 },
    });
  });

  afterAll(async () => {
    await prisma?.$disconnect();
  });

  it('a report reaches the queue, and the team hears of it', async () => {
    await moderation.report(
      ids.cy,
      ReportTarget.POST,
      adaPost,
      ReportReason.SPAM,
    );
    await moderation.report(
      ids.cy,
      ReportTarget.COMMENT,
      boReply,
      ReportReason.HARASSMENT,
    );

    const { items } = await svc.reportQueue(mod);
    const mine = items.filter((i) => [adaPost, boReply].includes(i.targetId));
    expect(mine).toHaveLength(2);
    expect(mine.find((i) => i.targetId === adaPost)).toMatchObject({
      content: 'buy followers cheap',
      snapshot: 'buy followers cheap',
      subject: { id: ids.ada },
      reasons: [{ reason: ReportReason.SPAM, count: 1 }],
    });
    expect(told.some((t) => t.userId === ids.mod)).toBe(true);
  });

  it("is nobody else's to read", async () => {
    await expect(
      svc.reportQueue({ id: ids.cy, role: UserRole.USER }),
    ).rejects.toMatchObject({ status: 404 });
  });

  it('removing a post and suspending its author is one decision', async () => {
    const action = await svc.act(mod, {
      kind: ModerationKind.SUSPEND,
      rule: ReportReason.SPAM,
      message: 'This post sells followers, which is spam on Kyron.',
      target: ReportTarget.POST,
      targetId: adaPost,
      days: 7,
    });

    expect(action).toMatchObject({
      kind: ModerationKind.SUSPEND,
      snapshot: 'buy followers cheap',
      subject: { id: ids.ada, status: AccountStatus.SUSPENDED },
    });
    const post = await prisma.post.findUniqueOrThrow({
      where: { id: adaPost },
    });
    expect(post.deletedAt).not.toBeNull();

    const ada = await user(ids.ada);
    const restriction = restrictionOf(ada);
    expect(restriction?.status).toBe('SUSPENDED');
    expect(refuses(restriction!, 'POST', undefined)).toBe(true);
    expect(refuses(restriction!, 'GET', undefined)).toBe(false);
    expect(refuses(restriction!, 'POST', 'suspended')).toBe(false);

    const report = await prisma.report.findFirstOrThrow({
      where: { targetId: adaPost },
    });
    expect(report).toMatchObject({
      status: ReportStatus.ACTIONED,
      actionId: action.id,
      resolvedById: ids.mod,
    });
    const notice = told.find((t) => t.userId === ids.ada)?.body ?? '';
    expect(notice).toMatch(
      /^Your post was removed\. Your account is suspended until .+\. Rule: Spam\. Case \d+:/,
    );
  });

  it('the account sees it, can appeal once, and not to its decider', async () => {
    const standing = await svc.standing(ids.ada);
    expect(standing.status).toBe(AccountStatus.SUSPENDED);
    const [notice] = standing.actions;
    expect(notice).toMatchObject({ seen: false, appeal: null });
    expect(notice.appealBy).not.toBeNull();
    // The team's note and who decided are not the account's to see.
    expect(notice).not.toHaveProperty('note');
    expect(notice).not.toHaveProperty('moderator');

    await svc.appeal(
      ids.ada,
      notice.id,
      'I was sharing a scam warning, not selling.',
    );
    await expect(
      svc.appeal(ids.ada, notice.id, 'And again, in case the first was lost.'),
    ).rejects.toMatchObject({ status: 409 });
    await expect(
      svc.appeal(ids.bo, notice.id, 'Not my decision at all, but let me in.'),
    ).rejects.toMatchObject({ status: 404 });

    const { items } = await svc.appealQueue(mod);
    const appeal = items.find((a) => a.action.id === notice.id)!;
    expect(appeal.ownDecision).toBe(true);
    await expect(
      svc.decide(mod, appeal.id, true, 'Looked again: it was a warning.'),
    ).rejects.toMatchObject({ status: 403 });
  });

  it('overturning restores the post and lifts the suspension', async () => {
    const { items } = await svc.appealQueue(admin);
    const appeal = items.find((a) => a.action.subject?.id === ids.ada)!;
    await svc.decide(admin, appeal.id, true, 'It was a scam warning. Sorry.');

    const post = await prisma.post.findUniqueOrThrow({
      where: { id: adaPost },
    });
    expect(post.deletedAt).toBeNull();
    const ada = await user(ids.ada);
    expect(ada.status).toBe(AccountStatus.ACTIVE);
    expect(ada.suspendedUntil).toBeNull();

    const standing = await svc.standing(ids.ada);
    expect(standing.actions[0]).toMatchObject({
      appeal: { status: AppealStatus.OVERTURNED },
      appealBy: null,
    });
    expect(standing.actions[0].reversedAt).not.toBeNull();
    expect(standing.unseen).toBeGreaterThan(0);
    await svc.markSeen(ids.ada);
    expect((await svc.standing(ids.ada)).unseen).toBe(0);
  });

  it('a warning about a post can leave it up', async () => {
    const action = await svc.act(mod, {
      kind: ModerationKind.WARN,
      rule: ReportReason.MISINFORMATION,
      message: 'This needs a source; leaving it up with a warning this time.',
      target: ReportTarget.POST,
      targetId: boPost,
      removeContent: false,
    });
    expect(action).toMatchObject({
      target: ReportTarget.POST,
      snapshot: 'a perfectly fine post',
    });
    const post = await prisma.post.findUniqueOrThrow({ where: { id: boPost } });
    expect(post.deletedAt).toBeNull();
    expect((await user(ids.bo)).status).toBe(AccountStatus.ACTIVE);
    await svc.reverse(
      admin,
      action.id,
      'Clearing the slate for the next test.',
    );
  });

  it('nobody acts on themselves, and only an admin on the team', async () => {
    await expect(
      svc.act(mod, {
        subjectId: ids.mod,
        kind: ModerationKind.WARN,
        rule: ReportReason.SPAM,
        message: 'Warning myself, which should not be possible.',
      }),
    ).rejects.toMatchObject({ status: 403 });
    await expect(
      svc.act(mod, {
        subjectId: ids.admin,
        kind: ModerationKind.BAN,
        rule: ReportReason.SPAM,
        message: 'Banning the admin, which a moderator cannot do.',
      }),
    ).rejects.toMatchObject({ status: 403 });
  });

  let ban = '';

  it('a ban removes the reply, hides the account, and keeps its address', async () => {
    const action = await svc.act(mod, {
      kind: ModerationKind.BAN,
      rule: ReportReason.HARASSMENT,
      message: 'Replies like this one, aimed at a person, are harassment.',
      target: ReportTarget.COMMENT,
      targetId: boReply,
    });
    ban = action.id;

    const bo = await user(ids.bo);
    expect(bo.status).toBe(AccountStatus.BANNED);
    expect(refuses(restrictionOf(bo)!, 'GET', undefined)).toBe(true);
    expect(refuses(restrictionOf(bo)!, 'GET', 'banned')).toBe(false);

    const reply = await prisma.comment.findUniqueOrThrow({
      where: { id: boReply },
    });
    expect(reply.deletedAt).not.toBeNull();
    const parent = await prisma.post.findUniqueOrThrow({
      where: { id: adaPost },
    });
    expect(parent.commentCount).toBe(0);

    // The filter the feed uses, as Postgres runs it.
    expect(
      await prisma.post.findFirst({
        where: {
          id: boPost,
          author: { status: { not: AccountStatus.BANNED } },
        },
      }),
    ).toBeNull();
    expect(
      await prisma.bannedIdentity.findUnique({
        where: { emailHash: emailHash(email('bo')) },
      }),
    ).toMatchObject({ actionId: ban });
  });

  it('reversing it brings everything back', async () => {
    await svc.reverse(
      admin,
      ban,
      'Wrong account: it was a reply quoting somebody else.',
    );

    expect((await user(ids.bo)).status).toBe(AccountStatus.ACTIVE);
    const reply = await prisma.comment.findUniqueOrThrow({
      where: { id: boReply },
    });
    expect(reply.deletedAt).toBeNull();
    const parent = await prisma.post.findUniqueOrThrow({
      where: { id: adaPost },
    });
    expect(parent.commentCount).toBe(1);
    expect(
      await prisma.bannedIdentity.findUnique({
        where: { emailHash: emailHash(email('bo')) },
      }),
    ).toBeNull();
  });

  it('reversing a ban leaves a suspension that still runs', async () => {
    const suspension = await svc.act(admin, {
      subjectId: ids.cy,
      kind: ModerationKind.SUSPEND,
      rule: ReportReason.SPAM,
      message: 'Three days for posting the same link forty times.',
      days: 3,
    });
    const banned = await svc.act(admin, {
      subjectId: ids.cy,
      kind: ModerationKind.BAN,
      rule: ReportReason.SPAM,
      message: 'Banned for carrying on with the same link after that.',
    });
    expect((await user(ids.cy)).status).toBe(AccountStatus.BANNED);

    await svc.reverse(
      admin,
      banned.id,
      'The ban was too much; the suspension stands.',
    );
    const cy = await user(ids.cy);
    expect(cy.status).toBe(AccountStatus.SUSPENDED);
    expect(cy.suspendedUntil?.getTime()).toBe(suspension.endsAt?.getTime());

    await svc.reverse(admin, suspension.id, 'Lifting this one as well, early.');
    expect((await user(ids.cy)).status).toBe(AccountStatus.ACTIVE);
  });

  it('dismissing closes the reports and touches nothing else', async () => {
    await moderation.report(
      ids.ada,
      ReportTarget.POST,
      boPost,
      ReportReason.SPAM,
    );
    await expect(svc.dismiss(mod, ReportTarget.POST, boPost)).resolves.toEqual({
      dismissed: 1,
    });
    const post = await prisma.post.findUniqueOrThrow({ where: { id: boPost } });
    expect(post.deletedAt).toBeNull();
    const standing = await svc.standing(ids.ada);
    expect(
      standing.reports.find((r) => r.outcome === 'DISMISSED'),
    ).toBeDefined();
  });

  it('puts each in Notifications, for an app that asks', async () => {
    const notifications = new NotificationsService(prisma as PrismaService);
    const rows = async (who: string) =>
      (await notifications.list(who, { moderation: true, limit: 50 })).items;

    // Ada: suspended, appealed, appeal accepted. The reversal that came with
    // it is the appeal's row, not one of its own.
    const ada = (await rows(ids.ada)).filter((r) => r.kind === 'account');
    expect(ada.map((r) => r.account?.event).sort()).toEqual([
      'appeal',
      'decision',
    ]);
    expect(ada.find((r) => r.account?.event === 'decision')).toMatchObject({
      actor: null,
      postSnippet: 'buy followers cheap',
      account: {
        kind: ModerationKind.SUSPEND,
        rule: ReportReason.SPAM,
        target: ReportTarget.POST,
      },
    });
    expect(
      ada.find((r) => r.account?.event === 'appeal')?.account?.overturned,
    ).toBe(true);

    // Bo: a warning and a ban, each reversed by the team with no appeal --
    // so each reversal is a row of its own, after its decision.
    const bo = (await rows(ids.bo)).filter((r) => r.kind === 'account');
    const reversed = bo.filter((r) => r.account?.event === 'reversal');
    expect(reversed.map((r) => r.account?.kind).sort()).toEqual([
      ModerationKind.BAN,
      ModerationKind.WARN,
    ]);
    expect(bo.filter((r) => r.account?.event === 'decision')).toHaveLength(2);
    for (const row of reversed) {
      const decision = bo.find(
        (r) =>
          r.account?.event === 'decision' &&
          r.account.actionId === row.account?.actionId,
      )!;
      expect(row.createdAt.getTime()).toBeGreaterThan(
        decision.createdAt.getTime(),
      );
    }

    // Cy reported two things and both were acted on; Ada's report was not.
    const cy = (await rows(ids.cy)).filter((r) => r.kind === 'report');
    expect(cy.map((r) => r.report?.outcome)).toEqual(['ACTIONED', 'ACTIONED']);
    expect(
      cy.find((r) => r.report?.target === ReportTarget.POST),
    ).toMatchObject({
      postSnippet: 'buy followers cheap',
      report: { reason: ReportReason.SPAM },
    });
    expect(
      (await rows(ids.ada)).find((r) => r.kind === 'report')?.report?.outcome,
    ).toBe('DISMISSED');

    // Nobody on the team is named, anywhere in any of it.
    const all = JSON.stringify([
      ...(await rows(ids.ada)),
      ...(await rows(ids.bo)),
      ...(await rows(ids.cy)),
    ]);
    expect(all).not.toContain(ids.mod);
    expect(all).not.toContain(ids.admin);

    // An app from before these rows reads them as likes: it never gets them,
    // in the list or in the badge.
    const plain = await notifications.list(ids.ada, { limit: 50 });
    expect(
      plain.items.filter((r) => r.kind === 'account' || r.kind === 'report'),
    ).toEqual([]);
    const withThem = await notifications.unreadCount(ids.ada, {
      moderation: true,
    });
    const without = await notifications.unreadCount(ids.ada);
    expect(withThem.count - without.count).toBe(3);
  });

  it('leaving does not wipe a ban: the address comes back banned', async () => {
    const action = await svc.act(admin, {
      subjectId: ids.bo,
      kind: ModerationKind.BAN,
      rule: ReportReason.HARASSMENT,
      message: 'Banned after a second round of the same harassment.',
      target: ReportTarget.COMMENT,
      targetId: boReply,
    });

    const accounts = new AccountService(prisma as PrismaService, {} as never);
    await prisma.$transaction((tx) => accounts.deleteData(tx, ids.bo));

    // The case stays on the record, without what it quoted.
    const kept = await prisma.moderationAction.findUniqueOrThrow({
      where: { id: action.id },
    });
    expect(kept.snapshot).toBeNull();
    expect(kept.kind).toBe(ModerationKind.BAN);

    // A new sign-up at the same address.
    const guard = new AuthGuard(
      prisma as PrismaService,
      { get: () => [] } as never,
      {} as never,
    ) as unknown as {
      resolveSupabaseUser(c: { sub: string; email: string }): Promise<{
        id: string;
        status: AccountStatus;
      }>;
    };
    const again = randomUUID();
    const back = await guard.resolveSupabaseUser({
      sub: again,
      email: email('bo').toUpperCase(),
    });
    expect(back.status).toBe(AccountStatus.BANNED);
    const inherited = await svc.standing(again);
    expect(inherited.actions[0]).toMatchObject({ kind: ModerationKind.BAN });
    expect(inherited.actions[0].message).toContain(`case ${kept.number}`);
    expect(inherited.actions[0].appealBy).not.toBeNull();
  });

  it('the machine bans, files an urgent case nobody reported, and stands behind it', async () => {
    const cy = await user(ids.cy);
    expect(cy.status).toBe(AccountStatus.ACTIVE);

    const first = await svc.autoAct({
      subjectId: ids.cy,
      kind: ModerationKind.BAN,
      rule: ReportReason.CHILD_SAFETY,
      message: 'Media you uploaded matched known child sexual abuse material.',
      note: 'Machine decision, no human reviewed it. The hash list matched.',
    });
    expect(first.decided).toBe(true);

    const banned = await user(ids.cy);
    expect(banned.status).toBe(AccountStatus.BANNED);
    const restriction = restrictionOf(banned);
    expect(restriction?.status).toBe('BANNED');
    expect(refuses(restriction!, 'POST', undefined)).toBe(true);

    // The account is told, in the words of the notice, and the team is told
    // something urgent is waiting.
    expect(
      told.some(
        (t) =>
          t.userId === ids.cy &&
          (t.body ?? '').toLowerCase().includes('banned') &&
          (t.body ?? '').toLowerCase().includes('child safety'),
      ),
    ).toBe(true);
    expect(told.some((t) => t.userId === ids.mod)).toBe(true);

    // The case is in the queue, urgent, filed by nobody.
    const { items } = await svc.reportQueue(mod);
    const mine = items.filter(
      (i) => i.target === ReportTarget.USER && i.targetId === ids.cy,
    );
    expect(mine).toHaveLength(1);
    expect(mine[0].urgent).toBe(true);
    expect(mine[0].reports[0].reporter).toBeNull();
    expect(mine[0].reports[0].detail).toContain('Machine decision');

    // The record has the machine's name on it: nobody's. Only a decision
    // that stands counts; this account's earlier ban was reversed above.
    const onRecord = await prisma.moderationAction.findFirstOrThrow({
      where: {
        subjectId: ids.cy,
        kind: ModerationKind.BAN,
        reversedAt: null,
        rule: ReportReason.CHILD_SAFETY,
      },
    });
    expect(onRecord.moderatorId).toBeNull();

    // The appeal exists for the day the match turns out wrong.
    const standing = await svc.standing(ids.cy);
    expect(standing.actions[0].appealBy).not.toBeNull();

    // Uploading again makes no second case.
    await svc.autoAct({
      subjectId: ids.cy,
      kind: ModerationKind.BAN,
      rule: ReportReason.CHILD_SAFETY,
      message: 'Media you uploaded matched known child sexual abuse material.',
      note: 'Machine decision, no human reviewed it. The hash list matched.',
    });
    const again = await prisma.moderationAction.findMany({
      where: {
        subjectId: ids.cy,
        kind: ModerationKind.BAN,
        reversedAt: null,
        rule: ReportReason.CHILD_SAFETY,
      },
    });
    expect(again).toHaveLength(1);
  });

  it('the machine never decides about the team: it only files the case', async () => {
    const before = await prisma.moderationAction.count({
      where: { subjectId: ids.mod },
    });

    await svc.autoAct({
      subjectId: ids.mod,
      kind: ModerationKind.BAN,
      rule: ReportReason.CHILD_SAFETY,
      message: 'Media you uploaded matched known child sexual abuse material.',
      note: 'Machine decision, no human reviewed it. The hash list matched.',
    });

    expect(
      await prisma.moderationAction.count({ where: { subjectId: ids.mod } }),
    ).toBe(before);
    const mod_ = await user(ids.mod);
    expect(mod_.status).toBe(AccountStatus.ACTIVE);
    // But the queue has it, urgent, for a person to decide.
    const { items } = await svc.reportQueue(admin);
    expect(
      items.some(
        (i) =>
          i.target === ReportTarget.USER && i.targetId === ids.mod && i.urgent,
      ),
    ).toBe(true);
  });
  it('the machine holds a doubtful post, and dismissing the case lets it go', async () => {
    // Fresh rows: these tests share a database, and earlier ones left
    // decisions standing.
    const holder = randomUUID();
    await prisma.user.create({
      data: {
        id: holder,
        email: email(`hold_${holder.slice(0, 8)}`),
        username: `hold_${holder.slice(0, 20)}`,
      },
    });
    const doubtful = (
      await prisma.post.create({
        data: { authorId: holder, content: 'the machine was not sure' },
      })
    ).id;

    const { held } = await svc.autoHold({
      target: ReportTarget.POST,
      targetId: doubtful,
      rule: ReportReason.SEXUAL_CONTENT,
      note: 'the classifier saw sexual at 70% confidence',
    });
    expect(held).toBe(true);

    // The row says it is held, and the case says why -- filed by nobody.
    const row = await prisma.post.findUniqueOrThrow({
      where: { id: doubtful },
    });
    expect(row.heldAt).not.toBeNull();
    expect(row.deletedAt).toBeNull();
    const filed = await prisma.report.findFirstOrThrow({
      where: { target: ReportTarget.POST, targetId: doubtful },
    });
    expect(filed.reporterId).toBeNull();
    expect(filed.status).toBe(ReportStatus.RECEIVED);
    expect(filed.detail).toContain('70%');

    // Holding twice makes no second case.
    await svc.autoHold({
      target: ReportTarget.POST,
      targetId: doubtful,
      rule: ReportReason.SEXUAL_CONTENT,
      note: 'the classifier saw sexual at 70% confidence',
    });
    expect(
      await prisma.report.count({
        where: { target: ReportTarget.POST, targetId: doubtful },
      }),
    ).toBe(1);

    // A person looked and found nothing: the hold lifts, the case closes,
    // and the author -- who could see their own post the whole time -- is
    // told it is out.
    await svc.dismiss(admin, ReportTarget.POST, doubtful);
    const released = await prisma.post.findUniqueOrThrow({
      where: { id: doubtful },
    });
    expect(released.heldAt).toBeNull();
    expect(released.deletedAt).toBeNull();
    const closed = await prisma.report.findUniqueOrThrow({
      where: { id: filed.id },
    });
    expect(closed.status).toBe(ReportStatus.DISMISSED);
    expect(
      told.some((t) => t.userId === holder && (t.body ?? '').includes('up')),
    ).toBe(true);
  });

  it('the machine removes a post: down, on the record, appealable, reports answered', async () => {
    const poster = randomUUID();
    await prisma.user.create({
      data: {
        id: poster,
        email: email(`rm_${poster.slice(0, 8)}`),
        username: `rm_${poster.slice(0, 20)}`,
      },
    });
    const gross = (
      await prisma.post.create({
        data: { authorId: poster, content: 'words the classifier was sure of' },
      })
    ).id;

    const { decided } = await svc.autoAct({
      kind: ModerationKind.REMOVE,
      rule: ReportReason.SEXUAL_CONTENT,
      message:
        'Your post was removed. It breaks the rules against sexual content.',
      note: 'the classifier saw sexual at 97% confidence',
      target: ReportTarget.POST,
      targetId: gross,
    });
    expect(decided).toBe(true);

    // Down the way its author deleting it would have taken it.
    const row = await prisma.post.findUniqueOrThrow({ where: { id: gross } });
    expect(row.deletedAt).not.toBeNull();

    // On the record with nobody's name on it, the words kept as evidence.
    const action = await prisma.moderationAction.findFirstOrThrow({
      where: { subjectId: poster, kind: ModerationKind.REMOVE },
    });
    expect(action.moderatorId).toBeNull();
    expect(action.removedContent).toBe(true);
    expect(action.snapshot).toBe('words the classifier was sure of');

    // The account is told why, and may appeal it.
    expect(
      told.some((t) => t.userId === poster && (t.body ?? '').length > 0),
    ).toBe(true);
    const standing = await svc.standing(poster);
    expect(standing.actions[0].appealBy).not.toBeNull();

    // Removing the same post again decides nothing new.
    await svc.autoAct({
      kind: ModerationKind.REMOVE,
      rule: ReportReason.SEXUAL_CONTENT,
      message:
        'Your post was removed. It breaks the rules against sexual content.',
      note: 'the classifier saw sexual at 97% confidence',
      target: ReportTarget.POST,
      targetId: gross,
    });
    expect(
      await prisma.moderationAction.count({
        where: { subjectId: poster, kind: ModerationKind.REMOVE },
      }),
    ).toBe(1);
  });

  it('a person acting on a held post spends the hold, whichever way they call it', async () => {
    const poster = randomUUID();
    await prisma.user.create({
      data: {
        id: poster,
        email: email(`act_${poster.slice(0, 8)}`),
        username: `act_${poster.slice(0, 20)}`,
      },
    });
    const grey = (
      await prisma.post.create({
        data: { authorId: poster, content: 'held, then judged by a person' },
      })
    ).id;
    await svc.autoHold({
      target: ReportTarget.POST,
      targetId: grey,
      rule: ReportReason.SEXUAL_CONTENT,
      note: 'the classifier saw sexual at 75% confidence',
    });
    expect(
      (await prisma.post.findUniqueOrThrow({ where: { id: grey } })).heldAt,
    ).not.toBeNull();

    // The warning leaves the post up -- the caller says so, the same way
    // the earlier warning test does -- but the wait is over either way: a
    // person has decided.
    await svc.act(admin, {
      kind: ModerationKind.WARN,
      rule: ReportReason.SEXUAL_CONTENT,
      message: 'This post skirted the line. It stays up; the record notes it.',
      target: ReportTarget.POST,
      targetId: grey,
      removeContent: false,
    });
    const row = await prisma.post.findUniqueOrThrow({ where: { id: grey } });
    expect(row.heldAt).toBeNull();
    expect(row.deletedAt).toBeNull();
  });

  it('the record proposes a review at three strikes, and reverses with it', async () => {
    // Fresh rows: these tests share a database, and earlier ones left
    // decisions standing.
    const striker = randomUUID();
    await prisma.user.create({
      data: {
        id: striker,
        email: email(`stk_${striker.slice(0, 8)}`),
        username: `stk_${striker.slice(0, 20)}`,
      },
    });
    const first = await prisma.post.create({
      data: { authorId: striker, content: 'a first decision' },
    });
    const second = await prisma.post.create({
      data: { authorId: striker, content: 'a second decision' },
    });

    await svc.act(mod, {
      subjectId: striker,
      kind: ModerationKind.WARN,
      rule: ReportReason.SPAM,
      message: 'A first note on the record.',
    });
    await svc.act(mod, {
      subjectId: striker,
      kind: ModerationKind.WARN,
      rule: ReportReason.HARASSMENT,
      message: 'A second note on the record.',
    });
    // Two strikes: under the line, so no proposal and no word to anybody.
    expect(
      await prisma.report.count({
        where: { target: ReportTarget.USER, targetId: striker },
      }),
    ).toBe(0);

    const before = told.length;
    await svc.act(mod, {
      kind: ModerationKind.REMOVE,
      rule: ReportReason.SPAM,
      message: 'A third decision, this one taking the post down.',
      target: ReportTarget.POST,
      targetId: first.id,
    });

    // The machine proposes: one case, filed by nobody, naming the count.
    const proposal = await prisma.report.findFirstOrThrow({
      where: { target: ReportTarget.USER, targetId: striker },
    });
    expect(proposal).toMatchObject({
      reporterId: null,
      reason: ReportReason.SOMETHING_ELSE,
      status: ReportStatus.RECEIVED,
    });
    expect(proposal.detail).toContain('3 decisions');

    // The team hears a report arrived, and the account hears it crossed the
    // line -- once, at the crossing.
    expect(told.slice(before).some((t) => t.userId === ids.mod)).toBe(true);
    expect(
      told.some(
        (t) =>
          t.userId === striker &&
          (t.body ?? '').includes('Repeated decisions stand'),
      ),
    ).toBe(true);

    // The machine proposes a review; it does not suspend.
    expect((await user(striker)).status).toBe(AccountStatus.ACTIVE);

    // A fourth decision is a person's answer: the warning actions the
    // proposal it reviewed, and while the strikes still stand, one fresh
    // proposal replaces it -- never two open at once.
    await svc.act(mod, {
      subjectId: striker,
      kind: ModerationKind.WARN,
      rule: ReportReason.SPAM,
      message: 'A fourth decision on a record already proposed.',
    });
    expect(
      (await prisma.report.findUniqueOrThrow({ where: { id: proposal.id } }))
        .status,
    ).toBe(ReportStatus.ACTIONED);
    expect(
      await prisma.report.count({
        where: { target: ReportTarget.USER, targetId: striker },
      }),
    ).toBe(2);
    expect(
      await prisma.report.count({
        where: {
          target: ReportTarget.USER,
          targetId: striker,
          status: { in: [ReportStatus.RECEIVED, ReportStatus.REVIEWING] },
        },
      }),
    ).toBe(1);

    // The second live removal is the gate's crossing, and the account is
    // told the change in what happens to what it posts.
    await svc.act(mod, {
      kind: ModerationKind.REMOVE,
      rule: ReportReason.SPAM,
      message: 'A second removal: the gate starts.',
      target: ReportTarget.POST,
      targetId: second.id,
    });
    expect(
      told.some(
        (t) =>
          t.userId === striker &&
          (t.body ?? '').includes('what you post is checked'),
      ),
    ).toBe(true);
    // The removal adds no third proposal: the open one stands, and the
    // dedupe files nothing behind it.
    expect(
      await prisma.report.count({
        where: { target: ReportTarget.USER, targetId: striker },
      }),
    ).toBe(2);
    expect(await svc.uploadGated(striker)).toBe(true);
    expect(await moderation.uploadGated(striker)).toBe(true);

    // An appeal overturning a removal drops it from the count, and the gate
    // lifts with it: the record, not a stored step, is the state.
    const overturned = await prisma.moderationAction.findFirstOrThrow({
      where: {
        subjectId: striker,
        kind: ModerationKind.REMOVE,
        targetId: second.id,
      },
    });
    await svc.reverse(admin, overturned.id, 'Looked again; it was fine.');
    expect(await svc.uploadGated(striker)).toBe(false);
    expect((await user(striker)).status).toBe(AccountStatus.ACTIVE);
  });

  it('the gate counts only live removals, and team accounts are never gated', async () => {
    const gater = randomUUID();
    await prisma.user.create({
      data: {
        id: gater,
        email: email(`gat_${gater.slice(0, 8)}`),
        username: `gat_${gater.slice(0, 20)}`,
      },
    });
    expect(await svc.uploadGated(gater)).toBe(false);

    // One removal is under the gate's line.
    const only = await prisma.post.create({
      data: { authorId: gater, content: 'one removal' },
    });
    await svc.act(mod, {
      kind: ModerationKind.REMOVE,
      rule: ReportReason.SPAM,
      message: 'One removal, under the line.',
      target: ReportTarget.POST,
      targetId: only.id,
    });
    expect(await svc.uploadGated(gater)).toBe(false);

    // Reversed, it stops counting.
    const action = await prisma.moderationAction.findFirstOrThrow({
      where: { subjectId: gater, kind: ModerationKind.REMOVE },
    });
    await svc.reverse(admin, action.id, 'Wrong call.');
    expect(await svc.uploadGated(gater)).toBe(false);
  });

  it('a burst of reports, and a post too widely seen, jump the line', async () => {
    // The thresholds are environment settings, read as statics; the tests
    // set them to numbers a database can reach and put them back after.
    const tuning = EnforcementService as unknown as {
      reportBurst: number;
      viralViews: number;
    };
    const burstAt = tuning.reportBurst;
    const viralAt = tuning.viralViews;
    tuning.reportBurst = 3;
    tuning.viralViews = 3;

    try {
      const crowd = randomUUID();
      await prisma.user.create({
        data: {
          id: crowd,
          email: email(`bur_${crowd.slice(0, 8)}`),
          username: `bur_${crowd.slice(0, 20)}`,
        },
      });
      const loud = (
        await prisma.post.create({
          data: { authorId: crowd, content: 'a post worth shouting about' },
        })
      ).id;
      const quiet = (
        await prisma.post.create({
          data: { authorId: crowd, content: 'a post nobody saw' },
        })
      ).id;

      // Three people, one hour, one target: the report burst. One person
      // cannot file twice, so this is a crowd, not one account repeating.
      const reporters: string[] = [];
      for (let i = 0; i < 3; i++) {
        const who = randomUUID();
        reporters.push(who);
        await prisma.user.create({
          data: {
            id: who,
            email: email(`rep${i}_${who.slice(0, 6)}`),
            username: `rep${i}_${who.slice(0, 16)}`,
          },
        });
        await moderation.report(
          who,
          ReportTarget.POST,
          loud,
          ReportReason.SPAM,
        );
      }

      // The quiet post is reported once, under the burst, and nobody has
      // seen it.
      await moderation.report(
        reporters[0],
        ReportTarget.POST,
        quiet,
        ReportReason.SPAM,
      );

      const { items } = await svc.reportQueue(mod);
      const loudItem = items.find((i) => i.targetId === loud);
      const quietItem = items.find((i) => i.targetId === quiet);
      expect(loudItem).toBeDefined();
      expect(quietItem).toBeDefined();
      expect(loudItem!.boost).toBe('reports');
      expect(quietItem!.boost).toBe(null);
      // The urgent cases still read first; the burst beats everything that
      // only arrived earlier.
      expect(items.indexOf(loudItem!)).toBeLessThan(items.indexOf(quietItem!));
      const firstPlain = items.findIndex((i) => !i.urgent && i.boost === null);
      expect(items.findIndex((i) => i.boost !== null)).toBeLessThan(firstPlain);

      // The reach line, on the quiet post: three accounts see it, and the
      // one report on it is suddenly about something widely seen.
      for (let i = 0; i < 3; i++) {
        const who = randomUUID();
        await prisma.user.create({
          data: {
            id: who,
            email: email(`vw${i}_${who.slice(0, 6)}`),
            username: `vw${i}_${who.slice(0, 16)}`,
          },
        });
        await prisma.postImpression.create({
          data: { viewerId: who, postId: quiet },
        });
      }
      const reached = (await svc.reportQueue(mod)).items.find(
        (i) => i.targetId === quiet,
      );
      expect(reached!.boost).toBe('reach');
    } finally {
      tuning.reportBurst = burstAt;
      tuning.viralViews = viralAt;
    }
  });
});
