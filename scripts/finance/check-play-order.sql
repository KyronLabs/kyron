-- Run against the test API database after a license tester buys a pack and
-- retries verification. Pass the Play order reference as psql variable order_id.
-- Example: psql -X -v order_id=GPA-example -f scripts/finance/check-play-order.sql
-- A nonzero exit indicates incomplete or inconsistent evidence. Do not use for refunds.
\set ON_ERROR_STOP on
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY;
WITH purchases AS (
  SELECT id, "userId", "coinEntryKey", "coinAmount", status
  FROM "GooglePlayPurchase" WHERE "orderId" = :'order_id'
), evidence AS (
  SELECT p."coinAmount", p.status,
    (SELECT count(*) FROM "CoinEntry" c WHERE c.key = p."coinEntryKey"
       AND c."userId" = p."userId" AND c.kind = 'PURCHASE_GRANT'
       AND c.amount = p."coinAmount") AS grants,
    (SELECT count(*) FROM "FinancialSourceRecord" s WHERE s."sourceId" = p.id::text
       AND s."sourceType" = 'GOOGLE_PLAY_PURCHASE'
       AND s."eventType" = 'GOOGLE_PLAY_COIN_PURCHASE_VERIFIED'
       AND s."beneficiaryId" = p."userId" AND s.amount = p."coinAmount"
       AND s."unitCode" = 'KCOIN') AS snapshots,
    (SELECT count(*) FROM "LedgerTransaction" t WHERE t."sourceId" = p.id::text
       AND t."sourceType" = 'GOOGLE_PLAY_PURCHASE'
       AND t."eventType" = 'GOOGLE_PLAY_COIN_PURCHASE' AND t."currencyCode" = 'KCOIN') AS journals,
    (SELECT sum(l.amount) FROM "LedgerPosting" l
       JOIN "LedgerTransaction" t ON t.id = l."transactionId"
       JOIN "LedgerAccount" a ON a.id = l."accountId"
       WHERE t."sourceId" = p.id::text AND t."sourceType" = 'GOOGLE_PLAY_PURCHASE'
         AND t."eventType" = 'GOOGLE_PLAY_COIN_PURCHASE' AND t."currencyCode" = 'KCOIN'
         AND l.side = 'CREDIT' AND a."ownerId" = p."userId"
         AND a."accountKey" = 'USER:' || p."userId"::text || ':KCOIN:PURCHASED') AS wallet_credit
  FROM purchases p
)
SELECT count(*) = 1 AND coalesce(bool_and(status = 'CONSUMED' AND grants = 1
  AND snapshots = 1 AND journals = 1 AND coalesce(wallet_credit, 0) = "coinAmount"
  AND "coinAmount" > 0), false) AS verified FROM evidence
\gset
COMMIT;
\if :verified
\echo PASS - one consumed purchase, grant, source record and matching wallet credit
\else
\echo FAIL - missing, incomplete, duplicate or inconsistent purchase evidence
DO $$ BEGIN RAISE EXCEPTION 'Purchase acceptance check failed'; END $$;
\endif
