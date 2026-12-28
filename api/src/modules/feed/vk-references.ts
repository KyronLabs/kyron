import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import { restoreReceipt } from './vk-music';
import { DynamicVkHit, DynamicVkReady, restoreDynamic } from './vk-on-demand';

type Receipt = { hit: DynamicVkHit; ready: DynamicVkReady; dynamic: boolean };
export async function remember(db: PrismaService, host: string, row: Receipt) {
  const { id, documentId } = row.hit;
  const result =
    await db.$executeRaw`INSERT INTO "KyronVkReference" (host,track,document,receipt)
 VALUES (${host},${id},${documentId},${JSON.stringify(row)}::jsonb)
 ON CONFLICT(host,track) DO UPDATE SET receipt=EXCLUDED.receipt
 WHERE "KyronVkReference".document=EXCLUDED.document AND "KyronVkReference".receipt->'ready'=EXCLUDED.receipt->'ready'`;
  if (result !== 1) throw new Error('Immutable track mismatch');
}
export async function restore(db: PrismaService, host: string) {
  const rows = await db.$queryRaw<
    { receipt: Receipt }[]
  >`SELECT receipt FROM "KyronVkReference" WHERE host=${host}`;
  for (const {
    receipt: { hit, ready, dynamic },
  } of rows) {
    if (dynamic) restoreDynamic(hit, ready);
    else restoreReceipt(hit.id, hit.documentId, ready.sha256, ready.bytes);
  }
  return rows.length;
}
