-- One send, one row, as the send_idempotency migration is for posts and
-- comments. A client retrying a send whose answer it never saw carries a
-- clientRequestId; a repeat of the same pair returns the first message
-- instead of writing a second one. Nullable, so everything sent before this
-- column existed is untouched, and NULLs are never equal in a unique index.
ALTER TABLE "Message" ADD COLUMN "clientRequestId" TEXT;

CREATE UNIQUE INDEX "Message_senderId_clientRequestId_key"
    ON "Message"("senderId", "clientRequestId");
