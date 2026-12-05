// Run in a child process so recovery switches never affect HTTP requests.
const assert = require('node:assert/strict');
const { createHash } = require('node:crypto');
const { PrismaClient } = require('@prisma/client');
const { LedgerService } = require('../dist/src/modules/financial-ledger/ledger.service');
const { GooglePlayDeveloperApiProvider } = require('../dist/src/modules/google-play/google-play-developer-api.provider');
const { GooglePlayPurchasesService } = require('../dist/src/modules/google-play/google-play-purchases.service');
const { GooglePlayReconciliationService } = require('../dist/src/modules/google-play/google-play-reconciliation.service');
const { decryptPurchaseToken, encryptionKey, tokenHash } = require('../dist/src/modules/google-play/google-play-token');

const db = new PrismaClient();
let stage = 'scope';
async function run() {
  const env = process.env;
  assert.equal(env.RENDER_SERVICE_NAME, 'kyron-play-test-api');
  assert.equal(env.RENDER_GIT_BRANCH, 'kyron-play-test');
  const url = new URL(env.DATABASE_URL);
  const project = 'pefbjatktmznwajqehtm';
  assert(url.hostname === 'db.' + project + '.supabase.co' ||
    (url.hostname.endsWith('.pooler.supabase.com') && url.username === 'postgres.' + project));
  const [mode, id] = env.PLAY_TEST_RECEIPT_CHECK.split(':');
  assert(['retry', 'refund'].includes(mode) && id && env.GOOGLE_PLAY_TEST_USER_ID);
  const packageName = 'so.kyron.app';
  assert.equal(env.GOOGLE_PLAY_PACKAGE_NAME, packageName);
  const local = await db.googlePlayPurchase.findUniqueOrThrow({ where: { id } });
  const { userId, orderId, productId, purchaseTokenHash } = local;
  assert.equal(userId, env.GOOGLE_PLAY_TEST_USER_ID);
  assert.equal(productId, 'coins_100');
  assert.equal(local.coinAmount, 100);
  assert.equal(local.quantity, 1);
  const token = decryptPurchaseToken(local.encryptedToken, encryptionKey());
  assert.equal(tokenHash(token), purchaseTokenHash);
  const google = new GooglePlayDeveloperApiProvider();
  const ledger = new LedgerService(db);
  stage = 'google-test-card';
  const purchase = await google.getProductPurchase(token);
  assert.equal(purchase.orderId, orderId);
  assert.equal(purchase.testPurchaseContext?.fopType, 'TEST');
  if (mode === 'retry') {
    stage = 'receipt-retry';
    assert.equal(local.status, 'CONSUMED');
    const service = new GooglePlayPurchasesService(db, ledger, google);
    const result = await service.verify(userId, productId, token);
    assert(result.duplicate && result.consumed && result.purchaseId === id);
    console.log('PLAY_RECEIPT_CHECK duplicate consumed');
    return;
  }

  stage = 'google-refund';
  const order = await google.getOrder(orderId);
  assert.equal(order.state, 'REFUNDED');
  assert.equal(order.orderId, orderId);
  assert.equal(order.purchaseToken, token);
  // Record a manual Orders API observation. Reconciliation independently
  // re-fetches Google evidence before any wallet posting.
  const metadata = { packageName, orderId, receiptSource: 'TEST_ORDERS_API', state: order.state };
  const payloadHash = createHash('sha256').update(JSON.stringify(metadata)).digest('hex');
  const messageId = 'test-order-refund:' + id;
  stage = 'receipt';
  const receipt = await db.googlePlayNotification.upsert({
    where: { messageId },
    update: {},
    create: { messageId, eventType: 'ONE_TIME_FULL_VOID', purchaseTokenHash,
      payload: { ...metadata, payloadHash } },
  });
  env.GOOGLE_PLAY_RECONCILIATION_ENABLED = 'true';
  env.GOOGLE_PLAY_REFUND_RECOVERY_ENABLED = 'true';
  const service = new GooglePlayReconciliationService(db, google, ledger);
  stage = 'reconciliation';
  const evidence = await service.reconcile(receipt.id, userId);
  if (evidence.status === 'PENDING') {
    console.log('PLAY_RECEIPT_CHECK pending', evidence.reason);
    return;
  }
  assert(['EVIDENCE_RETAINED', 'DUPLICATE'].includes(evidence.status));
  stage = 'recovery';
  const entries = await db.coinEntry.findMany({ where: { userId } });
  assert(entries.length === 1 && entries[0].key === local.coinEntryKey && entries[0].amount === 100);
  const first = await service.recoverVerifiedRefund(id, userId, id);
  const replay = await service.recoverVerifiedRefund(id, userId, id);
  assert(first.recoveryId && first.recoveryId === replay.recoveryId);
  console.log('PLAY_RECEIPT_CHECK recovery replay matched');
}

run().catch(() => console.error('PLAY_RECEIPT_CHECK failed', stage))
  .finally(() => db.$disconnect());
