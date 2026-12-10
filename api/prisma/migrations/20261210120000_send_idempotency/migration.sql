-- One send, one row. A client retrying a create whose answer it never saw
-- carries a clientRequestId; a repeat of the same pair returns the first post
-- or comment instead of writing a second one. Nullable, so everything sent
-- before this column existed is untouched, and NULLs are never equal in a
-- unique index.
ALTER TABLE "Post" ADD COLUMN "clientRequestId" TEXT;
ALTER TABLE "Comment" ADD COLUMN "clientRequestId" TEXT;

CREATE UNIQUE INDEX "Post_authorId_clientRequestId_key"
    ON "Post"("authorId", "clientRequestId");
CREATE UNIQUE INDEX "Comment_authorId_clientRequestId_key"
    ON "Comment"("authorId", "clientRequestId");
