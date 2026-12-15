# Bachs sandbox runbook

**Scope:** end-to-end sandbox validation of the Bachs payout integration on
the `kyron-play-test` deployment
**Prerequisite:** PR replacing Paystack with Bachs merged
**Baseline:** 11 December 2026

This runbook takes the play-test environment from the disabled adapters to a
completed sandbox payout, using only simulated money. Nothing here moves real
funds, and none of it changes production behaviour: production stays fail-
closed until every gate in `BACHS_PAYOUTS.md` is satisfied.

All Bachs facts below are from the official documentation at `docs.bachs.io`
(API reference and webhook guides), checked on 11 December 2026.

## 0. What you need before starting

- Access to the KyronLabs Bachs dashboard (`app.bachs.io`) with a role that
  can manage API keys and webhooks (Owner, Super Admin or Developer).
- Access to the Render dashboard for the play-test API service.
- An operator account that holds the financial-operations role on the API
  (withdrawals require two different administrators for approval).

## 1. Create the sandbox API key

1. In the Bachs dashboard, open **Developer Portal → API keys** and switch to
   the **sandbox** first, so the key you create is a sandbox key.
2. Create a secret key named after its use (for example `kyron-play-test`).
   Tick only the scopes the integration uses:
   - `payouts:read` — retrieve payouts and destinations
   - `payouts:write` — create destinations and start payouts
   - `webhooks:read` / `webhooks:write` — only if you manage the webhook
     endpoint through the API instead of the dashboard
3. Copy the key (`sk_sandbox_...`) into the Render environment of the
   play-test service as `BACHS_SECRET_KEY`. It is shown once; if it is lost,
   rotate it.

The key prefix decides the environment: `sk_sandbox_` always talks to
`sandbox-api.bachs.io`, `sk_live_` always to `api.bachs.io`. A sandbox key
sent to the production URL is rejected. Never mix the two in one deployment.

## 2. Configure the play-test environment

Set these on the play-test API service in Render (or the equivalent secret
store), then redeploy:

| Variable | Value for the sandbox run |
| - | - |
| `PAYOUT_PROVIDER_MODE` | `bachs` |
| `BACHS_SECRET_KEY` | the `sk_sandbox_...` key from step 1 |
| `PAYOUT_BACHS_CURRENCY` | `GHS` (the corridor opened for testing) |
| `PAYOUT_BACHS_MINOR_PER_COIN` | the approved coins-to-pesewas test rate |
| `CREATOR_WITHDRAWALS_ENABLED` | `true` |
| `CREATOR_WITHDRAWAL_MIN_COINS` | the approved test minimum |
| `CREATOR_PAYOUT_SUBMISSIONS_ENABLED` | `true` |

Leave every `PAYSTACK_*` variable unset or deleted; nothing reads them
anymore. The sandbox fallback (`PAYOUT_PROVIDER_MODE=sandbox`) is unaffected
and still available for environments that must run without Bachs.

After deploy, confirm the readiness surfaces report the Bachs provider (the
financial readiness endpoint names the active provider configuration) rather
than the disabled adapters.

## 3. Register the webhook endpoint

1. In the Developer Portal, open **Webhooks → Add destination** (or create
   the endpoint with `POST /v1/webhooks/endpoints` using a key with
   `webhooks:write`).
2. URL: `https://<play-test-api-host>/internal/payouts/webhooks/bachs`
   — the route is registered as a public route that authenticates the
   delivery itself; there is no Kyron session involved.
3. Subscribe to the withdrawal events: `payout.created`, `payout.paid`,
   `payout.failed`. Optionally also `payout_destination.approved`,
   `payout_destination.rejected` and `balance_alert.triggered`; unknown event
   types are stored as PENDING and never guessed at.
4. Copy the endpoint's signing secret (`whsec_...`) — shown once on creation
   and viewable afterwards on the endpoint detail page — into Render as
   `BACHS_WEBHOOK_SECRET`, then redeploy.

The signing secret is not the API key. Deliveries are signed with HMAC-SHA256
over the timestamp and exact raw body; the API verifies the
`X-Bachs-Signature-V2` header in constant time with the documented 300-second
freshness window, and accepts one signature per currently valid secret, so a
rotation does not drop in-flight deliveries. If a secret leaks, rotate it in
the dashboard, update `BACHS_WEBHOOK_SECRET`, and redeploy.

Sandbox webhook deliveries can also be exercised locally with the Bachs CLI
(`bachs listen --forward-to ...` and `bachs trigger payout.paid`) before the
public URL is configured.

## 4. Exercise the withdrawal lifecycle in sandbox

Run the existing flow exactly as designed — no new endpoint, no operator
bypass:

1. **Record a destination.** Capture a sandbox bank account through the
   staff-verified destination flow. Kyron calls
   `POST /v1/payouts/destinations` and stores only the `pd_...` reference and
   the last four digits. Bank destinations send `account_number` and
   `bank_code`; mobile money destinations send the wallet number lifted to
   dial-code form (`233240000000`) and the network name Bachs documents for
   Ghana (`MTN`, `VODAFONE`, `AIRTEL`). Expect Bachs to answer
   `status: pending_review`, `is_usable: false` until its review clears;
   submission stays blocked for destinations Bachs has not cleared.
