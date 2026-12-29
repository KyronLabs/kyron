# Hosted music for Play Test

DURU-AI IDs 115–124 use v5:<id>:<offset seconds>. Keep these IDs immutable.
The existing post and reply music fields store the selection. No schema change.
The ten recordings are CC0 pure synthesis selections from the [creator catalogue](https://github.com/uncle-sheepsky/duru-ai-cc0-bgm/tree/21f08fd3e3e63454e6993666ae48a45ab7db60cc).
The manifest in src/modules/feed/duru-music.ts pins original filenames, byte counts and SHA-256 hashes.

Enable KYRON_DURU_MUSIC=true only on a compatible test deployment with exactly one
music mode enabled. Disable individual tracks with KYRON_DISABLED_TRACKS=duru:115,duru:116.
Search returns metadata. Authenticated resolution checks current availability before
returning a public URL. This controls access through Kyron only. Public CC0 URLs
cannot enforce a private entitlement. Android buffers the whole original in memory
(up to 8 MiB), verifies its digest, and decodes locally for vinyl playback.
The creator repository is a pilot origin. Confirm delivery capacity before wider rollout.
Legacy v3 posts continue to use the existing audio endpoint.

No lyrics are granted for these instrumentals. For cleared v3 recordings the optional
KYRON_SYNCED_LYRICS JSON object maps exact v3:<id> keys to licenseId, expiresAtMs,
synchronizedDisplay (true) and lrc (ordered [00:ss.cc] lines). Only provision
verified worldwide display rights. Missing or expired entries grant no new lyrics.
This local adapter does not connect to an external lyrics vendor.

## Automatic VK Music Bot worker

Use one Play Test API process and one trusted always-on worker. The worker connects
outbound over HTTPS. Its Telegram account is separate from Kyron users. No Telegram
login, password, code or session belongs in chat, the API, CI, or the APK.

### Private setup

1. Use a dedicated Telegram account. Obtain application credentials through
   https://my.telegram.org/apps and set TG_API_ID and TG_API_HASH privately on
   the worker. Install Python 3.11+, FFmpeg and Telethon==1.45.0.
2. In a private local terminal run python scripts/vk_worker.py --login. Enter the
   phone number, code and optional two-step password at the hidden prompts.
   The worker pins the bot identity and reports whether inline search is advertised.
   Keep ~/.kyron-vk private and persistent. Its Telegram session gives account access.
   Revoke it from Telegram Settings → Devices if the host is lost. Sign in again
   only if the session expires or is revoked.
3. Use the supplied Play Test Supabase project (`pefbjatktmznwajqehtm`) and its
   dedicated private `kyron-vinyl` bucket. Set `SUPABASE_URL` to
   `https://pefbjatktmznwajqehtm.supabase.co` and `KYRON_VK_HOST` to
   `pefbjatktmznwajqehtm.supabase.co` on the API, worker and Flutter build (via
   `--dart-define`). The API rejects mismatched project origins before it can
   send the service-role key to storage.
   Set KYRON_VK_SETUP=true on the pinned Play Test API. The API uses its
   existing server credential for storage and signs one immutable upload path
   per approved pending clip. The worker needs no Supabase key. On a test
   deployment set KYRON_VK_PROBE=true to upload one second of silence,
   sign a read, compare bytes and delete it. Disable the probe after verification.
   Set KYRON_VK_API on the worker
   to the HTTPS API origin without a trailing slash. Supply a shared, randomly
   generated KYRON_VK_WORKER_TOKEN of at least 32 characters to worker and API.
4. Set KYRON_VK_MUSIC=true and exactly one music mode on the API. The original
   static mode remains supported: set KYRON_VK_CATALOGUE to the JSON array from
   the approved rights inventory. Each row needs immutable integer id
   (1000–99999999), Telegram documentId (decimal string), title, artist, credit,
   licenseId, expiresAtMs and worldwideInteractive=true. Existing prepared rows
   may include sha256 and bytes. Omit both to enqueue automatic preparation.

   For Play Test discovery without a pre-populated catalogue, set
   KYRON_VK_ON_DEMAND=true, KYRON_VK_SUBLICENSE_ID to the sublicense identifier,
   and KYRON_VK_SUBLICENSE_EXPIRES_AT_MS to its Unix expiry in milliseconds.
   Leave KYRON_VK_CATALOGUE empty. Search results from the pinned
   @vkmusic_bot worker are registered for 30 minutes, assigned a stable VK ID,
   and queued for preparation when selected. The worker fetches only the exact
   Telegram document returned by discovery; after clipping and digest
   verification, the API promotes it to a private signed playback object.

   Only enable on-demand mode when the sublicense covers copying, hosting,
   synchronization with posts, editing, scratching and worldwide playback.
   The API does not infer rights from a title or Telegram result. Do not enable
   this mode in the public catalogue build; it is limited to Play Test preview.

5. Run python scripts/vk_worker.py under a supervisor using the same OS account
   and home directory as setup. Run tests with cd scripts and python -m unittest
   test_vk_worker. Never expose the worker directory or put it in source control.

### Behavior and limits

The worker polls POST /internal/vk/poll. Searches prioritize pending approved
matches. In static mode the worker also prepares the inventory in the background;
in on-demand mode a selected discovery result creates the pending job. Only
catalogue or user-search terms and artists are queried. For explicit Play Test VK
discovery, the picker discloses that submitting a term sends it to @vkmusic_bot. The authenticated
API queues just the term and a random request ID, never the Kyron account.
One worker long polls /internal/vk/discover and returns metadata to
/internal/vk/results. Search results are cached in process for 60 seconds.
Search does not fetch audio. Static mode returns only prepared inventory rows;
on-demand mode returns metadata immediately and enables selection while the exact
document is being prepared. Playback becomes available only after the worker has
uploaded and the API has verified the private object. Discovery requires the
updated worker.
Inline results must expose the exact approved Telegram document. If inline mode
is unavailable, only previously received unprotected audio from the pinned bot
is eligible. No chat messages are sent or buttons clicked. Unsupported results
remain unavailable and retry after five minutes. Telegram flood waits take priority.

Only successfully uploaded static clips become searchable in static mode. On-demand
metadata is cached in memory for 30 minutes and is not a licensing database; repeat
the search after an API restart. The API queue is in memory and repopulates static
jobs from worker receipts after an API restart. Keep receipts with the storage
project. A lost receipt after upload can require storage reconciliation because
overwrites are disabled. On-demand discovery does not grant rights; its sublicense
configuration is the controlling rights gate.

The API issues 90-second signed links. v6:<id>:<offset>:<lyrics flag> is stored
on the post. Independent lyric grants use v6:<id> in KYRON_SYNCED_LYRICS.
Revoke via KYRON_DISABLED_TRACKS=vk:1001 or disable the provider. Delete objects
for urgent takedowns. Already buffered playback cannot be recalled.

### Prepare-request flow (Play Test)

Discovery returns metadata only. In on-demand mode a hit that is not yet
prepared is returned as search-only with its stable VK `id` and
`pending: true` (never the Telegram `documentId`). Tapping **Prepare** in the
picker calls authenticated `POST /feed/music/vk/prepare {id}`, which
prioritizes that exact document in the worker queue and reports
`{state: "pending"}` or `{state: "ready"}`. The picker polls the same endpoint
(bounded, ~2 minutes) and promotes the row via the VK provider search once
ready. Playback and posting remain gated: `resolve` signs only verified ready
objects, and post validation (`checkMusic`) rejects `v6:` ids that are not
ready. Rights stay environment-driven (`KYRON_VK_SUBLICENSE_ID`,
`KYRON_VK_SUBLICENSE_EXPIRES_AT_MS`); nothing is hardcoded in the client.
Static-catalogue rows follow the same path once their worker upload is
verified and persisted as a reference.

### Authenticated delivery worker on Render (unattended)

The file-session login flow (`vk_worker.py --login`) cannot run unattended:
Render has no interactive terminal, so the old container idled forever
waiting for `bot-id`. The worker now bootstraps from a StringSession:

1. Once, locally in a private terminal, mint a session with a dedicated
   Telegram account: `TG_API_ID=... TG_API_HASH=... python scripts/vk_session.py`.
   It prints `BOT_ID` and `TG_WORKER_SESSION`. Never paste codes/passwords
   into chat, CI, or git.
2. Create/apply the `kyron-play-test-music` worker from
   `infra/render-vk.yaml` (Docker, `scripts/Dockerfile.vk`, branch
   `kyron-play-test`, persistent `/data` disk, health check `/healthz`).
   Set `KYRON_VK_WORKER_TOKEN` (same value as the API, >= 32 chars),
   `KYRON_VK_HOST`, `TG_API_ID`, `TG_API_HASH`, `TG_WORKER_SESSION`, and
   `TG_SEARCH_BOT_ID` (the printed BOT_ID) in the dashboard.
3. The container verifies Telegram authorization (`vk_worker.py --check`)
   before entering its loops, runs discovery + preparation as supervised
   tasks with capped-backoff reconnects and flood-wait handling, writes
   heartbeats to `/data/health.jsonl`, and serves `/healthz` (200 fresh,
   503 stale) via `scripts/vk_health.py`.
4. Verify from the API side with the worker token:
   `POST /internal/vk/status {}` -> `{polling, discovering, last*At}`.
   `polling`/`discovering` turn true within ~2 minutes of a healthy worker.
   Then smoke-test catalogue playback: VK search -> Prepare -> playable ->
   attach to a post.

If the session is revoked or expires, the worker logs `unauthorized` and
exits; mint a fresh StringSession (step 1), update `TG_WORKER_SESSION` in
Render, and redeploy. Revoke lost sessions in Telegram Settings -> Devices.

### Optional Render pilot

After this PR lands on kyron-play-test, deploy infra/render-vk.yaml separately.
It provisions paid compute and a 1 GB persistent disk. Auto-deploy is off.
Configure the API and private bucket first. Provide the worker settings through
Render's secret fields. Never upload or copy the phone session. The process
waits for an independent login. In a private interactive worker shell run
`cd /worker && gosu worker env HOME=/data python vk_worker.py --login`
as root, or omit gosu worker if already logged in as worker. Use a dedicated
Telegram account and hidden prompts only. Do not enter credentials in build
commands, logs, or chat. After login confirm the API accepts authenticated
polls and test with a cleared recording before enabling the client.
For shutdown, disable the provider, revoke the worker session in Telegram
Devices, rotate the worker token, and deprovision unused paid resources.
