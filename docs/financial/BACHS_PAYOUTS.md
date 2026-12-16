# Bachs creator payouts

**Status:** Provider integration implemented; production payouts disabled pending activation gates
**Provider:** Bachs (`bachs.io`) — sole external payout provider
**Baseline:** 11 December 2026

This document records what the Bachs payout integration is built on, what is
verified against official documentation, and what remains blocked before any
live money movement. It extends `docs/financial/README.md` and does not change
any financial invariant there: Kyron's internal ledger stays the authoritative
record of every obligation, Google Play Billing stays the only coin-purchase
channel, and Bachs only ever executes payouts of already-reserved creator
earnings.

## Why Paystack is gone

Paystack rejected KyronLabs' business account under its Acceptable Use Policy
and declined creator disbursements even when used solely for payouts funded by
Google Play revenue. The decision is final for this roadmap. The Paystack
provider adapters (`payout-paystack.providers.ts` and its spec, previously on
`kyron-play-test`) were removed entirely: no fallback, no dormant integration,
no fake provider. `PAYOUT_PROVIDER_MODE` no longer accepts `paystack`, and no
Paystack credential is read anywhere. Sandbox mode remains available for test
environments. No historical financial records referenced Paystack in the
database, so no audit evidence was affected.

## Bachs account limits (dashboard-observed, not API-enforced)

KyronLabs currently holds an approved **individual** Bachs account with
standard payouts active. Bachs Connect requires a registered business, so
connected-account work stays at the architecture-preparation stage until the
planned business registration (Spidroid Limited parent, KyronLabs Limited
operating subsidiary) completes.

The Bachs dashboard currently shows, for this account:

- Maximum per payout: **USD 5,000**.
- Maximum daily payouts: **USD 5,000**.

These are dashboard figures observed in December 2026. Bachs documents no API
that exposes or enforces them on Kyron's behalf, so nothing in the code treats
them as provider-authoritative. Two operational consequences:

- No queued payout may exceed the per-payout cap, and treasury planning must
  respect the daily cap when scheduling multiple payouts — a batch that would
  clear the daily cap must spill to the next day rather than being submitted
  and refused.
- If Bachs refuses a live payout citing these limits, that refusal arrives as
  a provider-side failure on the payout object, not as an ambiguous outcome:
  the payout exists on Bachs and follows the normal failure handling. No code
  path may pre-classify limit refusals, because the exact refusal shape is not
  documented; it must be observed in the sandbox or verified live before any
  special handling is added.

Reconciling these caps with treasury readiness (outstanding creator
liabilities versus available provider cash, source-side costs and fees) is a
treasury-controls obligation on the not-yet-done list below; no balance API
is invented to automate it.

## Verified Bachs API surface

Every claim below was checked against the official documentation at
`docs.bachs.io` (API reference OpenAPI, webhook guides, authentication guide)
on 11 December 2026. Nothing is invented.

### Environments and authentication

|            | Sandbox                        | Production             |
| ---------- | ------------------------------ | ---------------------- |
| Key prefix | `sk_sandbox_`                  | `sk_live_`             |
| Base URL   | `https://sandbox-api.bachs.io` | `https://api.bachs.io` |

- Requests carry `Authorization: Bearer <secret key>`.
- Payout routes need the `payouts:read` and `payouts:write` scopes.
- The environment is derived from the key prefix, never a separate switch, so
  a sandbox key cannot reach production and a live key cannot reach the
  sandbox. The two environments share nothing: not balances, not destinations,
  not webhook endpoints.
- Money is always a decimal string at the currency's precision (for example
  `"29.00"`), never minor units. Kyron stores integer minor units and converts
  exactly at the adapter boundary; no floating point is involved. The
  precision comes from an explicit ISO 4217 minor-unit table covering every
  fiat payout currency Bachs documents (`NGN, GHS, KES, TZS, UGX, GBP, USD,
  CAD, EUR, RWF, MWK, ZMW, XAF, XOF`) — several of which (UGX, RWF, XAF, XOF)
  have no minor unit at all — and an unknown currency is refused rather than
  assumed two-decimal. Kyron has opened only the GHS corridor; the table
  exists so a future corridor cannot silently misprice.

### Payouts

- `POST /v1/payouts` with `destination` (a registered, usable `pd_...` id),
  exactly one of `amount` (decimal string, same-currency payouts) or
  `quote_id` (cross-currency payouts — the quote fixes both sides), and
  `reference` (unique per account; letters, digits, `.`, `-` and `_` only).
  Optional `Idempotency-Key` header: the same key with the same body returns
  the cached response instead of sending a second payout; the same key with a
  different body returns `409 IDEMPOTENCY_CONFLICT`. Kyron always sends the
  payout attempt's idempotency key as the `Idempotency-Key`, and a
  Bachs-safe translation of it (`payout:<uuid>` becomes `payout-<uuid>`,
  inverted again when the webhook echoes the reference) as the `reference`.
