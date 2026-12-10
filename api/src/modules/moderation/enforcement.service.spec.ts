import {
  AppealStatus,
  ModerationKind,
  ReportReason,
  ReportTarget,
  UserRole,
} from '@prisma/client';

import type { PrismaService } from '../../infrastructure/prisma/prisma.service';
import type { DeliveryService } from '../push/delivery.service';
import { EnforcementService, noticeFor } from './enforcement.service';
import { type PushText, render } from '../push/push-text';

/**
 * The rules, on their own: who may decide, what an account is told, and
 * when it may appeal. enforcement.db.spec.ts runs the same decisions against
 * a real database; this runs everywhere, CI included.
 */

const ADMIN = { id: 'admin', role: UserRole.ADMIN };
const MOD = { id: 'mod', role: UserRole.MODERATOR };
const ADA = { id: 'ada', role: UserRole.USER };

function service(prisma: Record<string, unknown> = {}) {
  const delivery = { tell: jest.fn(), tellMany: jest.fn() };
  const svc = new EnforcementService(
    prisma as unknown as PrismaService,
    delivery as unknown as DeliveryService,
  );
  return { svc, delivery };
}

const message = 'This post sells followers, which is spam on Kyron.';

describe('who may decide', () => {
  it('nobody outside the team sees the queue, or that it exists', async () => {
    const { svc } = service();
    await expect(svc.reportQueue(ADA)).rejects.toMatchObject({ status: 404 });
    await expect(svc.appealQueue(ADA)).rejects.toMatchObject({ status: 404 });
  });

  it('nobody decides about their own account', async () => {
    const { svc } = service({
      user: {
        findUnique: jest
          .fn()
          .mockResolvedValue({ ...MOD, status: 'ACTIVE', email: 'm@x' }),
      },
    });
    await expect(
      svc.act(MOD, {
        subjectId: MOD.id,
        kind: ModerationKind.WARN,
        rule: ReportReason.SPAM,
        message,
      }),
    ).rejects.toMatchObject({ status: 403 });
  });

  it('only an admin decides about somebody on the team', async () => {
    const { svc } = service({
      user: {
        findUnique: jest
          .fn()
          .mockResolvedValue({ ...ADMIN, status: 'ACTIVE', email: 'a@x' }),
      },
    });
    await expect(
      svc.act(MOD, {
        subjectId: ADMIN.id,
        kind: ModerationKind.BAN,
        rule: ReportReason.SPAM,
        message,
      }),
    ).rejects.toMatchObject({ status: 403 });
  });

  it('a moderator cannot hear the appeal against their own decision', async () => {
    const { svc } = service({
      appeal: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'ap1',
          userId: ADA.id,
          status: AppealStatus.OPEN,
          action: {
            id: 'a1',
            number: 4,
            moderatorId: MOD.id,
            reversedAt: null,
            subject: ADA,
          },
        }),
      },
    });
    await expect(
      svc.decide(MOD, 'ap1', true, 'Looking at my own call again.'),
    ).rejects.toMatchObject({ status: 403 });
  });

  it('an admin can, because a team of one has no second pair of eyes', async () => {
    const tx = {
      appeal: { update: jest.fn().mockResolvedValue({}) },
    };
    const { svc, delivery } = service({
      appeal: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'ap1',
          userId: ADA.id,
          status: AppealStatus.OPEN,
          action: {
            id: 'a1',
            number: 4,
            moderatorId: ADMIN.id,
            reversedAt: null,
            subject: ADA,
          },
        }),
      },
      $transaction: (run: (t: typeof tx) => Promise<unknown>) => run(tx),
    });

    await expect(
      svc.decide(ADMIN, 'ap1', false, 'Looked again; the post was spam.'),
    ).resolves.toEqual({ status: AppealStatus.UPHELD });
    const [[update]] = tx.appeal.update.mock.calls as [
      [{ data: { status: AppealStatus; reviewerId: string } }],
    ];
    expect(update.data).toMatchObject({
      status: AppealStatus.UPHELD,
      reviewerId: ADMIN.id,
    });
    const [[to, , push]] = delivery.tell.mock.calls as [
      [string, unknown, { body: PushText }],
    ];
    expect(to).toBe(ADA.id);
    expect(render(push.body, 'en')).toContain('stands');
  });
});

