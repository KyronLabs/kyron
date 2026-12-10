import {
  MediaJobStatus,
  MediaKind,
  ModerationKind,
  ReportReason,
  ReportTarget,
} from '@prisma/client';
import { MetricsService } from '../../infrastructure/observability/metrics.service';
import { EnforcementService } from '../moderation/enforcement.service';
import { MediaScanQueue } from './media-scan-queue.service';
import { MediaScanWorker } from './media-scan-worker.service';
import { TranscodeService } from './transcode.service';

/**
 * The worker against doubles: the subjects come from a pretend database, the
 * verdicts from a pretend classifier, and what the worker does with both is
 * the whole of this spec. Enforcement's consequences -- the action, the
 * hold's hold, the notice -- are its own specs' and the database specs'.
 */

const job = (
  over: Partial<{
    id: string;
    target: ReportTarget;
    targetId: string;
    userId: string;
  }> = {},
) =>
  ({
    id: 'scan-1',
    target: ReportTarget.POST,
    targetId: 'post-1',
    userId: 'author-1',
    status: MediaJobStatus.RUNNING,
    attempts: 1,
    lastError: null,
    claimedAt: new Date(),
    createdAt: new Date(),
    updatedAt: new Date(),
    ...over,
  }) as never;

/** Hands out a fixed list of jobs, then nothing -- like a draining queue. */
function fakeQueue(jobs: ReturnType<typeof job>[]) {
  const queued = [...jobs];
  return {
    claim: jest.fn(() => Promise.resolve(queued.shift() ?? null)),
    finish: jest.fn(() => Promise.resolve()),
    fail: jest.fn(() => Promise.resolve()),
    depth: jest.fn(() => Promise.resolve({ pending: 0, failed: 0 })),
  };
}

const verdict = (flag: boolean, confidence: number, category: string) => ({
  flag,
  confidence,
  category,
});

function build(parts: {
  queue: ReturnType<typeof fakeQueue>;
  subject?: Record<string, unknown> | null;
  imageAvailable?: boolean;
  textAvailable?: boolean;
  image?: () => Promise<unknown>;
  text?: () => Promise<unknown>;
  cutPoster?: () => Promise<Buffer | null>;
  media?: { url: string | null; kind: MediaKind }[];
  fetchBytes?: () => Promise<Response>;
}) {
  const scan = {
    imageAvailable: parts.imageAvailable ?? true,
    textAvailable: parts.textAvailable ?? true,
    checkImage: jest.fn(parts.image ?? (() => Promise.resolve(null))),
    checkText: jest.fn(parts.text ?? (() => Promise.resolve(null))),
  };
  const transcode = {
    isAvailable: true,
    cutPoster: parts.cutPoster ?? jest.fn(() => Promise.resolve(null)),
  } as unknown as TranscodeService;
  const enforcement = {
    autoAct: jest.fn(() => Promise.resolve({ decided: true })),
    autoHold: jest.fn(() => Promise.resolve({ held: true })),
    autoDemote: jest.fn(() => Promise.resolve({ demoted: true })),
  };
  const prisma = {
    post: {
      findUnique: jest.fn(() =>
        Promise.resolve(
          parts.subject === undefined
            ? {
                authorId: 'author-1',
                content: '',
                deletedAt: null,
                media: parts.media ?? [],
              }
            : parts.subject,
        ),
      ),
      // What the machine's clean answer does to a demotion.
      updateMany: jest.fn(() => Promise.resolve({ count: 1 })),
    },
    comment: {
      findUnique: jest.fn(() => Promise.resolve(parts.subject ?? null)),
      // What the machine's clean answer does to a gate hold.
      updateMany: jest.fn(() => Promise.resolve({ count: 1 })),
    },
    report: {
      // No open system report stands for the subject unless a test says so.
      findFirst: jest.fn(() => Promise.resolve(null)),
    },
  };
  if (parts.fetchBytes) {
    jest.spyOn(global, 'fetch').mockImplementation(parts.fetchBytes);
  }

  const worker = new MediaScanWorker(
    parts.queue as unknown as MediaScanQueue,
    scan as never,
    transcode,
    enforcement as unknown as EnforcementService,
    prisma as never,
    new MetricsService(),
  );
  return { worker, enforcement, scan, prisma };
}