- **Funding currency.** Bachs funds Nigerian bank payouts from an NGN
  balance; every international bank and mobile money route — the GHS corridor
  included — is funded from the USD balance. A GHS payout is therefore always
  cross-currency: Kyron's FX quote provider prices it with a Bachs payout
  quote (`POST /v1/payouts/quotes`, USD→GHS) at request time and stores the
  `quote_id`, the exchange rate and the quote expiry on the immutable FX
  quote row; submission passes `quote_id` instead of `amount`. The quote's
  `to_amount` is what the creator actually receives and what reconciliation
  compares against. Per the `PayoutQuoteResponse` schema, `to_amount` is
  **net of the withdrawal fee**: Bachs deducts the fee from the quoted
  `from_amount` before applying the exchange rate, so `to_amount` is not a
  gross conversion. Because the fee is invisible until a real quote returns,
  Kyron sizes the source amount from the probe rate, re-quotes while the
  quote's own `to_amount` falls short of the policy target (at most three
  re-quotes, each adding the shortfall at the quoted rate plus one cent), and
  fails the withdrawal request closed if no quote delivers the target — so
  the creator is never silently shorted and no coins are reserved for an
  under-delivering corridor. Over-delivery is bounded at roughly the fee plus
  one cent of source.
- The payout fee is charged on top: the balance must cover `total_debited`,
  not just `amount`.
- The payout object: `id` (`pay_...`), `status` `pending` → `processing` →
  terminal `completed` or `failed`, `amount`, `currency`, `source_currency`,
  `fee`, `total_debited`, `destination`, `reference`, `failure_reason`,
  `created_at`, `completed_at`.
- `GET /v1/payouts/{withdrawal_id}` retrieves a payout by id (reconciliation
  path), and `GET /v1/payouts` lists payouts.
- `POST /v1/payouts/quotes` locks an exchange rate for a cross-currency payout
  and returns a `quote_id`.

### Payout destinations

- `POST /v1/payouts/destinations` creates a destination of type
  `bank_account`, `mobile_money` or `crypto_wallet`. Bank destinations take
  `name`, `currency`, `account_number` and `bank_code`. Mobile money
  destinations take `phone_number` (with the country code, e.g.
  `233240000000` for Ghana) and `mobile_provider` — for Ghana, exactly `MTN`,
  `VODAFONE` or `AIRTEL`, as listed by
  `GET /v1/payouts/mobile-money-providers`. Kyron translates the recorded
  carrier codes (MTN, VOD, ATL) and lifts local wallet numbers to dial-code
  form. Returns `id` (`pd_...`), `status` (initially `pending_review`),
  `is_usable: false` until Bachs clears it, plus the verified account holder
  details.
- Kyron never stores raw account numbers or phone numbers: only the provider
  reference and the last four digits, exactly as the existing
  `PayoutDestination` model requires.
- A payout to mobile money or to a bank outside Nigeria requires the account
  holder's name, email and address on file, or Bachs refuses with
  `400 PAYOUT_RECIPIENT_INCOMPLETE`.
- `GET /v1/payouts/destinations?limit=&offset=` lists registered destinations
  (`{destinations: [...], total, limit, offset}`), including their `id`,
  `type`, `currency`, `status`, `is_usable` and account details. Kyron uses
  it for stale-claim reclaim (below) and for independent destination status
  verification.

#### Destination-creation idempotency (finding 11)

Bachs documents **no** `Idempotency-Key` header for
`POST /v1/payouts/destinations`, so a retried or crashed recording could
orphan or duplicate a provider destination. The dedupe is therefore
Kyron-side, in three layers:

1. **Fingerprint reuse.** The exact account details hash (SHA-256,
   `kyron-payout-recipient:v1`, over provider, kind, currency, country,
   digits-only account number, carrier/bank code and lowercased name) into
   `PayoutDestination.recipientFingerprint` (unique). Re-submitting
   identical details returns the already-recorded destination — same creator
   — or a 409 if they belong to another creator. No second recipient
   creation; the reuse path does consult the destination listing once to
   refresh a stale review verdict, since re-recording is the only documented
   way a destination's `is_usable` state changes.
