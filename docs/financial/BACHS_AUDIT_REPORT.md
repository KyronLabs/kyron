# Bachs integration hardening — final audit report

**Audit:** "Kyron — Bachs Integration Hardening and Financial Security
Audit" (14 findings against commit `9e67930`).
**Scope:** branch `kyron-play-test`. **Status: all 14 findings addressed;
findings 1–13 merged and verified; finding 14 (architecture preparation)
merged. Production creator payouts remain disabled.**

Every change below went through its own draft pull request, green CI
(`api / Build and test the API`, `api / Database tests against Postgres`,
`Kyron PR gate`), and a Codex review that came back clean before merge.
Direct pushes to `kyron-play-test` were never used.

## Pull requests and findings

| PR | Finding(s) | Outcome |
| --- | --- | --- |
| [#423](https://github.com/KyronLabs/kyron/pull/423) | 1, 6, 10 | Deployment-level live-key gate (`PAYOUT_BACHS_ALLOW_LIVE`); adult payout age floor (values below 18 disable withdrawals); timeouts/rate limits/idempotency conflicts no longer classified as proof no payout exists |
| [#424](https://github.com/KyronLabs/kyron/pull/424) | 2 | Provider destination verdict (`status`, `is_usable`) persisted; submission refuses any Bachs destination not `is_usable: true`; migration `20261217090000_payout_destination_provider_verification` |
| [#425](https://github.com/KyronLabs/kyron/pull/425) | 3, 4 | Unknown-submission reconciliation by idempotency reference; atomic transfer-reference backfill with conflict rejection; reconciliation poller watches stale `CREATED` attempts (only a still-`CREATED` attempt may transition, so an in-flight submission response cannot collide); operator-confirmed never-submitted release path (admin + AAL2, refuses attempts carrying a transfer reference or a non-`CREATED` status, audited with duplicate detection). Application-level only — no migration |
| [#426](https://github.com/KyronLabs/kyron/pull/426) | 5 | Per-creator `pg_advisory_xact_lock` serializes the auto-approval risk gate with withdrawal creation; auto-approval itself stays off by default |
| [#427](https://github.com/KyronLabs/kyron/pull/427) | 7, 13 | Dashboard-observed limits (max USD 5,000 per payout, USD 5,000 per day) recorded as facts, not API behavior; cross-currency `quote_id` documentation contradiction fixed |
| [#428](https://github.com/KyronLabs/kyron/pull/428) | 8 | Cross-currency quote validation (pair echo, fee-before-rate ceiling, source-cost sizing, one-day quote lifetime) and safe expired-quote re-quotation; approval resets to `UNDER_REVIEW` when the fiat amount changes |
| [#429](https://github.com/KyronLabs/kyron/pull/429) | 9 | ISO 4217 minor-unit table replaces two-decimal assumptions; mixed-precision corridors (USD→UGX) tested |
| [#430](https://github.com/KyronLabs/kyron/pull/430) + [#431](https://github.com/KyronLabs/kyron/pull/431) | 11 | Three-layer destination-creation idempotency (fingerprint reuse, atomic intent claim, provider-listing reclaim with exact account/carrier matching, verdict refresh on reuse, race recovery outside the aborted transaction); migration `20261218090000_payout_recipient_intent` |
| [#432](https://github.com/KyronLabs/kyron/pull/432) | 12 | Submission-time enforcement of provider match, destination-currency match and `PAYOUT_SUPPORTED_COUNTRIES` eligibility, mirrored in the readiness preflight |
| [#433](https://github.com/KyronLabs/kyron/pull/433) | 14 | Bachs Connect architecture prepared from documentation verified 12 December 2026 (`BACHS_CONNECT_ARCHITECTURE.md`); nothing enabled |

## What was implemented (files)

All under `api/` unless noted:

- `src/modules/financial-ledger/creator-withdrawals.service.ts` — live-key
  deployment gate, adult age floor, ambiguous-4xx handling, destination
  verdict persistence and submission gate, advisory
  lock around auto-approval, recipient fingerprint + intent claim +
  listing reclaim, submission-time provider/currency/country gates.
- `src/modules/financial-ledger/payout-bachs.providers.ts` — destination
  listing (`GET /v1/payouts/destinations`, parsed, null-on-failure),
  `mobile_provider` preservation, quote validation hardening, currency
  precision helpers.
- `src/modules/financial-ledger/payout-operations.service.ts` and
  `scheduled-payout-reconciliation.service.ts` — the operator-confirmed
  never-submitted release path and reconciliation adjustments.
- `src/modules/financial-ledger/financial-operations.controller.ts` /
  `financial-operations.dto.ts` — never-submitted release endpoint.
- `prisma/schema.prisma` + the two migrations named above (both additive).
- `docs/financial/BACHS_PAYOUTS.md` — the living runbook: every fix
  documented, dashboard limits recorded, Connect section updated with
  verified facts.
- `docs/financial/BACHS_CONNECT_ARCHITECTURE.md` (new) — Connect
  architecture preparation.
- Test suites: `creator-withdrawals.destinations.spec.ts`,
  `creator-withdrawals.submission.spec.ts`,
  `creator-withdrawals.readiness.spec.ts`,
  `payout-never-submitted.spec.ts`, `payout-bachs.spec.ts`,
  harness updates in `auto-approval` / `eligibility` specs.

Not touched: Google Play Billing, the double-entry ledger's core invariants,
the withdrawal state machine's existing states, the 15% commission, the
Flutter app (no client-visible behavior changed in this audit), historical
records or applied migrations.

## Verification state

- Unit suite: 1,529 passing, 0 failing at the last run (from ~1,507 at
  audit start; the delta is the new regression tests). Database suites run
  in CI against Postgres 16 on every PR.
- `tsc --noEmit`, `eslint`, `nest build`: clean on every PR.
- Every confirmed defect has an explicit regression test, including
  adversarial cases (wrong bank account suffix, wrong carrier, stale-claim
  races, lost fingerprint races, suffix-lifted account numbers).
- Mocked provider responses are labelled as such throughout; **no sandbox
  execution has happened yet** — there are still no sandbox credentials in
  a test environment. The unit suite verifies the documented contract only.

## Deployment implications

- Two additive migrations ship with the normal deploy migration step.
  Each is backward compatible (new nullable columns; a nullable column
  with a unique index — multiple NULLs are permitted; a new table whose
  only foreign key is `ON DELETE SET NULL`); no applied migration was
  rewritten and no historical record was relabeled.
- One new environment variable matters operationally:
  `PAYOUT_BACHS_ALLOW_LIVE` (exactly `true`, only in the environment that
  legitimately holds a live key). A live key anywhere else is treated as no
  key. Missing or partial configuration still fails payout features closed
  without blocking unrelated API startup.
- No Flutter release is required or triggered by this audit.

## Security considerations

- Live/test credential isolation no longer depends on key-prefix routing;
  the deployment gate fails closed.
- Destination recording is idempotent without provider support: the ledger
  can never hold two destinations for the same account details (the
  fingerprint is unique, creator-checked), and a stale claim reclaims the
  provider destination from the documented listing before creating one.
  Residual risk, recorded rather than eliminated: if the provider accepted
  a creation and the request crashed, and the retry's listing lookup is
  unavailable (network failure, non-2xx, malformed answer), the fallback is
  a fresh creation — duplicate ledger destinations remain impossible, but
  an orphaned or duplicated *provider-side* destination can still result in
  that narrow window. The provider reference unique constraint prevents a
  second ledger attachment; it cannot identify two provider destinations
  with different provider references. Existing reconciliation covers payout
  transfers, not destination inventory: neither
  `ScheduledPayoutReconciliationService` nor `PayoutReconciliationService`
  lists provider destinations. Detecting the orphan therefore requires a
  manual provider-inventory comparison (or a future reconciliation
  extension); it is not an existing automated safeguard.
- Submission re-validates provider, currency and country against current
  policy inside the locked transaction; an approval is never a licence to
  skip a gate.
- Connect design (planned, unimplemented) carries forward the documented
  `X-Account-Id` hazard and the rules that mitigate it.

## Financial risks and provider limitations (unchanged, stated honestly)

- No sandbox payout has been executed; the whole integration is verified
  against documentation and tests, not against Bachs' live behavior.
- Bachs documents no reversal event or reversed payout status; reversals
  remain operator-recorded from off-provider evidence.
- The treasury funding mechanism (Google Play settlement → Bachs balance)
  is still unconfirmed by Bachs. The treasury overview distinguishes
  liabilities, reservations and available funds but cannot verify provider
  cash.
- Account limits (USD 5,000 per payout / per day, dashboard-observed) are
  documented but not API-enforced by Kyron; exceeding them depends on the
  provider's refusal, which the UNKNOWN/failed paths already handle.

## Outstanding external blockers (all outside engineering)

1. **Business registration** (Spidroid Limited → KyronLabs Limited) —
   required for live-mode Connect (`403 CONNECT_NEEDS_A_BUSINESS` until
   then) and for Bachs' creator eligibility system. Owner action.
2. **Bachs' unanswered compliance questions** — creator monetisation
   eligibility, externally funded treasury, corridors beyond the verified
   GHS one, pricing and transaction limits.
3. **Sandbox credentials** in a test environment, then sandbox execution of
   the runbook (`BACHS_SANDBOX_RUNBOOK.md`).
4. **Live credentials and webhook endpoint** for production, owner-placed.
5. **Adequate treasury funding** once the mechanism is confirmed.
6. **Explicit owner approval for live money movement** — the final §22
   activation gate.

## Next steps for engineering

1. Place sandbox credentials and execute the sandbox runbook end to end
   (destination recording, quote, submission, webhook, reconciliation).
2. Resolve the `payout_destination.approved` / `.rejected` webhook
   `data` shape in sandbox so destination review events can replace
   re-recording as the verdict path.
3. After the business upgrade: verify `GET /v1/accounts/me` shows the
   `connect` capability, then build the Connect flow per
   `BACHS_CONNECT_ARCHITECTURE.md` behind its default-off flag.