afterEach(() => {
  jest.restoreAllMocks();
});

describe('MediaScanWorker', () => {
  it('a clean subject finishes with nothing acted on', async () => {
    const queue = fakeQueue([job()]);
    const { worker, enforcement } = build({
      queue,
      image: () => Promise.resolve(verdict(false, 0.01, 'ok')),
      text: () => Promise.resolve(verdict(false, 0.01, 'ok')),
      subject: { authorId: 'a', content: 'hello', deletedAt: null, media: [] },
    });

    await worker.drain();

    expect(enforcement.autoAct).not.toHaveBeenCalled();
    expect(enforcement.autoHold).not.toHaveBeenCalled();
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
    expect(queue.fail).not.toHaveBeenCalled();
  });

  it('a confident, machine-judgeable answer takes the content down', async () => {
    const queue = fakeQueue([job()]);
    const { worker, enforcement } = build({
      queue,
      image: () => Promise.resolve(verdict(true, 0.97, 'sexual')),
      subject: {
        authorId: 'author-1',
        content: '',
        deletedAt: null,
        media: [{ url: 'https://cdn.invalid/pic.jpg', kind: MediaKind.IMAGE }],
      },
      fetchBytes: () =>
        Promise.resolve(new Response(Buffer.from('bytes'), { status: 200 })),
    });

    await worker.drain();

    expect(enforcement.autoAct).toHaveBeenCalledWith(
      expect.objectContaining({
        kind: ModerationKind.REMOVE,
        rule: ReportReason.SEXUAL_CONTENT,
        subjectId: 'author-1',
        target: ReportTarget.POST,
        targetId: 'post-1',
      }),
    );
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it("the removal message names the rule in Kyron's words", async () => {
    const queue = fakeQueue([
      job({ target: ReportTarget.COMMENT, targetId: 'c-1' }),
    ]);
    const { worker, enforcement } = build({
      queue,
      text: () => Promise.resolve(verdict(true, 0.99, 'hate')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });

    await worker.drain();

    const [[call]] = enforcement.autoAct.mock.calls as unknown as [
      [{ message: string; note: string }],
    ];
    expect(call.message).toContain('Your comment was removed');
    expect(call.message).toContain('hate speech');
    expect(call.note).toContain('hate');
  });

  it('a flagged answer below the ceiling is held for a person, not removed', async () => {
    const queue = fakeQueue([job()]);
    const { worker, enforcement } = build({
      queue,
      text: () => Promise.resolve(verdict(true, 0.7, 'violence')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });

    await worker.drain();

    expect(enforcement.autoAct).not.toHaveBeenCalled();
    expect(enforcement.autoHold).toHaveBeenCalledWith(
      expect.objectContaining({
        target: ReportTarget.POST,
        targetId: 'post-1',
        rule: ReportReason.VIOLENCE,
      }),
    );
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('a category the map does not know holds with something else', async () => {
    // The machine cannot judge what it has no rule for; a person reads the
    // vendor's own word in the case detail instead.
    const queue = fakeQueue([job()]);
    const { worker, enforcement } = build({
      queue,
      text: () => Promise.resolve(verdict(true, 0.9, 'self-harm')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });

    await worker.drain();

    expect(enforcement.autoAct).not.toHaveBeenCalled();
    expect(enforcement.autoHold).toHaveBeenCalledWith(
      expect.objectContaining({
        rule: ReportReason.SOMETHING_ELSE,
      }),
    );
  });

  it('a flagged answer under the hold line demotes the post, and files no case', async () => {
    const queue = fakeQueue([job()]);
    const { worker, enforcement } = build({
      queue,
      text: () => Promise.resolve(verdict(true, 0.4, 'sexual')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });

    await worker.drain();

    expect(enforcement.autoAct).not.toHaveBeenCalled();
    expect(enforcement.autoHold).not.toHaveBeenCalled();
    expect(enforcement.autoDemote).toHaveBeenCalledWith(
      expect.objectContaining({
        targetId: 'post-1',
        rule: ReportReason.SEXUAL_CONTENT,
        note: 'the classifier saw sexual at 40% confidence',
      }),
    );
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('a comment under the hold line is not demoted, because nothing ranks it', async () => {
    const queue = fakeQueue([
      job({ target: ReportTarget.COMMENT, targetId: 'c-1' }),
    ]);
    const { worker, enforcement, prisma } = build({
      queue,
      text: () => Promise.resolve(verdict(true, 0.4, 'sexual')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });

    await worker.drain();

    expect(enforcement.autoDemote).not.toHaveBeenCalled();
    expect(prisma.post.updateMany).not.toHaveBeenCalled();
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('a flag under the demotion line does nothing, and clears an old demotion', async () => {
    const queue = fakeQueue([job()]);
    const { worker, enforcement, prisma } = build({
      queue,
      text: () => Promise.resolve(verdict(true, 0.1, 'sexual')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });

    await worker.drain();

    expect(enforcement.autoDemote).not.toHaveBeenCalled();
    expect(prisma.post.updateMany).toHaveBeenCalledWith({
      where: { id: 'post-1', demotedAt: { not: null } },
      data: { demotedAt: null },
    });
  });

  it('a clean scan releases a gate hold when no system report stands for it', async () => {
    const queue = fakeQueue([job()]);
    const { worker, prisma } = build({
      queue,
      text: () => Promise.resolve(verdict(false, 0.01, 'ok')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });

    await worker.drain();

    expect(prisma.report.findFirst).toHaveBeenCalledWith({
      where: {
        target: 'POST',
        targetId: 'post-1',
        reporterId: null,
        status: { in: ['RECEIVED', 'REVIEWING'] },
      },
      select: { id: true },
    });
    expect(prisma.post.updateMany).toHaveBeenCalledWith({
      where: { id: 'post-1', heldAt: { not: null } },
      data: { heldAt: null },
    });
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('a clean scan leaves a hold alone while a system report waits on it', async () => {
    const queue = fakeQueue([job()]);
    const { worker, prisma } = build({
      queue,
      text: () => Promise.resolve(verdict(false, 0.01, 'ok')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });
    (prisma.report.findFirst as jest.Mock).mockReturnValue(
      Promise.resolve({ id: 'r-1' }),
    );

    await worker.drain();

    expect(prisma.post.updateMany).not.toHaveBeenCalledWith(
      expect.objectContaining({ data: { heldAt: null } }),
    );
    expect(prisma.comment.updateMany).not.toHaveBeenCalled();
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('a clean scan of a held comment releases it', async () => {
    const queue = fakeQueue([
      job({ target: ReportTarget.COMMENT, targetId: 'c-1' }),
    ]);
    const { worker, prisma } = build({
      queue,
      text: () => Promise.resolve(verdict(false, 0.01, 'ok')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });

    await worker.drain();

    expect(prisma.comment.updateMany).toHaveBeenCalledWith({
      where: { id: 'c-1', heldAt: { not: null } },
      data: { heldAt: null },
    });
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('a clean scan of a demoted post gives it its reach back', async () => {
    const queue = fakeQueue([job()]);
    const { worker, enforcement, prisma } = build({
      queue,
      image: () => Promise.resolve(verdict(false, 0.01, 'ok')),
      subject: {
        authorId: 'author-1',
        content: '',
        deletedAt: null,
        media: [{ url: 'https://cdn.invalid/pic.jpg', kind: MediaKind.IMAGE }],
      },
      fetchBytes: () =>
        Promise.resolve(new Response(Buffer.from('bytes'), { status: 200 })),
    });

    await worker.drain();

    expect(enforcement.autoDemote).not.toHaveBeenCalled();
    expect(prisma.post.updateMany).toHaveBeenCalledWith({
      where: { id: 'post-1', demotedAt: { not: null } },
      data: { demotedAt: null },
    });
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('a subject deleted while it waited is finished, not judged', async () => {
    const queue = fakeQueue([job()]);
    const { worker, enforcement } = build({
      queue,
      subject: null,
    });

    await worker.drain();

    expect(enforcement.autoAct).not.toHaveBeenCalled();
    expect(enforcement.autoHold).not.toHaveBeenCalled();
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('a classifier that fails fails the job, so the queue retries', async () => {
    const queue = fakeQueue([job()]);
    const { worker, enforcement } = build({
      queue,
      text: () => Promise.reject(new Error('the classifier answered 503')),
      subject: {
        authorId: 'author-1',
        content: 'words',
        deletedAt: null,
        media: [],
      },
    });

    await worker.drain();

    expect(enforcement.autoAct).not.toHaveBeenCalled();
    expect(queue.fail).toHaveBeenCalledWith(
      expect.objectContaining({ id: 'scan-1' }),
      expect.stringContaining('503'),
    );
    expect(queue.finish).not.toHaveBeenCalled();
  });

  it('a clip is judged by a frame cut from it', async () => {
    const queue = fakeQueue([job()]);
    const frame = Buffer.from('a keyframe');
    const { worker, enforcement, scan } = build({
      queue,
      image: () => Promise.resolve(verdict(false, 0.01, 'ok')),
      cutPoster: () => Promise.resolve(frame),
      subject: {
        authorId: 'author-1',
        content: '',
        deletedAt: null,
        media: [{ url: 'https://cdn.invalid/clip.mp4', kind: MediaKind.VIDEO }],
      },
      fetchBytes: () =>
        Promise.resolve(new Response(Buffer.from('bytes'), { status: 200 })),
    });

    await worker.drain();

    expect(scan.checkImage).toHaveBeenCalledWith(frame);
    expect(enforcement.autoAct).not.toHaveBeenCalled();
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('a clip with no frame to cut is passed over, not failed', async () => {
    // No ffmpeg, or a clip it cannot read: the content keeps whatever
    // chance a report gives it, and the scan is done either way.
    const queue = fakeQueue([job()]);
    const { worker, scan } = build({
      queue,
      cutPoster: () => Promise.resolve(null),
      subject: {
        authorId: 'author-1',
        content: '',
        deletedAt: null,
        media: [{ url: 'https://cdn.invalid/clip.mp4', kind: MediaKind.VIDEO }],
      },
      fetchBytes: () =>
        Promise.resolve(new Response(Buffer.from('bytes'), { status: 200 })),
    });

    await worker.drain();

    expect(scan.checkImage).not.toHaveBeenCalled();
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
    expect(queue.fail).not.toHaveBeenCalled();
  });

  it('a voice note is not sent anywhere', async () => {
    const queue = fakeQueue([job()]);
    const { worker, scan } = build({
      queue,
      subject: {
        authorId: 'author-1',
        content: '',
        deletedAt: null,
        media: [
          { url: 'https://cdn.invalid/voice.m4a', kind: MediaKind.VOICE },
        ],
      },
      fetchBytes: () =>
        Promise.resolve(new Response(Buffer.from('bytes'), { status: 200 })),
    });

    await worker.drain();

    expect(scan.checkImage).not.toHaveBeenCalled();
    expect(queue.finish).toHaveBeenCalledWith('scan-1');
  });

  it('media that cannot be fetched fails the job rather than passing it', async () => {
    const queue = fakeQueue([job()]);
    const { worker, enforcement } = build({
      queue,
      subject: {
        authorId: 'author-1',
        content: '',
        deletedAt: null,
        media: [{ url: 'https://cdn.invalid/pic.jpg', kind: MediaKind.IMAGE }],
      },
      fetchBytes: () => Promise.resolve(new Response('no', { status: 404 })),
    });

    await worker.drain();

    expect(enforcement.autoAct).not.toHaveBeenCalled();
    expect(queue.fail).toHaveBeenCalled();
  });
});