2. **Intent claim.** Before the external call, a `PayoutRecipientIntent` row
   is created with a `claimedAt` stamp, acquired with a conditional update
   (`claimedAt` + `recordedAt` must still hold their observed values), so two
   retries that both saw the same stale claim cannot both win; a fresh claim
   (under 5 minutes old, unrecorded) makes a concurrent duplicate request
   fail with 409 instead of calling the provider twice, and losing the
   intent's own fingerprint race is a 409 too. A stale claim — its request
   died after the provider may have accepted — reclaims instead: the
   provider's `GET /v1/payouts/destinations` listing is searched for an
   exact type, currency, carrier (mobile money) or bank (bank accounts) and
   account match. Bank accounts must match digit for digit; wallets may
   cross-compare only the two recognized Ghanaian shapes (local `0244…` and
   dial-code `233244…`). A listed wallet without its carrier name never
   matches. No listing (provider down, malformed answer) falls back to a
   fresh creation, which is safe because the fingerprint layer still
   deduplicates the ledger side and the provider reference layer catches
   exact-reference repeats.
3. **Race-safe finalize.** The destination row and the intent's
   `recordedAt`/`destinationId` are written in one transaction. Losing a
   concurrent fingerprint insert (P2002) aborts that transaction, so the
   winner is read on a fresh connection outside it and returned instead of
   failing the request.

Providers without a listing capability (the base class default) keep the old
create-once behavior and are covered by layers 1 and 3.

### Webhooks

- A webhook endpoint is created in the dashboard or with `POST
/v1/webhooks/endpoints` (scope `webhooks:write`); it returns the endpoint's
  signing secret **once** (`whsec_...`). The signing secret is not the API
  key, is per endpoint, and is rotatable.
- Deliveries carry `X-Bachs-Signature-V2: t=<unix timestamp>,v1=<hmac>` (one
  `v1` entry per currently valid signing secret, so rotations produce several).
- The signature is HMAC-SHA256 keyed by the endpoint's signing secret over
  `<timestamp>.<exact raw request bytes>`. Verification must read the raw body
  before JSON parsing.
- The documented freshness window is 300 seconds; verification accepts any
  `v1` entry that matches.
- Event ids are `evt_...` and are the deduplication key. Withdrawal events:
  `payout.created`, `payout.paid`, `payout.failed`, plus
  `payout_destination.approved`, `payout_destination.rejected` and
  `balance_alert.triggered`. The `payout.paid` / `payout.failed` `data`
  carries `withdrawal_id`, `reference`, `status`, `amount` (decimal string),
  `currency` (source currency) and, for conversions, `from_currency`,
  `to_currency`, `exchange_rate`, `to_amount`, `withdrawal_fee`,
  `net_from_amount`.
- Unknown event types are stored and left pending for reconciliation rather
  than guessed at.

### Connect (sub accounts)

- Connect gives each creator their own Bachs account with its own balance;
  `X-Account-Id` on any API-key call acts as that account — and a misspelled
  header is **not an error**: the call runs as the platform, which for a
  payout would silently debit Kyron's own balance. Any account-scoped
  integration must validate the response's identity fields before
  persisting anything.
- Kyron's model is the documented **Marketplace** setup: the platform takes
  the payment (Google Play, outside Bachs) and pays its sellers. A user who
  only receives money from the platform gives only what a bank asks for.
- `POST /v1/accounts` (scope `connected_accounts:write`) opens a connected
  account; account links hand creators a hosted `payout_destination` onboarding
  flow (they expire within minutes; `refresh_url` mints a fresh one; the
  verdict arrives as `payout_destination.approved`, never via the return
  URL); capabilities gate what an account can do, including `payouts` and
  international payouts.
- Verified 12 December 2026 (docs.bachs.io/connect/become-a-platform): any
  **registered business** can create connected accounts with nothing to
  apply for; sandbox allows every account; live mode refuses an individual
  account with `403 CONNECT_NEEDS_A_BUSINESS`, and the upgrade happens in
  the dashboard (immediate, one-way). `GET /v1/accounts/me` listing
  `connect` in `enabled_capabilities` is the check an integration makes.
- The old Connect API stops on 17 December 2026; the new API above is the only
  supported one.
- The full integration design — data model, payout-flow changes, Connect
  security rules, feature flags and the explicit list of what is **not**
  claimed — is in `BACHS_CONNECT_ARCHITECTURE.md` (architecture preparation
  only; nothing is implemented or enabled).

## What is implemented

