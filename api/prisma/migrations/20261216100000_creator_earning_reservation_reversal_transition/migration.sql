-- Payout reversals need one compensating reservation transition. When an
-- operator records that funds for a paid payout returned to the treasury
-- (CREATOR_PAYOUT_REVERSED), the reservation the payout settled is released
-- so the creator's coins become withdrawable again. Every other finalization
-- guarantee from 20261122230000 is preserved: identity columns stay
-- immutable, RELEASED remains terminal, and a release keeps the original
-- settlement timestamp as the reservation's issuance evidence.

CREATE OR REPLACE FUNCTION "kyron_protect_creator_earning_reservation"()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Creator earning reservations cannot be deleted'
      USING ERRCODE = '55000';
  END IF;
  IF NEW."id" IS DISTINCT FROM OLD."id"
     OR NEW."creatorId" IS DISTINCT FROM OLD."creatorId"
     OR NEW."idempotencyKey" IS DISTINCT FROM OLD."idempotencyKey"
     OR NEW."amount" IS DISTINCT FROM OLD."amount"
     OR NEW."expiresAt" IS DISTINCT FROM OLD."expiresAt"
     OR NEW."createdAt" IS DISTINCT FROM OLD."createdAt" THEN
    RAISE EXCEPTION 'A creator earning reservation may only be finalized once'
      USING ERRCODE = '55000';
  END IF;
  IF OLD."status" = 'ACTIVE' THEN
    IF NEW."status" NOT IN ('RELEASED', 'SETTLED')
       OR NEW."finalizedAt" IS NULL THEN
      RAISE EXCEPTION 'A creator earning reservation may only be finalized once'
        USING ERRCODE = '55000';
    END IF;
  ELSIF OLD."status" = 'SETTLED' THEN
    IF NEW."status" <> 'RELEASED'
       OR NEW."finalizedAt" IS DISTINCT FROM OLD."finalizedAt" THEN
      RAISE EXCEPTION 'A creator earning reservation may only be finalized once'
        USING ERRCODE = '55000';
    END IF;
  ELSE
    RAISE EXCEPTION 'A creator earning reservation may only be finalized once'
      USING ERRCODE = '55000';
  END IF;
  RETURN NEW;
END;
$$;

-- CREATE OR REPLACE keeps the function's existing privileges and settings;
-- restate them so this migration is self-contained regardless of order.
ALTER FUNCTION public."kyron_protect_creator_earning_reservation"() SET search_path = pg_catalog, public, pg_temp;
REVOKE EXECUTE ON FUNCTION public."kyron_protect_creator_earning_reservation"() FROM PUBLIC, anon, authenticated;
