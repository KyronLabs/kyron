-- Creator self-service payout destinations ride the provider's Connect
-- marketplace setup: Kyron opens one connected account per creator, and the
-- creator gives their bank or mobile money details on the provider's own
-- hosted page. Kyron stores only the account reference; the verdict comes
-- back as a provider event whose envelope names the account.
--
-- `CreatorConnectedAccount` holds that reference with its fixed
-- responsibilities snapshot. `PayoutDestination.connectedAccountId` binds a
-- destination captured through the hosted flow to the account it belongs
-- to; staff-captured platform-balance destinations keep it null.
-- `PayoutProviderEvent` gains the envelope's account and destination
-- references so a verdict event can be correlated and reprocessed without
-- the raw payload.

CREATE TYPE "CreatorConnectedAccountStatus" AS ENUM (
  'PENDING',
  'ACTIVE',
  'REJECTED',
  'CLOSED'
);

CREATE TABLE "CreatorConnectedAccount" (
  "id" UUID NOT NULL,
  "creatorId" UUID NOT NULL,
  "providerCode" VARCHAR(40) NOT NULL,
  "providerAccountRef" VARCHAR(255) NOT NULL,
  "countryCode" CHAR(2) NOT NULL,
  "status" "CreatorConnectedAccountStatus" NOT NULL DEFAULT 'PENDING',
  "dashboardMode" VARCHAR(20) NOT NULL,
  "lossesCollector" VARCHAR(20) NOT NULL,
  "capabilitiesSnapshot" JSONB,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL,

  CONSTRAINT "CreatorConnectedAccount_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "CreatorConnectedAccount_providerCode_providerAccountRef_key"
  ON "CreatorConnectedAccount"("providerCode", "providerAccountRef");

CREATE UNIQUE INDEX "CreatorConnectedAccount_creatorId_providerCode_key"
  ON "CreatorConnectedAccount"("creatorId", "providerCode");

CREATE INDEX "CreatorConnectedAccount_status_createdAt_idx"
  ON "CreatorConnectedAccount"("status", "createdAt");

ALTER TABLE "PayoutDestination"
  ADD COLUMN "connectedAccountId" UUID;

CREATE INDEX "PayoutDestination_connectedAccountId_idx"
  ON "PayoutDestination"("connectedAccountId");

ALTER TABLE "PayoutDestination"
  ADD CONSTRAINT "PayoutDestination_connectedAccountId_fkey"
  FOREIGN KEY ("connectedAccountId") REFERENCES "CreatorConnectedAccount"("id")
  ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "PayoutProviderEvent"
  ADD COLUMN "providerAccountRef" VARCHAR(255),
  ADD COLUMN "providerDestinationRef" VARCHAR(255);

CREATE INDEX "PayoutProviderEvent_providerCode_providerDestinationRef_idx"
  ON "PayoutProviderEvent"("providerCode", "providerDestinationRef");