- `api/src/modules/financial-ledger/payout-bachs.providers.ts` and
  `creator-connect.service.ts` — the Connect capture flow (gated behind
  `PAYOUT_CONNECT_ENABLED` plus HTTPS return/refresh URLs, off by
  default):
  - `BachsConnectProvider` — opens one connected account per creator in
    the documented marketplace shape (payouts capability, platform losses,
    no dashboard, the creator's own verified email as `contact_email`,
    `Idempotency-Key` on the open), mints the hosted
    `payout_destination` account link (`type`, `return_url`, `refresh_url`;
    the response must name the exact account), and reads accounts and
    destinations with `X-Account-Id`, validating every response's identity
    fields against the intended account before anything is persisted.
  - `CreatorConnectService` — the creator-facing "add payout method" path
    (`POST /payouts/payout-methods/setup`): supported-country gate, the
    creator's verified email, an idempotently opened or reused connected
    account, a fresh idempotent link per request, and an audit event.
  - Verdict recording: a `payout_destination.approved` / `.rejected`
    delivery whose envelope names a connected account records the
    destination row bound to that account inside the reconciliation
    service's durable, idempotent path, with its own audit events. An
    event naming no known account stays unprocessed for reprocessing.
  - Withdrawals refuse destinations bound to a connected account: paying
    one needs the transfer-to-account leg (see
    BACHS_CONNECT_ARCHITECTURE.md), which is not built.
- `api/src/modules/financial-ledger/payout-bachs.providers.ts`:
  - `BachsFxQuoteProvider` — the configured coins-to-fiat corridor with the
    exact configured rate, snapshotted into every accepted quote.
    Cross-currency quotes are validated against the documented
    `PayoutQuoteResponse` before they can price a withdrawal: the echoed
    `from_currency`/`to_currency` must be the exact requested pair,
    `from_amount` must be present and positive, `to_amount` may never exceed
    the gross conversion of `from_amount` at the quoted rate (the documented
    fee semantics deduct the fee before the rate, so over-delivery means the
    contract the reconciliation figures rely on is broken), and the re-quote
    sizing loop refuses a corridor whose fee would double the probe-implied
    source cost. Kyron additionally refuses any provider quote claiming to
    live longer than one day — Bachs documents quotes as lasting 30 seconds,
    so a longer-lived quote is malformed, and would freeze the earnings
    reservation it prices for just as long.
  - `BachsBankPayoutProvider` — `createRecipient` (destination registration)
    and `submit` (payout creation with `Idempotency-Key`), with exact
    decimal-string conversion and network/5xx outcomes left UNKNOWN for
    reconciliation. Unambiguous 4xx refusals close the attempt as
    provider-confirmed failure; a timeout (408), a rate limit (429) and an
    idempotency conflict (409 — the same key was seen with a different
    body, so an earlier payout may already exist) are UNKNOWN, never
    evidence that no payout exists.
  - Destination verification: `createRecipient` carries the provider's
    review verdict (`status`, `is_usable`) back from creation, `recordDestination`
    persists it on the destination, and payout submission refuses any Bachs
    destination whose latest verdict is not `is_usable: true` — a destination
    Bachs has not cleared (or one recorded before verification existed) can
    never be submitted to. The operator readiness preflight reports the same
    blocker (`PAYOUT_DESTINATION_NOT_PROVIDER_CLEARED`) before any attempt
    is made.
  - Submission-time gates (finding 12): the submission transaction
    re-evaluates the policy-sensitive gates against the locked row, so an
    approval is never a licence to skip them — the destination must name the
    configured payout provider (`PAYOUT_PROVIDER_MISMATCH`), carry the
    withdrawal's own currency (`PAYOUT_DESTINATION_CURRENCY_MISMATCH`) and
    sit in a country the current `PAYOUT_SUPPORTED_COUNTRIES` policy still
    supports (`PAYOUT_COUNTRY_UNSUPPORTED`), alongside the previously
    enforced status, ownership, dual-control, quote, reservation and
    reconciliation gates. The readiness preflight reports the same three
    blockers before an attempt is made.
  - `BachsPayoutWebhookProvider` — raw-byte HMAC verification (constant-time,
    300-second window, rotation-aware), event normalisation into the existing
    `PayoutProviderEvent` store, terminal mapping for `payout.paid` /
    `payout.failed`, PENDING for anything else.