2. **Earnings.** Ensure the test creator holds withdrawable, unreserved
   earnings from qualifying gifts in the internal ledger.
3. **Quote.** The creator requests a withdrawal; the coins-to-fiat policy
   rate and the corridor gate are Kyron's, and because the GHS route is
   funded from the USD balance, the adapter also prices a Bachs payout quote
   (USD→GHS) at this moment. The quote's `quote_id`, exchange rate, `to_amount`
   and expiry are stored on the immutable FX quote row. Submission must happen
   before the quote expires; an expired quote fails the readiness check and
   the creator re-requests.
4. **Dual-control approval.** Two different administrators approve the
   withdrawal (requester ≠ approver).
5. **Submission.** Submit the payout. Kyron creates a `PayoutAttempt` with an
   idempotency key and calls `POST /v1/payouts` with that key as the
   `Idempotency-Key` header and its Bachs-safe translation (`payout-<uuid>`)
   as the `reference`, passing the stored `quote_id` instead of an amount for
   the cross-currency corridor. The payout answer starts at `pending`; this
   is **not** treated as success.
6. **Settlement.** Wait for the `payout.paid` webhook (or observe `payout.
   failed`). The API verifies the signature, stores the event by its `evt_...`
   id, reconciles the attempt and reservation, and only then settles the
   withdrawal. On a cross-currency payout the webhook's `amount` is
   denominated in the funding balance's currency, so reconciliation compares
   the `to_amount` actually delivered against the withdrawal's snapshot. An
   accepted submission without a terminal webhook or a completed
   `GET /v1/payouts/{id}` stays `SUBMITTED`/`UNKNOWN` and lands in the
   reconciliation report — that is by design.
7. **Idempotency check.** Re-submitting the same attempt must return the
   cached sandbox response, never a second payout (`409 IDEMPOTENCY_CONFLICT`
   on a conflicting body).

## 5. What to check afterwards

- The payout attempt, provider transfer reference, event rows and ledger
  postings line up in the operations report; no unresolved or unmatched
  terminal events remain.
- A delivery with a bad signature is rejected (401) and nothing is stored.
- A duplicate delivery is deduplicated by event id.
- A failed payout leaves the reservation intact and the withdrawal FAILED
  with the provider error code; nothing is silently reversed.
- No raw account numbers, keys or secrets appear in logs — only references
  and last-four digits.

## 6. Evidence to record before production activation

Successful sandbox execution is an activation gate, not a formality. Record:
the sandbox payout ids, the webhook delivery events, the reconciliation
report output, and the failure-path result from a forced `payout.failed`.
These artifacts go into the production-activation review alongside the still
outstanding Bachs confirmations (creator-payout eligibility for the Ghana
entity, external treasury funding, corridor limits and pricing).

## 7. Rollback

Set `PAYOUT_PROVIDER_MODE` back to `sandbox` (or unset it) and redeploy: the
disabled or sandbox adapters take over, withdrawal and submission kill
switches can be closed independently, and no Paystack code exists to fall
back to. Bachs credentials can be rotated or revoked in the Developer Portal
at any time without touching the deployment beyond the env change.

## 8. First full sandbox run — findings (12–14 December 2026)

The lifecycle in §4 was executed end to end on the play-test deployment and
finished with a provider-confirmed paid payout. Everything in this section
was verified against the live sandbox API and the play-test database, not
only against the documentation, so where it disagrees with a doc page, trust
this section and re-probe.

**Result.** Withdrawal `3c49c634-95be-4f94-908d-053578f275de` (100 coins →
NGN 250.00) ran reserve → request → auto-approval → submission →
`payout.created` → `payout.paid` → reconciliation → `PAID`. Bachs payout
`pay_Vj5mClp7xhLjG4dW`, `completed`, NGN 250.00 plus NGN 50.00 fee, to
destination `pd_ovtJvs51Pp08vQkt`. The provider balance moved by exactly the
payout amount plus fee, matching Kyron's attempt row to the kobo.

**Corridor reality, as probed.** The docs list several payout routes; the
account-level gates are narrower, and Bachs support confirmed the spirit of
it: *Nigeria is the only country paid to a bank today; everywhere else, a
crypto wallet.* Specifically, on this sandbox account:

| Route | State |
| - | - |
| NGN → Nigerian bank | **Works end to end.** Minimum payout NGN 100; a fee applies per payout. |
| GHS mobile money (Ghana: MTN, VODAFONE, AIRTEL) | Blocked at account level. Destination creation: `PAYOUT_CURRENCY_NOT_ENABLED`. Conversion quote: `FX_RATE_UNAVAILABLE`. Direct GHS payout: "only allowed from settlement-supported wallets". |
| USD → US bank (ACH/Wire/RTP) | `PAYOUT_CURRENCY_NOT_ENABLED` on this account. |
| USD → mobile money | A USD mobile money **destination** is savable and auto-approves, but the **payout** is refused: "Payout method MOBILE_MONEY does not support destination currency USD". Destination approval is not payout capability. |
| Crypto wallet | Supported by the provider; excluded from Kyron by product decision. |

