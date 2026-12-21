ALTER TABLE "CreatorWithdrawal" ADD COLUMN "autoApprovedAt" TIMESTAMPTZ;
ALTER TABLE "CreatorWithdrawal" ADD COLUMN "riskCodes" VARCHAR(200);