describe('what a decision needs', () => {
  it('removing content needs the content', async () => {
    const { svc } = service();
    await expect(
      svc.act(MOD, {
        subjectId: ADA.id,
        kind: ModerationKind.REMOVE,
        rule: ReportReason.SPAM,
        message,
      }),
    ).rejects.toMatchObject({ status: 400 });
  });

  it('a suspension needs a length, and a year at most', async () => {
    const { svc } = service();
    for (const days of [undefined, 0, 366, 2.5]) {
      await expect(
        svc.act(MOD, {
          subjectId: ADA.id,
          kind: ModerationKind.SUSPEND,
          rule: ReportReason.SPAM,
          message,
          days,
        }),
      ).rejects.toMatchObject({ status: 400 });
    }
  });

  it('content and account must belong together', async () => {
    const { svc } = service({
      post: {
        findUnique: jest.fn().mockResolvedValue({
          authorId: 'bo',
          content: 'hi',
          deletedAt: null,
        }),
      },
    });
    await expect(
      svc.act(MOD, {
        subjectId: ADA.id,
        kind: ModerationKind.WARN,
        rule: ReportReason.SPAM,
        message,
        target: ReportTarget.POST,
        targetId: 'p1',
      }),
    ).rejects.toMatchObject({ status: 400 });
  });
});

describe('appealing', () => {
  const decision = (over: Record<string, unknown> = {}) => ({
    id: 'a1',
    subjectId: ADA.id,
    createdAt: new Date(),
    reversedAt: null,
    appeal: null,
    ...over,
  });

  function withDecision(over: Record<string, unknown> = {}) {
    return service({
      moderationAction: {
        findUnique: jest.fn().mockResolvedValue(decision(over)),
      },
    }).svc;
  }

  const statement = 'I was quoting the scam to warn people about it.';

  it("only your own decisions, and somebody else's look missing", async () => {
    await expect(
      withDecision({ subjectId: 'bo' }).appeal(ADA.id, 'a1', statement),
    ).rejects.toMatchObject({ status: 404 });
  });

  it('once', async () => {
    await expect(
      withDecision({ appeal: { id: 'ap1' } }).appeal(ADA.id, 'a1', statement),
    ).rejects.toMatchObject({ status: 409 });
  });

  it('not once it is reversed', async () => {
    await expect(
      withDecision({ reversedAt: new Date() }).appeal(ADA.id, 'a1', statement),
    ).rejects.toMatchObject({ status: 409 });
  });

  it('for six months', async () => {
    const old = new Date(
      Date.now() - (EnforcementService.APPEAL_DAYS + 1) * 86_400_000,
    );
    await expect(
      withDecision({ createdAt: old }).appeal(ADA.id, 'a1', statement),
    ).rejects.toMatchObject({ status: 400 });
  });
});

describe('what the account is told', () => {
  const at = new Date('2026-10-26T12:00:00Z');
  const body = (
    input: Parameters<typeof noticeFor>[0],
    locale = 'en',
  ): string => render(noticeFor(input).body, locale);

  it('names what went, the rule, and the case to quote', () => {
    expect(
      body({
        kind: ModerationKind.REMOVE,
        rule: ReportReason.SPAM,
        target: ReportTarget.POST,
        endsAt: null,
        number: 7,
      }),
    ).toBe(
      'Your post was removed. Rule: Spam. Case 7: open Kyron to see why, ' +
        'or to appeal.',
    );
  });

  it('says until when, for a suspension', () => {
    expect(
      body({
        kind: ModerationKind.SUSPEND,
        rule: ReportReason.HARASSMENT,
        target: null,
        endsAt: at,
        number: 8,
      }),
    ).toBe(
      'Your account is suspended until Oct 26, 2026. Rule: Harassment or ' +
        'bullying. Case 8: open Kyron to see why, or to appeal.',
    );
  });

  it('says a reply when it was a reply', () => {
    expect(
      body({
        kind: ModerationKind.WARN,
        rule: ReportReason.HATE,
        target: ReportTarget.COMMENT,
        endsAt: null,
        number: 9,
      }),
    ).toMatch(/^Your reply was removed\. Your account has a warning\./);
  });

  it("says Kyron's rules, not a rule called Something else", () => {
    expect(
      body({
        kind: ModerationKind.REMOVE,
        rule: ReportReason.SOMETHING_ELSE,
        target: ReportTarget.POST,
        endsAt: null,
        number: 11,
      }),
    ).toContain("It broke Kyron's rules.");
  });

  it('never carries the content itself', () => {
    // A notification shows on a lock screen.
    expect(
      body({
        kind: ModerationKind.BAN,
        rule: ReportReason.SEXUAL_CONTENT,
        target: ReportTarget.POST,
        endsAt: null,
        number: 10,
      }),
    ).toBe(
      'Your account has been banned. Rule: Adult content. Case 10: open ' +
        'Kyron to see why, or to appeal.',
    );
  });
});

