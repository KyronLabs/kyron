# Bachs Connect — architecture preparation

**Status: partially implemented. The creator self-service payout-destination
capture flow (connected account, hosted `payout_destination` account link,
verdict-by-webhook recording) is built and gated behind
`PAYOUT_CONNECT_ENABLED` — sandbox only until the gates below clear. The
payout execution leg (transferring a creator's share to their connected
account, then paying out of it) is NOT implemented: withdrawals against a
connected-account destination are refused. Connect is NOT enabled anywhere
by default, and live-mode Connect requires a registered business
(`entity_type: "company"`). Until the owner completes the business
registration (Spidroid Limited parent, KyronLabs Limited operating
subsidiary) and the upgraded account is verified, nothing may be turned on
outside the sandbox.**

This document is the engineering answer to audit finding 14: the current
official documentation has been read and verified, the intended integration
model is written down, and every claim below cites the page it came from
(verified 12 December 2026). It deliberately contains no endpoints we have
not seen documented and no behavior we have not observed.

## What the documentation actually says (verified)

- **Who can use Connect.** Any registered business with its own Bachs
  account can create connected accounts. "There is nothing to apply for and
  nothing to switch on." Sandbox: every account, so the integration can be
  built and tested before the business is registered. Live: a registered
  business. An individual account calling a Connect endpoint in live mode
  gets `403 CONNECT_NEEDS_A_BUSINESS`; the upgrade happens in the dashboard,
  is immediate and one-way, and capabilities already active stay active.
  (docs.bachs.io/connect/become-a-platform)
- **How to verify platform access.** `GET /v1/accounts/me` returns
  `enabled_capabilities`; `connect` listed there means the key's environment
  can act as a platform. Losing platform status makes the gated endpoints
  return `403 CONNECT_CAPABILITY_NOT_ENABLED`. (same page)
- **The right setup for Kyron is Marketplace.** The platform takes the
  customer's payment and pays its sellers; a user who only receives money
  gives only what a bank asks for. Kyron's variant is narrower than the
  guide's: the "payment" is Google Play Billing, entirely outside Bachs, so
  no Bachs charge exists at all — money reaches a creator's account only by
  an explicit platform transfer. (docs.bachs.io/connect/overview,
  /connect/guides/marketplace)
