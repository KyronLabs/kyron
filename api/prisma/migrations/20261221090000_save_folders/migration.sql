CREATE TABLE "SaveFolder" (
  "id" UUID PRIMARY KEY,
  "userId" UUID NOT NULL REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  "name" VARCHAR(48) NOT NULL,
  UNIQUE ("userId", "name")
);
ALTER TABLE "PostSave" ADD COLUMN "folderId" UUID REFERENCES "SaveFolder"("id") ON DELETE SET NULL ON UPDATE CASCADE;
CREATE INDEX "PostSave_folderId_createdAt_idx" ON "PostSave" ("folderId", "createdAt" DESC);
ALTER TABLE "SaveFolder" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE "SaveFolder" FROM anon, authenticated;
