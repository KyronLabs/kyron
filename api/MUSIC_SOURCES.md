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

## VK Music Bot operator bridge

This is an opt-in import workflow. No listener query or Telegram session is sent to
Kyron. Search runs over the reviewed catalogue. A Telegram result alone does not
grant permission to publish a clip.

1. On a trusted operator machine install FFmpeg and Telethon==1.42.0. Supply
   TG_API_ID, TG_API_HASH, VK_OPERATOR_SESSION (Telethon StringSession) and
   VK_BOT_ID (independently verified numeric ID for @vkmusic_bot) via a secret
   manager. Never put a Telegram session in the app, CI or Kyron API.
2. Run python scripts/vk_music.py --search "title" for existing audio messages.
   Optional --inline "title" sends the search to Telegram if supported. Choose a
   result in Telegram first. The importer reads audio received from the pinned bot.
3. For a recording approved for redistribution, synchronization with posts, editing,
   playback and scratching worldwide, prepare local grant JSON with messageId (integer),
   documentId (string), immutable id (1000–99999999), title, artist, credit,
   licenseId, expiresAtMs and worldwideInteractive set to true. Never reuse IDs.
   Run python scripts/vk_music.py --grant grant.json for an in-memory conversion check.
4. Use a dedicated external Supabase project with a private kyron-vinyl bucket.
   Supply KYRON_VK_HOST (project hostname only) and an upload-only KYRON_VK_UPLOAD_KEY
   to the operator. Add --upload to store the authorized 60-second clip once.
   Use separate credentials for playback signing. Do not enable public bucket access.
5. Set the API's KYRON_VK_CATALOGUE to a JSON array of the returned upload rows,
   KYRON_VK_STORAGE_KEY to the server-only signing credential, KYRON_VK_HOST to
   the same host and KYRON_VK_MUSIC=true. Enable one music mode. Compile Android
   with --dart-define=KYRON_VK_HOST=<project-ref>.supabase.co. No keys go in Flutter.
   Selection format is v6:<id>:<offset>:<lyrics flag>. Optional synchronized grants
   use v6:<id> in KYRON_SYNCED_LYRICS, timed relative to the start of the clip.
6. Revoke with KYRON_DISABLED_TRACKS=vk:1001 or disable the provider. Existing
   links last up to 90 seconds. Remove the object for urgent takedowns. Playback
   already buffered in memory cannot be recalled.