- **Account creation.** `POST /v1/accounts` (scope `connected_accounts:write`),
  `Idempotency-Key` on the call, `contact_email` must be the user's own
  email (the platform's own address is refused). Marketplace accounts send
  `capabilities: { payouts: { requested: true } }` only, `responsibilities:
  { losses: { collector: "platform" } }` — the only value such an account
  accepts — and `dashboard: "none"`. `platform_transfers` switches on with
  `payouts` and is what lets the account receive money from the platform.
  The response `id` (`acct_...`) is saved against the creator in Kyron's
  database. (marketplace guide)
- **Destination onboarding.** `POST /v1/accounts/{account_id}/account-links`
  with `type: "payout_destination"` opens one hosted page where the creator
  adds their bank; links expire in minutes, `refresh_url` mints a fresh one,
  `return_url` is where they land. The approval signal is the
  `payout_destination.approved` webhook — not the return to `return_url`.
  Because the platform is responsible for these accounts, it may also send
  bank details itself through the API if it already holds verified details.
  (marketplace guide)
- **Paying out from a connected account.** Either a payout schedule set with
  `X-Account-Id` on `POST /v1/balance_settings`, or payouts created as the
  account. `payout.paid` / `payout.failed` are the terminal signals; a
  failed payout returns the money to the account's balance. A recipient-only
  account "is not held for a first-payout review". (marketplace guide)
- **Webhooks.** A Connect platform needs a webhook endpoint whose
  `event_source` is `connect` or `all`; Connect events include
  `account.updated`, `capability.updated`, `transfer.created` plus the
  payout and destination events Kyron already normalises.
  (marketplace guide, llms.txt index)
- **Taking money back.** A refund or lost dispute comes out of the
  platform's balance because the sale is the platform's. A creator's share
  can be pulled back with `POST /v1/transfers` (`destination: "self"`,
  acting as the account with `X-Account-Id`) — but only while the money is
  still in the account's balance; once paid out, it is theirs.
  (marketplace guide, /connect/refunds-and-disputes)
- **Old API sunset.** The old Connect API stops on 17 December 2026; only
  the API above remains. Any future work must target the new API.
  (docs.bachs.io/connect/overview, /connect/migrate/overview)
- **Hard edges to respect.** Accounts do not nest; an account's setup
  (responsibilities, dashboard) is fixed for life; `X-Account-Id` on a call
  acts as that account and **a misspelled header is not an error — the call
  runs as your platform**, which for a payout would silently debit
  Kyron's own balance. (docs.bachs.io/connect/accounts, become-a-platform)

## How Kyron's model maps onto it

Kyron's economic model does not change with Connect. Google Play Billing
collects coins; Kyron's ledger stays the authoritative record of creator
earnings; the 15% commission is unchanged. Connect changes only **who the
money's destination is verified against**:

```
Google Play settlement → Kyron treasury (funding mechanism: still unconfirmed
                         with Bachs — production blocker, unchanged)
  └─ platform balance (KyronLabs' own Bachs account)
       └─ POST /v1/transfers (Idempotency-Key, destination: creator acct_)
            └─ creator's connected-account balance
                 └─ payout schedule or payout-as-account
                      └─ creator's verified bank / mobile money
```

Why per-creator accounts at all, when the current platform-balance payout
path already works? Because verified beneficiary onboarding at scale needs
Bachs to check each creator under their own name (identity, bank ownership,
sanctions) instead of Kyron storing raw account details, and because the
per-creator account gives each creator's money its own balance — which is
what makes recovery ("this creator's payouts are frozen pending fraud
review") enforceable at the provider, not only in Kyron's ledger.

## Integration shape

The data model and the destination-capture flow below are implemented
(behind `PAYOUT_CONNECT_ENABLED`); the payout-flow changes are still design
intent, to be completed **only after** the business upgrade and a
`GET /v1/accounts/me` response showing `connect` in `enabled_capabilities`
in the target environment. What is built so far:

- `CreatorConnectedAccount` (one per creator per provider, marketplace
  shape: `dashboard: none`, losses on the platform, payouts capability
  requested), opened idempotently when the creator taps "add payout
  method" (`POST /payouts/payout-methods/setup`, creator-facing). The
  payout country is asked, not guessed: the app reads
  `GET /payouts/payout-methods/supported-countries` and uses the single
  supported country outright or offers the choice in a sheet, with the
  device's region only prefilling it.
- The hosted `payout_destination` account link, minted per request with an
  idempotency key and opened immediately from the app's in-app browser.
  Kyron stores the account reference and nothing else.
- Verdict recording from the `payout_destination.approved` / `.rejected`
  webhook: the HMAC-verified delivery's envelope names the connected
  account and its `data` names the destination, so the destination row is
  recorded from the event alone — bound to the account, and through it to
  the creator — with an audit event, idempotently and inside the same
  durable inbox the payout events use. An event naming no account Kyron
  holds stays unprocessed for reprocessing.
- Withdrawals refuse any destination bound to a connected account
  (`PayoutDestination.connectedAccountId`), because paying one means the
  transfer leg below, which is not built.

Still gated exactly as written below: enabling the flow in any environment
(`PAYOUT_CONNECT_ENABLED`, plus HTTPS `PAYOUT_CONNECT_RETURN_URL` /
`PAYOUT_CONNECT_REFRESH_URL`), and the payout-execution leg.

### Data model (planned)

- `CreatorConnectedAccount`: creator, provider code, `acct_...` reference
  (unique per provider), country, status (`pending`, `active`, `rejected`,
  `closed`), responsibilities snapshot (`losses: platform`), dashboard mode,
  capabilities snapshot, timestamps. Never stores creator bank details —
  those live in Bachs' hosted flow.
- `PayoutDestination` gains a nullable `connectedAccountId` reference: a
  destination captured through a `payout_destination` account link belongs
  to the connected account, and payouts submitted through it must carry that
  account's `X-Account-Id`.
- Existing tables keep their meaning. The ledger, withdrawals, attempts,
  reservations and audit events are untouched; Connect only changes which
  provider context a payout executes in.

### Payout flow changes (planned)

1. Beneficiary onboarding moves to the hosted `payout_destination` account
   link. Kyron creates the link when the creator taps "add payout method",
   sends them straight to `url`, treats `refresh_url` as the expired-link
   path, and records the verdict **only** from `payout_destination.approved`
   / `.rejected` webhooks (whose correlation gap is already documented in
   BACHS_PAYOUTS.md — it must be resolved in sandbox before this flow
   replaces direct destination capture).
2. Submission gains one branch: for a destination bound to a connected
   account, the transfer to the account is submitted first (its own
   `Idempotency-Key`), and the bank payout is the account's schedule or an
   act-as-account payout. A confirmed transfer that is not yet a payout is a
   new intermediate state mapped into the existing withdrawal state machine,
   not a success. Both legs are independently reconciled.
3. Recovery: the documented take-back transfer is **not** the existing
   operator payout-reversal path. `recordPayoutReversal` requires a `PAID`
   withdrawal, a settled reservation and a succeeded attempt, and it
   releases the creator's earnings back to them — the opposite of what a
   take-back means. A take-back happens while the withdrawal is still in
   the transfer-leg state (never `PAID`), and it recovers the creator's
   share for a refund, dispute or fraud hold. It therefore needs its own
   transition — provisionally a `TRANSFER_COMPENSATED` withdrawal state
   with its own audit event type — whose ledger treatment (what happens to
   the still-`ACTIVE` reservation, and which liability the recovered cash
   offsets) is decided by the reason code and designed against the ledger
   when the Connect flow is built. Operators must be told the documented
   limitation either way: money already paid out to a creator's bank cannot
   be pulled back by the platform.

### Security rules specific to Connect (planned)

- Every account-scoped call validates the response's identity fields
  (`parent_organization_id`, `source`/`destination`) against the intended
  account before persisting anything, because a wrong or missing
  `X-Account-Id` is not an error.
- `contact_email` must be the creator's own verified email; Kyron never
  substitutes an address on its own domain (Bachs refuses it, and it would
  route Bachs' verification mail to Kyron).
- `Idempotency-Key` on every account, transfer and payout write; a 5xx is
  checked for prior success before any retry — the same rule the current
  payout submission already implements.
- The connect webhook `event_source` endpoint uses the same raw-body HMAC
  verification pipeline already built; Connect events flow through the same
  durable `PayoutProviderEvent` store and deduplication.

### Feature flags and rollout (planned)

- `BACHS_CONNECT_ENABLED` (default off): gates every Connect endpoint call.
  With the flag off, the code paths above are unreachable and the existing
  platform-balance destination flow is the only one.
- Sandbox first: the documentation states sandbox allows Connect for every
  account, so the flow can be built and exercised without the business
  upgrade — but any sandbox exercise still waits for the owner's approval,
  and nothing in sandbox is evidence about live behavior.
- Live enablement is a §22 activation gate, not a code deploy.

## What this document deliberately does not claim

- That KyronLabs can use Connect in live mode today — it cannot; the account
  is an individual account and live calls would fail with
  `403 CONNECT_NEEDS_A_BUSINESS`.
- That the transfer-based funding of creator accounts is approved — the
  treasury funding question (Google Play settlement → Bachs balance) is
  still unanswered by Bachs and remains a production activation blocker.
- That creator monetisation eligibility is confirmed — the creator
  eligibility system still begins with the business upgrade and Bachs'
  review.
- That any of the planned code exists — none of it is implemented in this
  repository yet.
