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

## Automatic VK Music Bot worker (embedded in the Play Test backend)

The delivery worker runs **inside the existing Play Test API service** as a
supervised Python child process (`src/modules/feed/vk-embedded-worker.ts` +
`scripts/vk_embedded_worker.py`, shipped in the API Docker image alongside
Python, Telethon and ffmpeg). There is no separate worker service and no cron
job; additional hosting cost is $0. The API process stays authoritative: jobs
come only from its rights-gated queues, the child returns clipped bytes over
IPC, and the API signs the upload, downloads the object back and verifies
size + SHA-256 before anything becomes playable. Receipts persist in the
`KyronVkReference` table, so readiness survives restarts and pending jobs are
re-served automatically after an interruption. The child restarts itself with
capped backoff; an unauthorized Telegram session fails fast with one clear log
line. Set `KYRON_VK_EMBEDDED_WORKER=false` to disable it without a code change.
Its Telegram account is separate from Kyron users. No Telegram login,
password, code or session belongs in chat, CI, or the APK.

### Private setup

1. Use a dedicated Telegram account. Obtain application credentials through
   https://my.telegram.org/apps and set TG_API_ID and TG_API_HASH privately on
   the Play Test API service. The embedded worker and the hosted metadata
   search share one StringSession, `TG_SEARCH_SESSION`, plus the pinned
   `TG_SEARCH_BOT_ID`. On the Play Test service all five variables are already
   present, so no new secret is needed to activate catalogue retrieval.
2. If the session ever needs minting or refreshing, do it once in a private
   local terminal (see `scripts/vk_session.py`) and paste only the resulting
   StringSession into the service's `TG_SEARCH_SESSION`. Revoke it from
   Telegram Settings → Devices if it leaks. The worker pins the bot identity
   to `TG_SEARCH_BOT_ID` and refuses to run against any other bot.
3. Use the supplied Play Test Supabase project (`pefbjatktmznwajqehtm`) and its
   dedicated private `kyron-vinyl` bucket. Set `SUPABASE_URL` to
   `https://pefbjatktmznwajqehtm.supabase.co` and `KYRON_VK_HOST` to
   `pefbjatktmznwajqehtm.supabase.co` on the API and the Flutter build (via
   `--dart-define`). The API rejects mismatched project origins before it can
   send the service-role key to storage.
   Set KYRON_VK_SETUP=true on the pinned Play Test API. The API uses its
   existing server credential for storage and signs one immutable upload path
   per approved pending clip. The embedded child needs no Supabase key. On a test
   deployment set KYRON_VK_PROBE=true to upload one second of silence,
   sign a read, compare bytes and delete it. Disable the probe after verification.
   Keep KYRON_VK_WORKER_TOKEN (>= 32 chars) on the API for the authenticated
   `/internal/vk/*` endpoints, which an external worker can still use.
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
   @vkmusic_bot are registered for 30 minutes, assigned a stable VK ID, and
   queued for preparation when selected. The embedded worker fetches only the
   exact Telegram document returned by discovery; after clipping and digest
   verification, the API promotes it to a private signed playback object.

   Only enable on-demand mode when the sublicense covers copying, hosting,
   synchronization with posts, editing, scratching and worldwide playback.
   The API does not infer rights from a title or Telegram result. Do not enable
   this mode in the public catalogue build; it is limited to Play Test preview.

5. Nothing else to run: the API starts and supervises the embedded worker at
   boot. Run tests with `cd api && npx jest src/modules/feed/vk-embedded-worker.spec.ts`
   and `cd scripts && python -m unittest test_vk_worker`.

### Behavior and limits

The embedded worker takes jobs from the same in-process queue the external
worker used to poll (`pollVk`). Searches prioritize pending approved matches.
In static mode it also prepares the inventory in the background; in on-demand
mode a selected discovery result creates the pending job. Only catalogue or
user-search terms and artists are queried. For explicit Play Test VK
discovery, the picker discloses that submitting a term sends it to @vkmusic_bot.
The API queues just the term and a random request ID, never the Kyron account.
Metadata search runs through the hosted one-shot helper (`vk_search.py`) and
results are cached in process for 60 seconds. Search does not fetch audio.
Static mode returns only prepared inventory rows; on-demand mode returns
metadata immediately and enables selection while the exact document is being
prepared. Playback becomes available only after the upload and the API's
digest verification. The authenticated `/internal/vk/poll|discover|results|upload`
endpoints remain for an optional external worker, but none is required.
Inline results must expose the exact approved Telegram document. If inline mode
is unavailable, only previously received unprotected audio from the pinned bot
is eligible. No chat messages are sent or buttons clicked. Unsupported results
remain unavailable and retry after five minutes. Telegram flood waits take priority.

Only successfully uploaded static clips become searchable in static mode. On-demand
metadata is cached in memory for 30 minutes and is not a licensing database; repeat
the search after an API restart. Prepared objects persist in the private bucket
and their receipts in the database, so they survive restarts; only unprepared
discovery hits need a repeat search. On-demand discovery does not grant rights;
its sublicense configuration is the controlling rights gate.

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
Static-catalogue rows follow the same path once their upload is
verified and persisted as a reference.

### Verifying the embedded worker on Render

Boot logs show `VK delivery worker connected (embedded)` once Telegram
authorization and the bot pin pass. Verify from the API side with the worker
token: `POST /internal/vk/status {}` -> `{polling, embedded:{ready, ...}}`.
`polling` is true when the embedded worker is connected. Then smoke-test
catalogue playback: VK search -> Prepare -> playable -> attach to a post.

If the session is revoked or expires, the worker logs `unauthorized` once and
stops asking Telegram; mint a fresh StringSession (step 2 above), update
`TG_SEARCH_SESSION` on the Play Test API service, and redeploy. Revoke lost
sessions in Telegram Settings -> Devices.

### Superseded: separate Render worker service

`infra/render-vk.yaml`, `scripts/Dockerfile.vk`, `scripts/vk_start.sh` and
`scripts/vk_health.py` describe the earlier standalone-worker deployment. It
is **deprecated and must not be applied**: the chosen architecture is the
embedded worker above, on the existing free web service, at $0 additional
hosting cost. The standalone `scripts/vk_worker.py` remains only as a local
debugging/login helper; production preparation runs in-process.
For shutdown, disable the provider, revoke the worker session in Telegram
Devices, and rotate the worker token.