Consequence: the play-test corridor is configured as NGN
(`PAYOUT_BACHS_CURRENCY=NGN`, `PAYOUT_BACHS_BALANCE_CURRENCY=NGN`,
`PAYOUT_SUPPORTED_COUNTRIES=GH,NG`, `PAYOUT_BACHS_MINOR_PER_COIN=250`), and
the Ghana corridor stays parked until Bachs enables GHS payouts on the
account — the error codes above are the evidence for that support request.
The gate that hard-coded `GHS` for mobile money destinations was removed in
PR #436: the destination currency must equal the configured corridor
currency, whatever it is.

**Sandbox balances are earned, not given.** A fresh sandbox account holds
0.00, and a payout from an empty balance is refused with
`INSUFFICIENT_BALANCE` — the submission itself is treated as a provider-
confirmed failure and the reservation is released. Fund the balance by
running a simulated collection (create a `POST /v1/checkout-sessions` raw
pricing session and pay the hosted page; any test card number succeeds).
NGN collections become available immediately, so one NGN payment unblocks
payouts at once.

**Webhook failures come in two flavours — read the 401 body.** The receiver
returns `Payout webhook signature rejected.` for a bad signature and
`Payout webhook event rejected.` for a delivery that verifies but does not
parse. Real Bachs deliveries failed for days on the second: the receiver
demanded an amount on every event, while `payout_destination.approved` and
`account.updated` carry none. Fixed in PR #440: terminal payout events
(`payout.paid`, `payout.failed`) still must name their amount, currency and
attempt; other events are kept as PENDING evidence with nulls where the
provider named nothing. When Bachs emails about a failing endpoint, pull
`GET /v1/webhooks/endpoints/{id}/events` — per-event HTTP status and our
response body are right there.

**Rotating the webhook secret is a dashboard operation.** Rotating via
`POST /v1/webhooks/endpoints/{id}/rotate-secret` invalidates the old secret
but returns no new one; the API cannot show it. Rotate in the dashboard
instead, copy the `whsec_...` it displays, set `BACHS_WEBHOOK_SECRET`,
redeploy, and resend failed events with the per-event resend endpoint. A
secret mismatch is invisible to self-signed probes — the probe and the
receiver agree with each other and both disagree with Bachs, so verify
against a real delivery before believing the webhook path works.

**Connected accounts (Connect) validated read-side.** A sandbox connected
account (`acct_...`, Ghana, individual) accepts capability requests from the
platform key, `payouts.international: true` can only be set by the platform
(`POST /v1/accounts/{id}` with `{"capabilities": {"payouts":
{"international": true}}}`), and a GHS mobile money destination for the
account holder's wallet saves and auto-approves on it. Live Connect remains
gated (`connect_available: false`); per the standing architecture decision,
Connect is the long-term shape for paying third-party creators in their own
name, and standard payouts (destinations owned by the account holder) remain
the only activated mechanism.

**Destination hygiene.** Diagnostic probes leave real destinations behind;
delete the ones Kyron's database does not reference
(`DELETE /v1/payouts/destinations/{id}`) and keep exactly one default per
corridor. On the Kyron side, retired destinations are set `DISABLED` with a
`FinancialAuditEvent` — never deleted — so the audit trail stays complete.


## 9. Creator self-service payout methods (Connect capture, sandbox)

The app's "Add payout method" path is built on the Connect capture flow and
is off until play-test opts in. To switch it on there (sandbox key only):

- `PAYOUT_CONNECT_ENABLED=true`
- `PAYOUT_CONNECT_RETURN_URL` / `PAYOUT_CONNECT_REFRESH_URL` — HTTPS URLs
  the hosted page hands the creator's browser back to; the return confirms
  nothing and the refresh page re-mints an expired link.

The flow: the app asks `POST /payouts/payout-methods/setup` (creator's own
auth), Kyron opens or reuses the creator's connected account (marketplace
shape: payouts capability, platform losses, no dashboard, the creator's
verified email as `contact_email`), mints a `payout_destination` account
link, and the app opens its `url` in the in-app browser. The creator gives
their bank or wallet details on the hosted page; Kyron stores only the
account reference. The verdict arrives as `payout_destination.approved` /
`.rejected`, whose envelope names the account and whose `data` names the
destination — the reconciliation records the destination row from the event,
bound to the account, with an audit event. Destinations recorded this way
appear in the app's destination list but are refused as withdrawal targets
until the Connect payout leg (transfer to the account, then payout) is
built; platform-balance destinations keep working exactly as before.

Before enabling, re-verify the gate: `GET /v1/accounts/me` must list
`connect` in `enabled_capabilities` for the sandbox key in use, and the
endpoint secret in `BACHS_WEBHOOK_SECRET` must be the dashboard's current
one (§3). Sandbox Connect is available to every account; live stays gated
on the business upgrade per the activation gates in BACHS_PAYOUTS.md.
