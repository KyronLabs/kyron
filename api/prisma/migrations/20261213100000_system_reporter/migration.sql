-- Reports can now be filed by the machine rather than by a person: the
-- automated hash match opens its urgent case in the same queue, with no
-- reporter. Nulls keep the one-report-per-person-per-thing unique index
-- from ever colliding, because Postgres counts them as distinct.
ALTER TABLE "Report" ALTER COLUMN "reporterId" DROP NOT NULL;