- `api/src/modules/financial-ledger/scheduled-payout-reconciliation.service.ts`:
  the poller behind the webhooks. Every ten minutes (disabled in tests and
  with `PAYOUT_RECONCILIATION_POLLING=off`) it asks the active payout
  provider about every created, submitted or unknown payout attempt whose
  withdrawal is still processing — by payout id when the submission outcome
  was learned, otherwise by the exact reference the submission carried
  (`GET /v1/payouts?reference=...`, which Bachs matches uniquely). Created
  attempts are included deliberately: a crash between the attempt
  transaction and the provider response leaves one behind, and a lookup
  that finds the payout lets the same evidence path recover it. A terminal
  answer becomes a `PayoutProviderEvent` with a deterministic id
  (`poll:<payout id>:<terminal status>`) and is reconciled through the exact
  webhook path: the same row locking, amount and currency validation against
  the withdrawal snapshot, reservation settlement, audit events and creator
  notification. Reconciliation itself also correlates a webhook whose
  transfer reference was never stored: when a reference-matched attempt does
  not exist, the event's idempotency key matches the attempt and the missing
  reference is claimed atomically inside the transaction, refusing any
  conflict with an already-recorded reference. The poller never submits,
  retries or releases anything: in-flight payouts, lookups that say nothing
  (network failures, malformed responses) and payouts the provider has
  never heard of are logged and left exactly as they were, and recorded
  evidence that contradicts the provider answer stops the run for manual
  reconciliation.
- Recovering a never-submitted attempt in
  `api/src/modules/financial-ledger/payout-operations.service.ts`:
  `POST /financial-operations/payout-attempts/:id/never-submitted` fails a
  **created** attempt an operator has confirmed the provider never received
  (a poller NOT_FOUND answer is evidence, never an automated release), and
  releases its earnings reservation with audit events, returning the coins
  to the creator's available balance. The endpoint is ADMIN + AAL2 only and
  idempotent on its request ID. An attempt that already carries a provider
  transfer reference is refused — the provider may hold that payout, so it
  must be reconciled, never abandoned.
- Payout reversals in `api/src/modules/financial-ledger/payout-operations.service.ts`:
  `POST /financial-operations/creator-withdrawals/:id/reversal` records an
  operator-confirmed reversal of a **paid** payout. Bachs documents no
  reversal event and no reversed status — its payout lifecycle ends at
  `completed` or `failed` — so a reversal lands from off-provider evidence
  (funds returned to the treasury, a clawback notice, a fraud decision),
  never from a guessed webhook mapping. The endpoint is ADMIN + AAL2 only,
  idempotent on its request ID, and in one transaction turns the succeeded
  attempt into a failure (`OPERATOR_REVERSED`), moves the withdrawal to
  `REVERSED`, and releases the settled earnings reservation, returning the
  coins to the creator's available balance, with audit events for the
  reversal and the release. The release uses the one compensating
  reservation transition the database admits (migration
  `20261216100000_creator_earning_reservation_reversal_transition`): a
  settled reservation may return to `RELEASED` only with its original
  settlement timestamp untouched, so the release cannot rewrite settlement
  evidence. The withdrawal's `completedAt` moves to the reversal time so the
  creator's notification list — which serves paid, failed and reversed
  withdrawals — replaces the earlier paid notice with a fresh unread
  reversed one. Anything inconsistent — an unpaid withdrawal, a
  reservation that is not settled, no succeeded attempt — is refused for
  manual reconciliation rather than forced.
- Treasury overview in `payout-operations.service.ts`:
  `GET /financial-operations/treasury/overview` (ADMIN + AAL2) reports, per
  currency, the outstanding creator liability — withdrawals whose earnings
  are still reserved (requested, under review, approved, processing) — the
  in-flight slice already with Bachs, and settled totals for context, with
  all amounts in integer minor units. It also totals the coins held by
  active reservations and flags when those coins do not exactly cover the
  outstanding withdrawals. It is a liability view, not a cash statement:
  whether the Bachs balance actually holds the funds is established only by
  the provider's own records, which is exactly the unresolved treasury
  funding question in "What is NOT yet done".
- Provider selection in `financial-ledger.module.ts`: Bachs when `PAYOUT_PROVIDER_MODE=bachs` and a valid key is present, sandbox for test
  environments, otherwise the disabled adapters that fail every readiness
  check. A live key additionally requires the deployment itself to set
  `PAYOUT_BACHS_ALLOW_LIVE=true`; without it the live key is treated as no
  key at all, so a misplaced credential cannot enable real money movement
  in play-test or anywhere else. There is no fallback chain from Bachs to
  anything else.
- `api/src/modules/financial-ledger/payout-bachs.spec.ts`: 31 tests covering
  mode gating, environment isolation by key prefix, monetary precision, webhook
  signature verification (replay, freshness, rotation, tampering), event
  normalisation, and the documented request shapes via stubbed HTTP.
