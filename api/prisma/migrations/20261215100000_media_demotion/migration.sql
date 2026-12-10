-- Demotion, not deletion, for what the classifier flags below the hold
-- line: the post stays up and loses reach, and no case waits on a person.
-- See EnforcementService.autoDemote and docs/MODERATION_AUTOMATION.md.
ALTER TABLE "Post"
  ADD COLUMN "demotedAt" TIMESTAMPTZ;
