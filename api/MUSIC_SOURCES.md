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
3. Use a dedicated private Supabase bucket kyron-vinyl. Set KYRON_VK_HOST to the
   same project hostname on the worker, API and Flutter build (via --dart-define).
   Set KYRON_VK_SETUP=true on the pinned Play Test API. The API uses its
   existing server credential for storage and signs one immutable upload path
   per approved pending clip. The worker needs no Supabase key. On a test
   deployment set KYRON_VK_PROBE=true to upload one second of silence,
   sign a read, compare bytes and delete it. Disable the probe after verification.
   Set KYRON_VK_API on the worker
   to the HTTPS API origin without a trailing slash. Supply a shared, randomly
   generated KYRON_VK_WORKER_TOKEN of at least 32 characters to worker and API.
4. Set KYRON_VK_MUSIC=true and exactly one music mode on the API. Set
   KYRON_VK_CATALOGUE to the JSON array from the approved rights inventory.
   Each row needs immutable integer id (1000–99999999), Telegram documentId
   (decimal string), title, artist, credit, licenseId, expiresAtMs and
   worldwideInteractive=true. Only provision recordings cleared for copying,
   hosting, synchronization with posts, editing, scratching and worldwide playback.
   Existing prepared rows may include sha256 and bytes. Omit both to enqueue
   automatic preparation. No messageId or per-track command is required.
5. Run python scripts/vk_worker.py under a supervisor using the same OS account
   and home directory as setup. Run tests with cd scripts and python -m unittest
   test_vk_worker. Never expose the worker directory or put it in source control.

### Behavior and limits

The worker polls POST /internal/vk/poll. Searches prioritize pending approved
matches. The worker also prepares the inventory in the background. Only catalogue
titles and artists are queried. For explicit Play Test VK discovery, the picker
discloses that submitting a term sends it to @vkmusic_bot. The authenticated
API queues just the term and a random request ID, never the Kyron account.
One worker long polls /internal/vk/discover and returns metadata to
/internal/vk/results. Search results are cached in process for 60 seconds.
Search does not fetch audio. Only exact matches to currently available
approved recordings can be selected. Discovery requires the updated worker.
Inline results must expose the exact approved Telegram document. If inline mode
is unavailable, only previously received unprotected audio from the pinned bot
is eligible. No chat messages are sent or buttons clicked. Unsupported results
remain unavailable and retry after five minutes. Telegram flood waits take priority.

Only successfully uploaded clips become searchable. Repeat a search after a cold
import. The API queue is in memory and repopulates from worker receipts after an
API restart. Keep receipts with the storage project. A lost receipt after upload
can require storage reconciliation because overwrites are disabled. This pilot
supports 250 inventory entries and does not discover or grant licensing rights.

The API issues 90-second signed links. v6:<id>:<offset>:<lyrics flag> is stored
on the post. Independent lyric grants use v6:<id> in KYRON_SYNCED_LYRICS.
Revoke via KYRON_DISABLED_TRACKS=vk:1001 or disable the provider. Delete objects
for urgent takedowns. Already buffered playback cannot be recalled.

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