- Configuration in `api/.env.example`: `PAYOUT_PROVIDER_MODE`,
  `BACHS_SECRET_KEY`, `PAYOUT_BACHS_CURRENCY`, `PAYOUT_BACHS_MINOR_PER_COIN`.

The existing withdrawal lifecycle (dual-control approval, reservation checks,
payout attempts, UNKNOWN reconciliation, manual review) is unchanged: the
Bachs adapters fill the same abstract interfaces the sandbox and the disabled
adapters fill.

**Expired-quote re-quotation.** Bachs quotes last 30 seconds, so a withdrawal
waiting on dual-control approval always outlives its quote, and submission
refuses an expired quote for good. The way out is explicit and auditable, not
automatic: `POST /financial-operations/creator-withdrawals/:id/requote`
(operator-guarded, AAL2) re-prices the same coins with a fresh validated
quote, releases the time-expired reservation and re-reserves the same amount
inside one transaction — if the creator's earnings no longer cover the amount
(another withdrawal may have claimed them while the quote sat expired), the
whole swap rolls back and nothing changes — marks the old quote `EXPIRED`,
swaps the withdrawal's fiat figure for the new quote's, and records both
figures plus both quote ids in `CREATOR_WITHDRAWAL_REQUOTED`. The creator
sees the new amount through the ordinary withdrawal views; no payout is
submitted and no entitlement changes silently. A withdrawal that should not
be re-priced can still be cancelled, releasing the reservation the ordinary
way.

Automated withdrawal approval stays off by default
(`CREATOR_WITHDRAWAL_AUTO_APPROVAL_*`). When an operator enables it, the
rule-based review gate — amount cap, destination freshness, withdrawal
velocity, creator account age — runs inside the withdrawal-creation
transaction behind a per-creator `pg_advisory_xact_lock`, so concurrent
requests from the same creator serialize and the velocity count sees the
withdrawals those requests are about to create. Without that serialization,
two simultaneous requests both counted the same past and both slipped past
the review gate.

### Payout eligibility

Kyron is open from age 13, but payout eligibility is governed separately and
fails closed:

- **Age.** A withdrawal requires a date of birth on the creator's profile
  showing at least `PAYOUT_MINIMUM_AGE` completed years (default 18; a
  configured value below 18 disables withdrawals entirely rather than
  allowing a minor to be paid). An unknown age is refused, not routed to
  review: a minor is never paid, and neither is an account whose age nobody
  knows. A self-declared date of birth is not KYC evidence; it gates the
  flow, and production identity verification rides on the provider's
  beneficiary review. The date is collected through `PATCH /profile`
  (`dateOfBirth`, `YYYY-MM-DD`), recorded exactly once, validated as a real
  past calendar date, never mirrored publicly, and locked once set — an
  editable birth date is an editable age. The Flutter edit-profile screen
  does not send this field yet (see "What is NOT yet done").
- **Country.** A payout destination may name only a country on
  `PAYOUT_SUPPORTED_COUNTRIES` (default `GH` — the one corridor the provider
  has actually been verified for). The list widens only when operations
  explicitly list more, after Bachs confirms the corridor. The corridor gate
  in the FX provider still applies on top at withdrawal time.
- These are backend gates; the client cannot bypass them, and an unparseable
  configuration disables payouts rather than opening them up.

## Environment variables

| Variable                        | Purpose                                                                                | Fail behaviour when missing                                                                                  |
| ------------------------------- | -------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| `PAYOUT_PROVIDER_MODE`          | `bachs`, `sandbox`, or unset                                                           | Disabled adapters; every payout readiness check fails closed                                                 |
| `PAYOUT_BACHS_ALLOW_LIVE`       | Exactly `true` in the environment holding a live key; unset anywhere else              | A live key is treated as no key: the provider is unconfigured and every readiness check fails closed         |
| `BACHS_SECRET_KEY`              | Secret key; prefix selects environment                                                 | Provider reports unconfigured; API startup is unaffected                                                     |
| `BACHS_WEBHOOK_SECRET`          | Webhook endpoint signing secret (`whsec_...`)                                          | Webhook deliveries rejected; payout submission still works                                                   |
| `PAYOUT_BACHS_CURRENCY`         | The one opened fiat corridor (default `GHS`)                                           | Defaults to `GHS`                                                                                            |
| `PAYOUT_BACHS_MINOR_PER_COIN`   | Exact coins-to-minor-units rate                                                        | FX provider unconfigured; quotes refused                                                                     |
| `PAYOUT_BACHS_BALANCE_CURRENCY` | Treasury balance currency funding payouts (default `USD`)                              | Defaults to `USD`                                                                                            |
| `PAYOUT_RECONCILIATION_POLLING` | `off` disables the scheduled payout status poll                                        | Polling runs every ten minutes                                                                               |
| `PAYOUT_MINIMUM_AGE`            | Youngest age a creator may be paid (default `18`; values below 18 disable withdrawals) | Unparseable value disables withdrawals entirely; a missing or too-young date of birth refuses the withdrawal |
| `PAYOUT_SUPPORTED_COUNTRIES`    | Countries a payout destination may name (default `GH`, the verified corridor)          | Unparseable value disables destination recording entirely; an unlisted country is refused                    |

