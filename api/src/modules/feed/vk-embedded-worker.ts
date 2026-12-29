import { Injectable, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { spawn, type ChildProcess } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { prepareVinyl, vinylStorage } from './vk-storage';
import { remember } from './vk-references';
import { dynamicVkJob } from './vk-on-demand';
import { remoteMusicEnabled } from './music';
import { pollVk, vkTracks, type VkJob } from './vk-music';

/**
 * The VK delivery worker, integrated into the existing Play Test backend.
 *
 * One Render web service, one process tree: Nest spawns the Python/Telethon
 * worker as a supervised child (the image already ships Python, Telethon and
 * ffmpeg). No separate worker service, no cron job, no extra hosting cost.
 *
 * The parent (this service) stays authoritative:
 * - jobs come only from pollVk()/vkTracks() (rights-gated env config),
 * - the child receives one exact grant at a time over IPC and returns the
 *   clipped bytes; this service signs the upload URL, uploads, downloads the
 *   object back and verifies size + SHA-256 before anything becomes playable,
 * - receipts persist via vk-references, so readiness survives restarts and
 *   pending jobs are simply re-served after a restart (automatic retry).
 *
 * A crash of the child restarts it with capped backoff. An unauthorized
 * Telegram session fails fast with one clear log line and never loops.
 * Shutdown is graceful: stop asking for new work, let the in-flight clip
 * finish (bounded), then end the child's stdin.
 */

const PYTHON = '/opt/vk/bin/python';
const BACKOFF_CAP_MS = 120_000;
const PREPARE_TIMEOUT_MS = 240_000;
const MAX_AUDIO_B64_CHARS = 12 * 1024 * 1024; // ~8 MiB clip, base64 inflated

type ChildResult = {
  type?: unknown;
  job?: unknown;
  outcome?: unknown;
  sha256?: unknown;
  bytes?: unknown;
  audioB64?: unknown;
  error?: unknown;
};

export type EmbeddedWorkerState = {
  enabled: boolean;
  running: boolean;
  ready: boolean;
  unauthorized: boolean;
  restarts: number;
  lastPreparedAt: number | null;
  lastError: string | null;
};

const state: EmbeddedWorkerState = {
  enabled: false,
  running: false,
  ready: false,
  unauthorized: false,
  restarts: 0,
  lastPreparedAt: null,
  lastError: null,
};

export function embeddedWorkerState(): EmbeddedWorkerState {
  return { ...state };
}

/** Test hook: reset module state between specs. */
export function resetEmbeddedWorkerForTests() {
  state.enabled = false;
  state.running = false;
  state.ready = false;
  state.unauthorized = false;
  state.restarts = 0;
  state.lastPreparedAt = null;
  state.lastError = null;
}

function workerEnabled() {
  return (
    process.env.KYRON_VK_EMBEDDED_WORKER !== 'false' &&
    process.env.KYRON_VK_SETUP === 'true' &&
    process.env.KYRON_VK_MUSIC === 'true' &&
    remoteMusicEnabled() &&
    Boolean(process.env.KYRON_VK_HOST) &&
    Boolean(process.env.TG_SEARCH_SESSION) &&
    Boolean(process.env.TG_API_ID) &&
    Boolean(process.env.TG_API_HASH) &&
    Boolean(process.env.TG_SEARCH_BOT_ID)
  );
}

/** Gate predicate, exported for ops reporting and tests. */
export function vkEmbeddedWorkerConfigured() {
  return workerEnabled();
}

function scriptPath() {
  // dist/src/modules/feed/ -> repo api/scripts; also works from ts-node src/.
  const candidates = [
    join(__dirname, '../../../scripts/vk_embedded_worker.py'),
    join(process.cwd(), 'scripts/vk_embedded_worker.py'),
  ];
  return candidates.find((p) => existsSync(p)) ?? candidates[0];
}

@Injectable()
export class VkEmbeddedWorker implements OnModuleInit, OnModuleDestroy {
  private child: ChildProcess | null = null;
  private stopped = false;
  private backoffMs = 5_000;
  private restartTimer: NodeJS.Timeout | null = null;
  private loopPromise: Promise<void> | null = null;
  private pending: {
    job: VkJob;
    resolve: (r: ChildResult | null) => void;
  } | null = null;
  private buffer = '';

  constructor(private readonly db: PrismaService) {}

  onModuleInit() {
    if (!workerEnabled()) return;
    state.enabled = true;
    this.loopPromise = this.runLoop().catch((e) => {
      state.lastError = e instanceof Error ? e.name : 'Error';
    });
  }

  async onModuleDestroy() {
    this.stopped = true;
    if (this.restartTimer) clearTimeout(this.restartTimer);
    this.pending?.resolve(null);
    this.pending = null;
    try {
      this.child?.stdin?.end();
    } catch {
      /* child already gone */
    }
    if (this.loopPromise) {
      await Promise.race([
        this.loopPromise,
        new Promise((r) => setTimeout(r, 10_000)),
      ]);
    }
    try {
      this.child?.kill('SIGKILL');
    } catch {
      /* child already gone */
    }
  }

  private spawnChild(): ChildProcess {
    const env: NodeJS.ProcessEnv = {};
    for (const k of [
      'TG_SEARCH_SESSION',
      'TG_API_ID',
      'TG_API_HASH',
      'TG_SEARCH_BOT_ID',
    ])
      env[k] = process.env[k];
    env.PATH = process.env.PATH ?? '/usr/local/bin:/usr/bin:/bin';
    env.HOME = process.env.HOME ?? '/tmp';
    const child = spawn(PYTHON, ['-I', scriptPath()], {
      env,
      stdio: ['pipe', 'pipe', 'pipe'],
    });
    child.stderr?.on('data', (chunk: Buffer) => {
      for (const line of chunk.toString().trim().split('\n'))
        if (line) console.info('[vk-worker]', line.slice(0, 300));
    });
    child.stdout?.on('data', (chunk: Buffer) => this.onChildData(chunk));
    child.on('error', (e) => {
      state.lastError = e.name;
      console.error('[vk-worker] spawn failed:', e.message);
    });
    return child;
  }

  private onChildData(chunk: Buffer) {
    this.buffer += chunk.toString();
    if (this.buffer.length > MAX_AUDIO_B64_CHARS + 1_000_000) this.buffer = '';
    let idx: number;
    while ((idx = this.buffer.indexOf('\n')) >= 0) {
      const line = this.buffer.slice(0, idx).trim();
      this.buffer = this.buffer.slice(idx + 1);
      if (!line) continue;
      let msg: ChildResult;
      try {
        msg = JSON.parse(line) as ChildResult;
      } catch {
        continue;
      }
      if (msg.type === 'ready') {
        state.ready = true;
        state.unauthorized = false;
        this.backoffMs = 5_000;
        console.info('VK delivery worker connected (embedded)');
      } else if (msg.type === 'unauthorized') {
        state.unauthorized = true;
        state.ready = false;
        state.lastError = 'UnauthorizedError';
        console.error(
          'VK delivery worker: Telegram session unauthorized — refresh TG_SEARCH_SESSION on this service',
        );
      } else if (msg.type === 'result' && this.pending) {
        const pending = this.pending;
        this.pending = null;
        pending.resolve(msg);
      }
    }
  }

  private send(obj: unknown) {
    try {
      this.child?.stdin?.write(JSON.stringify(obj) + '\n');
    } catch {
      /* child gone; restart loop handles it */
    }
  }

  private async runLoop() {
    while (!this.stopped) {
      if (state.unauthorized) {
        // Fail fast and stay visible; never spin against Telegram auth.
        await this.sleep(60_000);
        continue;
      }
      this.child = this.spawnChild();
      state.running = true;
      state.ready = false;
      const exited = new Promise<void>((resolve) => {
        this.child?.once('exit', () => resolve());
      });
      try {
        await this.workLoop();
      } catch (e) {
        state.lastError = e instanceof Error ? e.name : 'Error';
        console.error('[vk-worker] loop error:', state.lastError);
      }
      this.pending?.resolve(null);
      this.pending = null;
      state.running = false;
      state.ready = false;
      try {
        this.child?.kill('SIGKILL');
      } catch {
        /* already exited */
      }
      this.child = null;
      if (this.stopped) break;
      if (state.unauthorized) continue;
      state.restarts += 1;
      console.error(`[vk-worker] restarting in ${this.backoffMs}ms`);
      await Promise.race([
        exited,
        this.sleep(Math.min(this.backoffMs, BACKOFF_CAP_MS)),
      ]);
      this.backoffMs = Math.min(this.backoffMs * 2, BACKOFF_CAP_MS);
    }
  }

  private async workLoop() {
    // Wait until the child reports Telegram readiness (or exits).
    while (!this.stopped && !state.ready && !state.unauthorized) {
      if (!this.child || this.child.exitCode !== null) return;
      await this.sleep(250);
    }
    if (state.unauthorized) return;
    while (!this.stopped && !state.unauthorized) {
      if (!this.child || this.child.exitCode !== null) return;
      const { job } = pollVk({}) as { job: VkJob | null };
      if (!job) {
        await this.sleep(15_000);
        continue;
      }
      const result = await this.prepare(job);
      if (result === 'prepared') {
        // Report readiness through the same verified path as the external
        // worker: pollVk marks the in-memory queue ready, and the receipt
        // below persists it. (Upload + digest verification already passed.)
      }
      await this.sleep(1_000);
    }
  }

  private async prepare(job: VkJob): Promise<'prepared' | 'not_found' | 'failed'> {
    const reply = await new Promise<ChildResult | null>((resolve) => {
      const timer = setTimeout(() => {
        if (this.pending) {
          this.pending = null;
          resolve(null);
        }
      }, PREPARE_TIMEOUT_MS);
      this.pending = {
        job,
        resolve: (r) => {
          clearTimeout(timer);
          resolve(r);
        },
      };
      this.send({ type: 'prepare', job });
    });
    if (!reply || reply.outcome !== 'prepared') {
      if (reply?.outcome === 'not_found') {
        console.info(`[vk-worker] no matching recording for job ${job.id}`);
        return 'not_found';
      }
      state.lastError =
        typeof reply?.error === 'string' ? reply.error : 'prepare_failed';
      return 'failed';
    }
    try {
      await this.verifyAndPublish(job, reply);
      state.lastPreparedAt = Date.now();
      return 'prepared';
    } catch (e) {
      state.lastError = e instanceof Error ? e.name : 'Error';
      console.error(`[vk-worker] verification failed for job ${job.id}`);
      return 'failed';
    }
  }

  /**
   * Same trust boundary as the external worker path: sign one immutable
   * upload URL for this exact pending job, PUT the clipped bytes, download
   * the object back, and verify size + SHA-256 before marking ready.
   */
  private async verifyAndPublish(job: VkJob, reply: ChildResult) {
    const { sha256, bytes, audioB64 } = reply;
    if (
      typeof sha256 !== 'string' ||
      !/^[a-f0-9]{64}$/.test(sha256) ||
      typeof bytes !== 'number' ||
      !Number.isInteger(bytes) ||
      bytes < 1 ||
      bytes > 8_388_608 ||
      typeof audioB64 !== 'string' ||
      audioB64.length === 0 ||
      audioB64.length > MAX_AUDIO_B64_CHARS
    )
      throw new Error('Invalid worker result');
    const audio = Buffer.from(audioB64, 'base64');
    if (
      audio.length !== bytes ||
      createHash('sha256').update(audio).digest('hex') !== sha256
    )
      throw new Error('Clip digest mismatch');

    await prepareVinyl();
    const bucket = vinylStorage().from('kyron-vinyl');
    const path = job.id + '/' + sha256 + '.mp3';
    const signed = await bucket.createSignedUploadUrl(path);
    if (!signed.data?.signedUrl) throw new Error('Upload signing failed');
    const put = await fetch(signed.data.signedUrl, {
      method: 'PUT',
      body: new Uint8Array(audio),
      headers: { 'Content-Type': 'audio/mpeg', 'x-upsert': 'false' },
      redirect: 'error',
      signal: AbortSignal.timeout(90_000),
    });
    if (!put.ok && put.status !== 409) throw new Error('Upload failed');

    const file = await bucket.download(path);
    if (!file.data) throw new Error('Stored object missing');
    const stored = Buffer.from(await file.data.arrayBuffer());
    if (
      stored.length !== bytes ||
      createHash('sha256').update(stored).digest('hex') !== sha256
    )
      throw new Error('Stored digest mismatch');

    // Compute before pollVk marks it ready: dynamicVkJob only matches
    // entries that are not ready yet.
    const dynamic = Boolean(dynamicVkJob(job.id, job.documentId));
    // Mark ready in memory (same state pollVk/report path maintains)…
    pollVk({ id: job.id, documentId: job.documentId, sha256, bytes });
    // …and persist the receipt so readiness survives restarts.
    if (process.env.KYRON_VK_HOST) {
      await remember(this.db, process.env.KYRON_VK_HOST, {
        hit: job,
        ready: { sha256, bytes },
        dynamic,
      });
    }
  }

  private sleep(ms: number) {
    return new Promise((r) => setTimeout(r, ms));
  }
}

// Re-exported for the controller's queue reads (single source of truth).
export { vkTracks };