describe("the machine's decision", () => {
  const input = {
    subjectId: ADA.id,
    kind: ModerationKind.BAN,
    rule: ReportReason.CHILD_SAFETY,
    message: 'Media you uploaded matched known child sexual abuse material.',
    note: 'Machine decision, no human reviewed it. The hash list matched.',
  };

  function serviceWith(
    subject: Record<string, unknown> | null,
    tx: Record<string, unknown>,
  ) {
    return service({
      user: {
        findUnique: jest.fn().mockResolvedValue(subject),
        // One staff account, so telling the team has somewhere to go.
        findMany: jest.fn().mockResolvedValue([{ id: 'admin' }]),
      },
      // What the strike ladder reads after a fresh decision: nothing here
      // stands yet, so crossing no threshold is the answer every time.
      moderationAction: {
        findMany: jest.fn().mockResolvedValue([]),
      },
      $transaction: (run: (t: typeof tx) => Promise<unknown>) => run(tx),
    });
  }

  function freshTx() {
    return {
      moderationAction: {
        findFirst: jest.fn().mockResolvedValue(null),
        // What applyStanding reads back: the decision this very transaction
        // has just written, as the database inside it would answer.
        findMany: jest
          .fn()
          .mockResolvedValue([{ kind: ModerationKind.BAN, endsAt: null }]),
        create: jest.fn().mockResolvedValue({
          id: 'a1',
          number: 12,
          kind: ModerationKind.BAN,
          rule: ReportReason.CHILD_SAFETY,
          target: null,
          endsAt: null,
        }),
      },
      bannedIdentity: { upsert: jest.fn().mockResolvedValue({}) },
      report: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({}),
        updateMany: jest.fn().mockResolvedValue({ count: 0 }),
      },
      user: {
        findUnique: jest.fn().mockResolvedValue({ status: 'ACTIVE' }),
        update: jest.fn().mockResolvedValue({}),
      },
    };
  }

  it('bans, files the case in the queue, and tells the account', async () => {
    const tx = freshTx();
    const { svc, delivery } = serviceWith(
      { id: ADA.id, role: UserRole.USER, status: 'ACTIVE', email: 'ada@x' },
      tx,
    );

    await expect(svc.autoAct(input)).resolves.toEqual({ decided: true });
    const [[created]] = tx.moderationAction.create.mock.calls as [
      [{ data: Record<string, unknown> }],
    ];
    expect(created.data).toMatchObject({
      subjectId: ADA.id,
      moderatorId: null,
      kind: ModerationKind.BAN,
      rule: ReportReason.CHILD_SAFETY,
      removedContent: false,
    });
    expect(tx.bannedIdentity.upsert).toHaveBeenCalled();
    const [[standing]] = tx.user.update.mock.calls as [
      [{ data: { status: string } }],
    ];
    expect(standing.data.status).toBe('BANNED');
    const [[filed]] = tx.report.create.mock.calls as [
      [{ data: Record<string, unknown> }],
    ];
    expect(filed.data).toMatchObject({
      reporterId: null,
      target: ReportTarget.USER,
      targetId: ADA.id,
      reason: ReportReason.CHILD_SAFETY,
    });
    // The account hears why, and the team hears that something is waiting.
    expect(delivery.tell).toHaveBeenCalled();
    expect(delivery.tellMany).toHaveBeenCalled();
  });

  it('never decides about the team: the case is filed, and a person decides', async () => {
    const tx = freshTx();
    const { svc, delivery } = serviceWith(
      { id: 'mod', role: UserRole.MODERATOR, status: 'ACTIVE', email: 'm@x' },
      tx,
    );

    await expect(svc.autoAct(input)).resolves.toEqual({ decided: false });
    expect(tx.moderationAction.create).not.toHaveBeenCalled();
    expect(tx.bannedIdentity.upsert).not.toHaveBeenCalled();
    expect(tx.user.update).not.toHaveBeenCalled();
    expect(tx.report.create).toHaveBeenCalled();
    expect(delivery.tell).not.toHaveBeenCalled();
  });

  it('a second match makes no second case and sends no second notice', async () => {
    const tx = freshTx();
    tx.moderationAction.findFirst.mockResolvedValue({
      id: 'a0',
      number: 3,
      kind: ModerationKind.BAN,
      rule: ReportReason.CHILD_SAFETY,
      target: null,
      endsAt: null,
    });
    tx.report.findFirst.mockResolvedValue({ id: 'r0' });
    const { svc, delivery } = serviceWith(
      { id: ADA.id, role: UserRole.USER, status: 'BANNED', email: 'ada@x' },
      tx,
    );

    await expect(svc.autoAct(input)).resolves.toEqual({ decided: true });
    expect(tx.moderationAction.create).not.toHaveBeenCalled();
    expect(tx.report.create).not.toHaveBeenCalled();
    expect(delivery.tell).not.toHaveBeenCalled();
    // The team is still told: an attempt is worth knowing about.
    expect(delivery.tellMany).toHaveBeenCalled();
  });

  it('a deleted account is nobody to decide about', async () => {
    const tx = freshTx();
    const { svc } = serviceWith(
      { id: ADA.id, role: UserRole.USER, status: 'DELETED', email: 'ada@x' },
      tx,
    );

    await expect(svc.autoAct(input)).resolves.toEqual({ decided: false });
    expect(tx.moderationAction.create).not.toHaveBeenCalled();
    expect(tx.report.create).not.toHaveBeenCalled();
  });
});

