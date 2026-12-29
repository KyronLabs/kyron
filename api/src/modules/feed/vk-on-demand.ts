import { createHash } from 'node:crypto';

export type DynamicVkHit = {
  id: number;
  documentId: string;
  title: string;
  artist: string;
  credit: string;
  licenseId: string;
  expiresAtMs: number;
  worldwideInteractive: true;
};

export type DynamicVkReady = {
  sha256: string;
  bytes: number;
};

const MAX_ENTRIES = 5000;
const TTL_MS = 30 * 60 * 1000;
const entries = new Map<
  string,
  { hit: DynamicVkHit; ready?: DynamicVkReady; until: number }
>();

function enabled() {
  return process.env.KYRON_VK_ON_DEMAND === 'true';
}

function rights() {
  const licenseId = process.env.KYRON_VK_SUBLICENSE_ID?.trim();
  const expiresAtMs = Number(process.env.KYRON_VK_SUBLICENSE_EXPIRES_AT_MS);
  if (
    !licenseId ||
    !Number.isSafeInteger(expiresAtMs) ||
    expiresAtMs <= Date.now() + 120000
  )
    return null;
  return { licenseId, expiresAtMs };
}

function idFor(documentId: string) {
  const digest = createHash('sha256').update(documentId).digest();
  // v6 IDs are deliberately limited to eight digits by the mobile wire format.
  let id = 10000000 + (digest.readUInt32BE(0) % 89999999);
  const occupied = new Set(
    Array.from(entries.entries())
      .filter(([key]) => key !== documentId)
      .map(([, entry]) => entry.hit.id),
  );
  while (Array.from(occupied).includes(id))
    id = id === 99999999 ? 10000000 : id + 1;
  return id;
}

function prune() {
  const now = Date.now();
  for (const [documentId, entry] of entries)
    if (
      (!entry.ready && entry.until <= now) ||
      entry.hit.expiresAtMs <= now + 120000
    )
      entries.delete(documentId);
  while (entries.size > MAX_ENTRIES) {
    const victim = Array.from(entries).find(([, v]) => !v.ready);
    if (!victim) break;
    entries.delete(victim[0]);
  }
}

export function onDemandVkEnabled() {
  return (
    enabled() &&
    process.env.KYRON_MUSIC_PREVIEW === 'true' &&
    process.env.KYRON_MUSIC_CATALOGUE !== 'true' &&
    rights() !== null
  );
}

export function registerDynamicVkHits(
  rows: Array<{ documentId: string; title: string; artist: string }>,
) {
  if (!onDemandVkEnabled()) return;
  const grant = rights();
  if (!grant) return;
  prune();
  for (const row of rows) {
    if (!/^\d{1,20}$/.test(row.documentId) || !row.title || !row.artist)
      continue;
    const hit: DynamicVkHit = {
      id: entries.get(row.documentId)?.hit.id ?? idFor(row.documentId),
      documentId: row.documentId,
      title: row.title,
      artist: row.artist,
      credit: `VK Music · sublicense ${grant.licenseId}`,
      licenseId: grant.licenseId,
      expiresAtMs: grant.expiresAtMs,
      worldwideInteractive: true,
    };
    const existing = entries.get(row.documentId);
    entries.set(row.documentId, {
      hit,
      ready: existing?.ready,
      until: Date.now() + TTL_MS,
    });
  }
  prune();
}

export function dynamicVkTracks() {
  if (!onDemandVkEnabled()) return [] as Array<DynamicVkHit & DynamicVkReady>;
  prune();
  return Array.from(entries.values())
    .filter(
      (
        entry,
      ): entry is { hit: DynamicVkHit; ready: DynamicVkReady; until: number } =>
        Boolean(entry.ready),
    )
    .map(({ hit, ready }) => ({ ...hit, ...ready }));
}

export function dynamicVkPending() {
  if (!onDemandVkEnabled()) return [] as DynamicVkHit[];
  prune();
  return Array.from(entries.values())
    .filter((entry) => !entry.ready)
    .map(({ hit }) => hit);
}

export function dynamicVkJob(id: number, documentId: string) {
  if (!onDemandVkEnabled()) return undefined;
  prune();
  const entry = entries.get(documentId);
  return entry && entry.hit.id === id && !entry.ready ? entry.hit : undefined;
}

export function markDynamicVkReady(
  id: number,
  documentId: string,
  ready: DynamicVkReady,
) {
  if (!onDemandVkEnabled()) return false;
  prune();
  const entry = entries.get(documentId);
  if (
    !entry ||
    entry.hit.id !== id ||
    entry.hit.expiresAtMs <= Date.now() + 120000
  )
    return false;
  entry.ready = ready;
  entry.until = Date.now() + TTL_MS;
  return true;
}

export function dynamicVkTrack(id: string) {
  if (!onDemandVkEnabled()) return undefined;
  prune();
  const disabled = (process.env.KYRON_DISABLED_TRACKS ?? '')
    .split(',')
    .map((value) => value.trim());
  return Array.from(entries.values()).find(
    (entry) =>
      String(entry.hit.id) === id &&
      !disabled.includes(String(entry.hit.id)) &&
      !disabled.includes('vk:' + entry.hit.id),
  );
}

export function dynamicVkDocument(documentId: string) {
  if (!onDemandVkEnabled()) return undefined;
  prune();
  return entries.get(documentId);
}

export type DynamicVkPrepareState = 'ready' | 'pending' | 'unknown';

// A search hit is already registered (and queued via dynamicVkPending) when
// discovery returns it. This lookup lets an authenticated user ask for the
// exact document to be prepared first, and lets the picker poll for readiness
// without ever seeing the Telegram documentId.
export function dynamicVkPrepareState(
  id: string,
): DynamicVkPrepareState {
  if (!onDemandVkEnabled()) return 'unknown';
  prune();
  const entry = Array.from(entries.values()).find(
    (item) => String(item.hit.id) === id,
  );
  if (!entry) return 'unknown';
  return entry.ready ? 'ready' : 'pending';
}

export function dynamicVkById(id: string) {
  if (!onDemandVkEnabled()) return undefined;
  prune();
  return Array.from(entries.values()).find(
    (item) => String(item.hit.id) === id,
  );
}

export function dynamicVkByDocumentId(documentId: string) {
  if (!onDemandVkEnabled()) return undefined;
  prune();
  return entries.get(documentId);
}

export function resetDynamicVkForTests() {
  entries.clear();
}

export function restoreDynamic(hit: DynamicVkHit, ready: DynamicVkReady) {
  const grant = rights();
  if (
    !onDemandVkEnabled() ||
    grant?.licenseId !== hit.licenseId ||
    hit.expiresAtMs <= Date.now() + 120000
  )
    return;
  entries.set(hit.documentId, {
    hit: { ...hit, expiresAtMs: Math.min(hit.expiresAtMs, grant.expiresAtMs) },
    ready,
    until: hit.expiresAtMs,
  });
}
