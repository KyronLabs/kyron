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
type Page = {
  listId: string;
  page: number;
  items: Hit[];
  nextCursor: string | null;
};
type CursorState = {
  term: string;
  offset: string;
  offsets: Set<string>;
  listId: string;
  page: number;
  seen: Set<string>;
  until: number;
};
type Request = {
  id: string;
  term: string;
  offset?: string;
  listId: string;
  page: number;
};
type Slot = {
  request: Request;
  promise: Promise<Page>;
  finish: (hits?: Hit[], nextOffset?: string) => void;
  sent: boolean;
};
const PAGE_TTL_MS = 30 * 60 * 1000;
const PAGE_CACHE_TTL_MS = 60 * 1000;
const MAX_PAGES_PER_LIST = 100;
const MAX_PAGE_CACHE = 1000;
const MAX_CURSORS = 10000;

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

/**
 * Paginated Telegram inline catalogue retrieval. Telegram's offset is opaque
 * and never trusted from the client: we issue a random, query-bound cursor and
 * retain its Telegram offset + list/page identity on the API. Each response
 * preserves one original VK page as an ordered list section.
 */
export class Discovery {
  private slots = new Map<string, Slot>();
  private recent = new Map<string, number>();
  private cache = new Map<string, { until: number; page: Page }>();
  private cursors = new Map<string, CursorState>();
  private wake?: () => void;
  private last = 0;

  async search(user: string, input: unknown, cursorInput?: unknown) {
    checkEnabled();
    const term = clean(input);
    if (
      term.length < 2 ||
      term.length > 80 ||
      typeof input !== 'string' ||
      input.length > 120
    )
      throw new BadRequestException();
    if (
      cursorInput !== undefined &&
      cursorInput !== null &&
      (typeof cursorInput !== 'string' || !/^[0-9a-f-]{36}$/.test(cursorInput))
    )
      throw new BadRequestException('Invalid VK continuation cursor');

    const termKey = term.toLowerCase();
    const cursor = typeof cursorInput === 'string' ? cursorInput : undefined;
    const now = Date.now();
    this.prune(now);
    let state: CursorState;
    if (cursor) {
      const found = this.cursors.get(cursor);
      if (!found || found.term !== termKey || found.until <= now)
        throw new BadRequestException('Expired or mismatched VK list cursor');
      state = found;
    } else {
      state = {
        term: termKey,
        offset: '',
        offsets: new Set<string>(),
        listId: randomUUID(),
        page: 1,
        seen: new Set<string>(),
        until: now + PAGE_TTL_MS,
      };
    }

    for (const [uid, until] of this.recent)
      if (until <= now) this.recent.delete(uid);
    if (!cursor) {
      if (this.recent.has(user) || this.recent.size >= 100)
        throw new HttpException('Try again shortly', 429);
      this.recent.set(user, now + 750);
    }

    const slotKey = `${termKey}:${cursor ?? 'first'}`;
    const cached = this.cache.get(slotKey);
    if (cached && cached.until > now) return this.formatPage(cached.page);

    let slot = this.slots.get(slotKey);
    if (!slot) {
      if (this.slots.size >= 4 || (!cursor && now - this.last < 500))
        throw new HttpException('Busy', 429);
      this.last = now;
      let finish!: Slot['finish'];
      const promise = new Promise<Page>((resolve, reject) => {
        const timeout = setTimeout(() => finish(), 10000);
        finish = (rows, nextOffset) => {
          clearTimeout(timeout);
          this.slots.delete(slotKey);
          if (!rows) {
            reject(new ServiceUnavailableException());
            return;
          }
          const unique = rows.filter((row) => {
            if (state.seen.has(row.documentId)) return false;
            state.seen.add(row.documentId);
            return true;
          });
          let nextCursor: string | null = null;
          if (
            typeof nextOffset === 'string' &&
            nextOffset.length > 0 &&
            nextOffset.length <= 512 &&
            !state.offsets.has(nextOffset) &&
            state.page < MAX_PAGES_PER_LIST
          ) {
            state.offsets.add(nextOffset);
            nextCursor = randomUUID();
            this.cursors.set(nextCursor, {
              term: termKey,
              offset: nextOffset,
              offsets: state.offsets,
              listId: state.listId,
              page: state.page + 1,
              seen: state.seen,
              until: Date.now() + PAGE_TTL_MS,
            });
          }
          const page: Page = {
            listId: state.listId,
            page: state.page,
            items: unique,
            nextCursor,
          };
          this.cache.set(slotKey, {
            until: Date.now() + PAGE_CACHE_TTL_MS,
            page,
          });
          while (this.cache.size > MAX_PAGE_CACHE)
            this.cache.delete(this.cache.keys().next().value!);
          resolve(page);
        };
      });
      slot = {
        request: {
          term,
          id: randomUUID(),
          ...(state.offset ? { offset: state.offset } : {}),
          listId: state.listId,
          page: state.page,
        },
        promise,
        finish,
        sent: false,
      };
      this.slots.set(slotKey, slot);
      if (hostedSearchEnabled()) {
        slot.sent = true;
        const id = slot.request.id;
        void hostedSearch(term, state.offset || undefined)
          .then((result) =>
            this.report({
              id,
              hits: result.hits,
              nextOffset: result.nextOffset,
            }),
          )
          .catch(
            () =>
              this.slots.get(slotKey)?.request.id === id &&
              this.slots.get(slotKey)?.finish(),
          );
      } else this.wake?.();
    }

    const page = await slot.promise;
    checkEnabled();
    registerDynamicVkHits(page.items);
    const allowed = new Map<string, number>();
    const tracks = vkTracks(undefined, allowed);
    const items: Array<Record<string, unknown>> = page.items.map(
      ({ documentId, title, artist }) => {
        const track = tracks.find((t) => t.id === allowed.get(documentId));
        if (!track) {
          // Never expose Telegram's private document ID to the client.
          if (onDemandVkEnabled()) {
            const entry = dynamicVkByDocumentId(documentId);
            if (entry)
              return {
                title,
                artist,
                id: entry.hit.id,
                provider: 'vk',
                pending: !entry.ready,
                ...(entry.ready ? this.trackFields(entry.hit.id, tracks) : {}),
              };
          }
          return { title, artist, status: 'unavailable' };
        }
        return {
          title: track.title,
          artist: track.artist,
          ...this.trackPayload(track),
        };
      },
    );
    return {
      listId: page.listId,
      page: page.page,
      nextCursor: page.nextCursor,
      items,
    };
  }

