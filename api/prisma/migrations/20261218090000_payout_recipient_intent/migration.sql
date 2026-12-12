-- Recipient creation is an external side effect with no provider-side
-- idempotency: Bachs documents no Idempotency-Key for destination creation,
-- so a retry or a crash between creating the provider destination and
-- persisting it could orphan or duplicate a provider destination.
--
-- `PayoutDestination.recipientFingerprint` stores a deterministic hash of the
-- exact account details, so re-submitting identical details reuses the
-- already-recorded destination instead of creating another one.
--
-- `PayoutRecipientIntent` is persisted before the external call: a retry that
-- finds a stale claim tries to reclaim the destination from the documented
-- destination list before creating a new one. Nullable columns: a pending
-- intent has neither a claim time nor a recorded destination yet.

ALTER TABLE "PayoutDestination"
  ADD COLUMN "recipientFingerprint" VARCHAR(64);

CREATE UNIQUE INDEX "PayoutDestination_recipientFingerprint_key"
  ON "PayoutDestination"("recipientFingerprint");

CREATE TABLE "PayoutRecipientIntent" (
  "id" UUID NOT NULL,
  "creatorId" UUID NOT NULL,
  "providerCode" VARCHAR(40) NOT NULL,
  "fingerprint" VARCHAR(64) NOT NULL,
  "claimedAt" TIMESTAMPTZ,
  "destinationId" UUID,
  "recordedAt" TIMESTAMPTZ,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL,

  CONSTRAINT "PayoutRecipientIntent_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "PayoutRecipientIntent_fingerprint_key"
  ON "PayoutRecipientIntent"("fingerprint");

CREATE INDEX "PayoutRecipientIntent_creatorId_providerCode_idx"
  ON "PayoutRecipientIntent"("creatorId", "providerCode");

ALTER TABLE "PayoutRecipientIntent"
  ADD CONSTRAINT "PayoutRecipientIntent_destinationId_fkey"
  FOREIGN KEY ("destinationId") REFERENCES "PayoutDestination"("id")
  ON DELETE SET NULL ON UPDATE CASCADE;
