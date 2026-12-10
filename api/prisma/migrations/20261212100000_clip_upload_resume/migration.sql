-- One row per clip upload that is arriving a chunk at a time, saying how far
-- it got. The client names the upload with an id it made up; asking again
-- with the same id is answered with the offset to continue from, so a drop at
-- 90% of a clip on a phone network is a chunk retried, not a clip restarted.
CREATE TABLE "MediaUpload" (
    "id" TEXT NOT NULL,
    "userId" UUID NOT NULL,
    "bytesReceived" INTEGER NOT NULL DEFAULT 0,
    "totalBytes" INTEGER,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "MediaUpload_pkey" PRIMARY KEY ("id")
);

-- The sweep reads by age: rows untouched for a day are gone, bytes and all.
CREATE INDEX "MediaUpload_updatedAt_idx" ON "MediaUpload"("updatedAt");