  private trackFields(id: number, tracks: ReturnType<typeof vkTracks>) {
    const track = tracks.find((row) => row.id === id);
    return track ? this.trackPayload(track) : {};
  }

  private trackPayload(track: ReturnType<typeof vkTracks>[number]) {
    const { id, credit, waveform, provider, lrc, limit } = track;
    return { id, credit, waveform, provider, lrc, limit, pending: false };
  }

  private formatPage(page: Page) {
    const items: Array<Record<string, unknown>> = page.items.map(
      ({ documentId, title, artist }) => {
        const allowed = new Map<string, number>();
        const tracks = vkTracks(undefined, allowed);
        const track = tracks.find((t) => t.id === allowed.get(documentId));
        if (track)
          return {
            title: track.title,
            artist: track.artist,
            ...this.trackPayload(track),
          };
        if (onDemandVkEnabled()) {
          const entry = dynamicVkByDocumentId(documentId);
          if (entry)
            return {
              title,
              artist,
              id: entry.hit.id,
              provider: 'vk',
              pending: !entry.ready,
              ...(entry.ready ? this.trackFields(entry.hit.id, tracks) : {}),
            };
        }
        return { title, artist, status: 'unavailable' };
      },
    );
    return {
      listId: page.listId,
      page: page.page,
      nextCursor: page.nextCursor,
      items,
    };
  }

  private prune(now: number) {
    for (const [key, item] of this.cache)
      if (item.until <= now) this.cache.delete(key);
    for (const [key, item] of this.cursors)
      if (item.until <= now) this.cursors.delete(key);
    while (this.cursors.size > MAX_CURSORS)
      this.cursors.delete(this.cursors.keys().next().value!);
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
      hits.push({
        documentId,
        title: clean(title),
        artist: clean(artist),
      });
    }
    const nextOffset =
      typeof body.nextOffset === 'string' && body.nextOffset.length <= 512
        ? body.nextOffset
        : undefined;
    slot.finish(hits, nextOffset);
    return { accepted: true };
  }
}
export const discovery = new Discovery();
