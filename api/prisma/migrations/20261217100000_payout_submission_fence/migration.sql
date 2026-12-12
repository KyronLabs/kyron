-- Recovering a CREATED payout attempt as "never submitted" releases the
-- creator's earnings reservation. That release is only safe once no
-- submission worker can still send the payout to the provider: a paused or
-- delayed worker reaches the provider after the attempt was created, before
-- any transfer reference exists. The fence is the operator's declaration
-- that no submission for this withdrawal may go out; submission refuses a
-- fenced withdrawal and the never-submitted recovery requires the fence.

ALTER TABLE "CreatorWithdrawal"
  ADD COLUMN "submissionFencedAt" TIMESTAMPTZ;