describe("the machine's removal of content", () => {
  const input = {
    kind: ModerationKind.REMOVE,
    rule: ReportReason.SEXUAL_CONTENT,
    message: 'Your post was removed.',
    note: 'the classifier saw sexual at 97% confidence',
    target: ReportTarget.POST,
    targetId: 'post-1',
  };

  function serviceWith(
    content: Record<string, unknown> | null,
    tx: Record<string, unknown>,
  ) {
    return service({
      post: { findUnique: jest.fn().mockResolvedValue(content) },
      user: {
        // The subject is read here, and again by applyStanding inside the
        // transaction; both need an ordinary active account.
        findUnique: jest.fn().mockResolvedValue({
          id: ADA.id,
          role: UserRole.USER,
          status: 'ACTIVE',
          email: 'ada@x',
        }),
        findMany: jest.fn().mockResolvedValue([{ id: 'admin' }]),
        update: jest.fn().mockResolvedValue({}),
      },
      // What the strike ladder reads after a fresh decision: nothing stands
      // on this account yet, so no threshold is crossed.
      moderationAction: {
        findMany: jest.fn().mockResolvedValue([]),
      },
      $transaction: (run: (t: typeof tx) => Promise<unknown>) => run(tx),
    });
  }

  function freshTx() {
    return {
      moderationAction: {
        findFirst: jest.fn().mockResolvedValue(null),
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockResolvedValue({
          id: 'a2',
          number: 13,
          kind: ModerationKind.REMOVE,
          rule: ReportReason.SEXUAL_CONTENT,
          target: ReportTarget.POST,
          endsAt: null,
        }),
      },
      report: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({}),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      post: { updateMany: jest.fn().mockResolvedValue({ count: 1 }) },
      user: {
        findUnique: jest.fn().mockResolvedValue({ status: 'ACTIVE' }),
        update: jest.fn().mockResolvedValue({}),
      },
    };
  }

  it('takes the post down, on the record, and answers the reports about it', async () => {
    const tx = freshTx();
    const { svc, delivery } = serviceWith(
      { authorId: ADA.id, content: 'the words', deletedAt: null },
      tx,
    );

    await expect(
      svc.autoAct({ ...input, subjectId: undefined }),
    ).resolves.toEqual({ decided: true });

    // The post itself went down, the way its author deleting it would.
    const [[taken]] = tx.post.updateMany.mock.calls as unknown as [
      [{ where: Record<string, unknown>; data: Record<string, unknown> }],
    ];
    expect(taken.where).toEqual({ id: 'post-1', deletedAt: null });
    expect(taken.data.deletedAt).not.toBeNull();
    const [[created]] = tx.moderationAction.create.mock.calls as [
      [{ data: Record<string, unknown> }],
    ];
    expect(created.data).toMatchObject({
      subjectId: ADA.id,
      moderatorId: null,
      kind: ModerationKind.REMOVE,
      target: ReportTarget.POST,
      targetId: 'post-1',
      removedContent: true,
      snapshot: 'the words',
    });
    // The reports about the content are answered by the machine, with no
    // person's name on them.
    const [[answered]] = tx.report.updateMany.mock.calls as unknown as [
      [{ data: Record<string, unknown> }],
    ];
    expect(answered.data).toMatchObject({ status: 'ACTIONED', actionId: 'a2' });
    expect(delivery.tell).toHaveBeenCalled();
  });

  it('content gone before the machine reached it is nobody to decide about', async () => {
    const tx = freshTx();
    const { svc } = serviceWith(
      { authorId: ADA.id, content: 'the words', deletedAt: new Date() },
      tx,
    );

    await expect(svc.autoAct(input)).resolves.toEqual({ decided: false });
    expect(tx.moderationAction.create).not.toHaveBeenCalled();
    expect(tx.post.updateMany).not.toHaveBeenCalled();
  });

  it('the same removal makes no second decision about the same post', async () => {
    const tx = freshTx();
    tx.moderationAction.findFirst.mockResolvedValue({
      id: 'a1',
      number: 12,
      kind: ModerationKind.REMOVE,
      rule: ReportReason.SEXUAL_CONTENT,
      target: ReportTarget.POST,
      endsAt: null,
    });
    const { svc } = serviceWith(
      { authorId: ADA.id, content: 'the words', deletedAt: null },
      tx,
    );

    await expect(svc.autoAct(input)).resolves.toEqual({ decided: true });
    expect(tx.moderationAction.create).not.toHaveBeenCalled();
    expect(tx.post.updateMany).not.toHaveBeenCalled();
  });
});

