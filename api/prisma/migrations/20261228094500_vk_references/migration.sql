CREATE TABLE "KyronVkReference" (
  host text NOT NULL,
  track integer NOT NULL,
  document text NOT NULL,
  receipt jsonb NOT NULL,
  PRIMARY KEY(host, track),
  UNIQUE(host, document)
);
ALTER TABLE "KyronVkReference" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "KyronVkReference" FROM PUBLIC;