Credentials live only in Render's environment (or the secret store for local
work). They are never committed, logged, or sent to any client. The Flutter
app never sees any Bachs credential; payout status arrives through Kyron's own
authenticated endpoints.

## What is NOT yet done (honest status)

The following are explicitly **not** implemented or **not** yet possible, and
none of them is silently assumed:

1. **Connected-account onboarding.** The current destination capture flow
   registers destinations against Kyron's platform balance. Creating per-creator
   connected accounts (`POST /v1/accounts`), requesting their `payouts`
   capability, and issuing `payout_destination` account links is the next
   phase — the design is written (`BACHS_CONNECT_ARCHITECTURE.md`), the
   documentation confirms any registered business can use Connect without a
   separate application, and the build itself starts only after the business
   upgrade and a verified `GET /v1/accounts/me` `connect` capability. Until
   then, payouts run against the platform's own balance and destinations
   must belong to KyronLabs — which is correct for treasury testing, not for
   creator disbursements at scale.
2. **Treasury funding.** Bachs payouts debit a Bachs balance. The mechanism
   for funding that balance from Google Play settlement revenue (top-up,
   transfer, or external funding) has been asked of Bachs and is unanswered.
   This is a production activation blocker.
3. **Outstanding Bachs answers.** The separate inquiries about creator
   monetisation eligibility for a Ghana-based business, international
   individual payouts, externally funded payout balances, pricing and
   transaction limits remain unanswered. Bachs does operate a creator
   eligibility system, and eligibility begins with KyronLabs upgrading to a
   registered business — an owner action, not an engineering one. Until the
   upgrade and the eligibility review complete, none of the open questions
   is answered and general dashboard approval is not
   treated as confirmation of any of them.
4. **Sandbox execution.** No sandbox payout has been executed yet because no
   sandbox credentials have been placed in a test environment. The unit suite
   verifies the documented contract; it is not evidence that real Bachs
   payouts work.
5. **Destination review events.** `payout_destination.approved` and
   `payout_destination.rejected` are stored by the durable inbox and left
   pending. Sandbox (14 December 2026) confirmed the approved event's `data`
   shape: `{destination_id, type, currency, status, status_reason,
   is_usable, is_default, reviewed_at}` — enough to correlate an event with
   a destination row by provider reference, and, when the delivery's
   envelope names a connected account (the Connect capture flow), to record
   the destination row from the event alone. For platform-balance
   destinations the verdict is still learned by re-recording the destination
   (the one documented way to hear a verdict again), because those events
   name no account Kyron can attribute. No payout can reach a pending or
   rejected destination either way.
6. **Provider-side reversal evidence.** Bachs documents no reversal event and
   no reversed payout status, so reversals are recorded only by Kyron's
   operators from off-provider evidence (see "What is implemented"). If Bachs
   later documents a reversal signal, it should be mapped into the same
   `REVERSED` transition through the existing reconciliation path.
7. **Corridors beyond GHS.** Cross-currency payout support is already
   implemented and in use: the GHS corridor is funded from Bachs' USD balance,
   so every GHS payout goes through the documented quote path
   (`POST /v1/payouts/quotes`, USD→GHS, `quote_id` passed to submission — see
   "Funding currency" above). What is **not** implemented is any corridor other
   than GHS. The same-currency `amount` path exists in the adapter for a
   corridor Bachs funds natively (NGN, per the documentation), but Kyron has
   opened no NGN payout corridor and must not until it is explicitly approved
   as a supported corridor.
8. **`GET /v1/payouts/{id}` reconciliation polling.** Implemented in
   `scheduled-payout-reconciliation.service.ts` (see "What is implemented").
   Still verified against the live sandbox only once sandbox payout
   execution is approved.

## Production activation gates

Production creator payouts stay disabled (`CREATOR_WITHDRAWALS_ENABLED` and
`CREATOR_PAYOUT_SUBMISSIONS_ENABLED` both `false`) until every gate below is
satisfied. The Bachs dashboard showing "Payouts: Active" is none of these by
itself. Each gate names its current evidence, so the activation review is a
reading of this table, not a memory exercise.