describe("the machine's hold", () => {
  const input = {
    target: ReportTarget.POST,
    targetId: 'post-1',
    rule: ReportReason.SEXUAL_CONTENT,
    note: 'the classifier saw sexual at 70% confidence',
  };

  function serviceWith(
    content: Record<string, unknown> | null,
    tx: Record<string, unknown>,
  ) {
    return service({
      post: { findUnique: jest.fn().mockResolvedValue(content) },
      // The team is told a case waits, and telling them reads the staff
      // list from here, outside the transaction.
      user: { findMany: jest.fn().mockResolvedValue([{ id: 'admin' }]) },
      $transaction: (run: (t: typeof tx) => Promise<unknown>) => run(tx),
    });
  }

  function freshTx() {
    return {
      post: { updateMany: jest.fn().mockResolvedValue({ count: 1 }) },
      comment: { updateMany: jest.fn().mockResolvedValue({ count: 1 }) },
      report: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({}),
      },
    };
  }

  it('marks the row held and files the case, with no action and no notice', async () => {
    const tx = freshTx();
    const { svc, delivery } = serviceWith(
      { authorId: ADA.id, content: 'the words', deletedAt: null },
      tx,
    );

    await expect(svc.autoHold(input)).resolves.toEqual({ held: true });

    const [[marked]] = tx.post.updateMany.mock.calls as unknown as [
      [{ where: Record<string, unknown>; data: Record<string, unknown> }],
    ];
    expect(marked.where).toEqual({
      id: 'post-1',
      deletedAt: null,
      heldAt: null,
    });
    expect(marked.data.heldAt).not.toBeNull();
    const [[filed]] = tx.report.create.mock.calls as [
      [{ data: Record<string, unknown> }],
    ];
    expect(filed.data).toMatchObject({
      reporterId: null,
      target: ReportTarget.POST,
      targetId: 'post-1',
      reason: ReportReason.SEXUAL_CONTENT,
    });
    // The team is told something waits; the author is not, because nothing
    // has happened to them yet.
    expect(delivery.tellMany).toHaveBeenCalled();
    expect(delivery.tell).not.toHaveBeenCalled();
  });

  it('the same doubt makes no second case', async () => {
    const tx = freshTx();
    tx.report.findFirst.mockResolvedValue({ id: 'r0' });
    const { svc } = serviceWith(
      { authorId: ADA.id, content: 'the words', deletedAt: null },
      tx,
    );

    await expect(svc.autoHold(input)).resolves.toEqual({ held: true });
    expect(tx.report.create).not.toHaveBeenCalled();
  });

  it('content already held is not held twice', async () => {
    const tx = freshTx();
    tx.post.updateMany.mockResolvedValue({ count: 0 });
    const { svc, delivery } = serviceWith(
      { authorId: ADA.id, content: 'the words', deletedAt: null },
      tx,
    );

    await expect(svc.autoHold(input)).resolves.toEqual({ held: false });
    expect(tx.report.create).not.toHaveBeenCalled();
    expect(delivery.tellMany).not.toHaveBeenCalled();
  });

  it('only posts and comments can be held', async () => {
    const tx = freshTx();
    const { svc } = serviceWith(null, tx);

    await expect(
      svc.autoHold({ ...input, target: ReportTarget.USER }),
    ).resolves.toEqual({ held: false });
    expect(tx.post.updateMany).not.toHaveBeenCalled();
  });
});

