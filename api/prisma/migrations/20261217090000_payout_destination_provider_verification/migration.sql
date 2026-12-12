-- Payout destinations carry the provider's own verification verdict. Bachs
-- answers destination creation with a review status (`pending_review`) and
-- `is_usable: false` until it clears the account, and refuses payouts to
-- destinations it has not cleared. Both facts were previously discarded, so
-- an unverified destination was eligible for creator withdrawals. Nullable:
-- rows recorded before this migration and non-Bachs providers have no
-- provider verdict.

ALTER TABLE "PayoutDestination"
  ADD COLUMN "providerStatus" VARCHAR(40),
  ADD COLUMN "providerUsable" BOOLEAN,
  ADD COLUMN "providerVerifiedAt" TIMESTAMPTZ;