| Gate                                                   | Status                                | Evidence and what remains                                                                                                                                                                                                                                                                                                           |
| ------------------------------------------------------ | ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| General Bachs business approval                        | **Satisfied**                         | Bachs review completion email, 11 December 2026.                                                                                                                                                                                                                                                                                    |
| Active Payouts capability                              | **Satisfied**                         | Dashboard shows Payouts: Active. Not, by itself, a confirmation of any proposed payout arrangement.                                                                                                                                                                                                                                 |
| Explicit creator-monetisation eligibility confirmation | **Blocked — owner, then Bachs**       | Bachs runs a creator eligibility system, and it requires KyronLabs to upgrade to a registered business first — an owner action. The eligibility review and the still-unanswered corridor, funding and pricing questions follow from it (item 3 above).                                                                              |
| Bachs Connect confirmation and onboarding              | **Blocked — owner, then engineering** | Documentation (verified 12 Dec 2026) confirms any registered business can use Connect with nothing to apply for; the block is the business upgrade itself. Architecture prepared (`BACHS_CONNECT_ARCHITECTURE.md`); the build is gated on the upgrade and a verified `connect` capability in `GET /v1/accounts/me`. |
| Externally funded treasury arrangement                 | **Blocked — Bachs**                   | Funding mechanism for the Bachs balance from Google Play settlement revenue asked; unanswered. Item 2 above.                                                                                                                                                                                                                        |
| Verified beneficiary onboarding                        | **Blocked — follows Connect**         | Destination capture exists for the platform balance; per-creator verification needs the connected-account flow.                                                                                                                                                                                                                     |
| Confirmed payout methods and countries                 | **Partial**                           | One verified corridor (GHS bank transfer) is enforced by configuration. The mobile-money adapter is implemented and tested (carrier mapping, phone normalisation; see `payout-bachs.spec.ts` and the runbook's destination step) — the corridor stays closed pending Bachs' confirmation and sandbox execution, not implementation. |
| Secure live credentials                                | **Blocked — owner**                   | `sk_live_` key and webhook signing secret to be placed in Render only, never in the repository. Isolation by key prefix is implemented and tested.                                                                                                                                                                                  |
| Verified webhook configuration                         | **Blocked — credentials**             | Endpoint, signature verification (replay, freshness, rotation, tampering), durable ingestion and reprocessing are implemented and tested; the dashboard endpoint and secret are not yet set up.                                                                                                                                     |
| Complete ledger integration                            | **Satisfied**                         | Reservations, attempts, provider references, audit events and reversals post through the existing ledger; DB-enforced invariants (see `LEDGER_AND_MIGRATION.md`).                                                                                                                                                                   |
| Successful database migrations                         | **Satisfied**                         | CI applies every migration against Postgres 16 and runs the financial DB suites; the reservation protection trigger is covered by `payout-reversal.db.spec.ts`.                                                                                                                                                                     |
| Sandbox payout testing                                 | **Blocked — credentials**             | Runbook ready (`BACHS_SANDBOX_RUNBOOK.md`); no sandbox credentials in a test environment yet. Item 4 above.                                                                                                                                                                                                                         |
| Tested failure and reversal handling                   | **Satisfied in code**                 | Provider-confirmed failure, unknown outcomes, stale attempts, manual review and operator reversals are implemented with unit and DB tests; live confirmation is part of sandbox execution.                                                                                                                                          |
| Verified reconciliation                                | **Satisfied in code**                 | Independent status polling, operator discrepancy report and the treasury overview are implemented and tested; live verification pending sandbox.                                                                                                                                                                                    |
| Adequate treasury funding                              | **Blocked — Bachs, then owner**       | The treasury overview reports liabilities and reservations; actual funding cannot be arranged until the mechanism is confirmed.                                                                                                                                                                                                     |
| Financial compliance review                            | **Blocked — owner**                   | Age gate (default 18, never below 13) and country gate enforced; sanctions, AML and tax obligations ride on the provider's beneficiary verification and remain unconfirmed until Bachs answers.                                                                                                                                     |
| Monitoring and operational procedures                  | **Satisfied (minimum)**               | Scheduled reconciliation poller with structured warnings, operator report, treasury overview, audited operations; alerting is log-based until a paging channel is chosen.                                                                                                                                                           |
| Explicit owner approval for live money movement        | **Blocked — owner**                   | The final gate. Nothing above it substitutes for it.                                                                                                                                                                                                                                                                                |