describe("the machine's demotion", () => {
  const input = {
    targetId: 'post-1',
    rule: ReportReason.SEXUAL_CONTENT,
    note: 'the classifier saw sexual at 40% confidence',
  };

  const demoted = (post: Record<string, unknown>, count = 1) => {
    const prisma = {
      post: {
        updateMany: jest.fn().mockResolvedValue({ count }),
        findUnique: jest.fn().mockResolvedValue(post),
      },
    };
    return { ...service(prisma), prisma };
  };

  it('marks the row demoted and tells the author, with no case filed', async () => {
    const { svc, delivery, prisma } = demoted({ authorId: ADA.id });

    await expect(svc.autoDemote(input)).resolves.toEqual({ demoted: true });

    const [[marked]] = prisma.post.updateMany.mock.calls as unknown as [
      [{ where: Record<string, unknown>; data: Record<string, unknown> }],
    ];
    // The same guard a hold marks behind: nothing deleted, nothing already
    // judged, and not a post a person is currently looking at.
    expect(marked.where).toEqual({
      id: 'post-1',
      deletedAt: null,
      heldAt: null,
      demotedAt: null,
    });
    expect(marked.data.demotedAt).not.toBeNull();
    // Told, because they cannot see the demotion any other way. No case,
    // because there is nothing for a person to decide.
    expect(delivery.tell).toHaveBeenCalledTimes(1);
    expect(delivery.tellMany).not.toHaveBeenCalled();
    const [[, , push]] = delivery.tell.mock.calls as unknown as [
      [string, unknown, { body: PushText }],
    ];
    const told = push;
    expect(render(told.body, 'en')).toContain('Fewer people');
    expect(render(told.body, 'en')).toContain('Adult content');
  });

  it('an already-demoted post is not demoted or told again', async () => {
    const { svc, delivery } = demoted({ authorId: ADA.id }, 0);

    // count 0 is also what a deleted or already-held row answers with:
    // the where clause refuses anything the demotion must not touch.
    await expect(svc.autoDemote(input)).resolves.toEqual({ demoted: false });
    expect(delivery.tell).not.toHaveBeenCalled();
  });
});

describe('dismissing a held case', () => {
  it('the hold goes with the case, and the author hears their post is up', async () => {
    const tx = {
      report: {
        findMany: jest.fn().mockResolvedValue([{ reporterId: 'rep' }]),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      post: {
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        findUnique: jest.fn().mockResolvedValue({ authorId: 'author-1' }),
      },
      comment: { updateMany: jest.fn().mockResolvedValue({ count: 0 }) },
    };
    const { svc, delivery } = service({
      report: tx.report,
      post: tx.post,
      comment: tx.comment,
    });

    await svc.dismiss(ADMIN, ReportTarget.POST, 'post-1');

    // A person looked and found nothing: what the machine held comes back.
    expect(tx.post.updateMany).toHaveBeenCalledWith({
      where: { id: 'post-1', heldAt: { not: null } },
      data: { heldAt: null },
    });
    const [[to, , push]] = delivery.tell.mock.calls as [
      [string, unknown, { body: PushText }],
    ];
    expect(to).toBe('author-1');
    expect(render(push.body, 'en')).toContain('up');
  });

  it('a row that was not held tells nobody', async () => {
    const tx = {
      report: {
        findMany: jest.fn().mockResolvedValue([]),
        updateMany: jest.fn().mockResolvedValue({ count: 0 }),
      },
      post: {
        updateMany: jest.fn().mockResolvedValue({ count: 0 }),
        findUnique: jest.fn(),
      },
      comment: {
        updateMany: jest.fn().mockResolvedValue({ count: 0 }),
        findUnique: jest.fn(),
      },
    };
    const { svc, delivery } = service({
      report: tx.report,
      post: tx.post,
      comment: tx.comment,
    });

    await svc.dismiss(ADMIN, ReportTarget.COMMENT, 'c-1');

    expect(tx.comment.findUnique).not.toHaveBeenCalled();
    expect(tx.post.findUnique).not.toHaveBeenCalled();
    expect(delivery.tell).not.toHaveBeenCalled();
  });
});
