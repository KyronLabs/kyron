import { hostedSearchEnabled, hostedSearch } from './vk-hosted';
import {
  BadRequestException,
  HttpException,
  ServiceUnavailableException,
  NotFoundException,
} from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { vkTracks } from './vk-music';
import {
  dynamicVkByDocumentId,
  onDemandVkEnabled,
  registerDynamicVkHits,
} from './vk-on-demand';
type Hit = { documentId: string; title: string; artist: string };
type Request = { id: string; term: string };
type Slot = {
  request: Request;
  promise: Promise<Hit[]>;
  finish: (hits?: Hit[]) => void;
  sent: boolean;
};
function checkEnabled() {
  if (
    process.env.KYRON_VK_MUSIC !== 'true' ||
    process.env.KYRON_MUSIC_PREVIEW !== 'true' ||
    process.env.KYRON_MUSIC_CATALOGUE === 'true'
  )
    throw new NotFoundException();
}
function clean(v: unknown) {
  return typeof v === 'string'
    ? v
        .replace(/[\p{Cc}\p{Cf}]/gu, ' ')
        .trim()
        .replace(/\s+/g, ' ')
        .slice(0, 150)
    : '';
}
export class Discovery {
  private slots = new Map<string, Slot>();
  private recent = new Map<string, number>();
  private cache = new Map<string, { until: number; hits: Hit[] }>();
  private wake?: () => void;
  private last = 0;
  async search(user: string, input: unknown) {
    checkEnabled();
    const term = clean(input);
    if (
      term.length < 2 ||
      term.length > 80 ||
      typeof input !== 'string' ||
      input.length > 120
    )
      throw new BadRequestException();
    const key = term.toLowerCase();
    const now = Date.now();
    for (const [uid, until] of this.recent)
      if (until <= now) this.recent.delete(uid);
    for (const [q, item] of this.cache)
      if (item.until <= now) this.cache.delete(q);
    if (this.recent.has(user) || this.recent.size >= 100)
      throw new HttpException('Try again shortly', 429);
    this.recent.set(user, now + 3000);
    let hits = this.cache.get(key)?.hits;
    if (!hits) {
      let slot = this.slots.get(key);
      if (!slot) {
        if (this.slots.size >= 4 || now - this.last < 1000)
          throw new HttpException('Busy', 429);
        this.last = now;
        let finish!: Slot['finish'];
        const promise = new Promise<Hit[]>((resolve, reject) => {
          const timeout = setTimeout(() => finish(), 10000);
          finish = (rows) => {
            clearTimeout(timeout);
            this.slots.delete(key);
            if (!rows) {
              reject(new ServiceUnavailableException());
              return;
            }
            this.cache.set(key, { until: Date.now() + 60000, hits: rows });
            resolve(rows);
          };
        });
        slot = {
          request: { term, id: randomUUID() },
          promise,
          finish,
          sent: false,
        };
        this.slots.set(key, slot);
        if (hostedSearchEnabled()) {
          slot.sent = true;
          const id = slot.request.id;
          void hostedSearch(term)
            .then((hits) => this.report({ id, hits }))
            .catch(
              () =>
                this.slots.get(key)?.request.id === id &&
                this.slots.get(key)?.finish(),
            );
        } else this.wake?.();
      }
      hits = await slot.promise;
    }
    checkEnabled();
    registerDynamicVkHits(hits);
    const allowed = new Map<string, number>();
    const tracks = vkTracks(undefined, allowed);
    return hits.map(({ documentId, title, artist }) => {
      const track = tracks.find((t) => t.id === allowed.get(documentId));
      if (!track) {
        // Search-only hit: expose the stable VK id (never the documentId) so
        // the picker can request preparation and poll for readiness. Playback
        // and posting stay gated until the worker upload is verified.
        if (onDemandVkEnabled()) {
          const entry = dynamicVkByDocumentId(documentId);
          if (entry)
            return {
              title,
              artist,
              id: entry.hit.id,
              provider: 'vk',
              pending: true,
            };
        }
        return { title, artist };
      }
      const { id, credit, waveform, provider, lrc, limit } = track;
      return {
        title: track.title,
        artist: track.artist,
        id,
        credit,
        waveform,
        provider,
        lrc,
        limit,
      };
    });
  }
  async take() {
    checkEnabled();
    const next = () => Array.from(this.slots.values()).find((s) => !s.sent);
    if (!next()) {
      if (this.wake) throw new HttpException('Worker busy', 429);
      await new Promise<void>((resolve) => {
        const timer = setTimeout(() => done(), 20000);
        const done = () => {
          clearTimeout(timer);
          this.wake = undefined;
          resolve();
        };
        this.wake = done;
      });
    }
    const slot = next();
    if (!slot) return { query: null };
    slot.sent = true;
    return { query: slot.request };
  }
  report(body: Record<string, unknown>) {
    checkEnabled();
    const slot = Array.from(this.slots.values()).find(
      (s) => s.sent && s.request.id === body?.id,
    );
    if (!slot) return { accepted: false };
    if (!Array.isArray(body.hits)) {
      slot.finish();
      return { accepted: true };
    }
    const hits: Hit[] = [];
    for (const v of body.hits.slice(0, 25) as unknown[]) {
      if (!v || typeof v !== 'object') continue;
      const { title, artist, documentId } = v as Record<string, unknown>;
      if (
        typeof documentId !== 'string' ||
        !/^\d{1,20}$/.test(documentId) ||
        !clean(title) ||
        hits.some((h) => h.documentId === documentId)
      )
        continue;
      hits.push({ documentId, title: clean(title), artist: clean(artist) });
    }
    slot.finish(hits);
    return { accepted: true };
  }
}
export const discovery = new Discovery();
