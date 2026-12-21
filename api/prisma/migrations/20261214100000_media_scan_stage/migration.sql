-- The scan stage: a queue of posts and comments the classifiers still owe a
-- look, and the hold a not-confident-enough verdict puts on what it scanned.
-- Held is not removed: the author can still find their own post, and a
-- person's decision -- dismissed or acted on -- lifts the hold either way.
ALTER TABLE "Post" ADD COLUMN "heldAt" TIMESTAMPTZ;
ALTER TABLE "Comment" ADD COLUMN "heldAt" TIMESTAMPTZ;

CREATE TABLE "MediaScanJob" (
    "id" UUID NOT NULL,
    "target" "ReportTarget" NOT NULL,
    "targetId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "status" "MediaJobStatus" NOT NULL DEFAULT 'PENDING',
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "lastError" TEXT,
    "claimedAt" TIMESTAMPTZ,
    "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "MediaScanJob_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "MediaScanJob_target_targetId_key" ON "MediaScanJob"("target", "targetId");
CREATE INDEX "MediaScanJob_status_createdAt_idx" ON "MediaScanJob"("status", "createdAt");
