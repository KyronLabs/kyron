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
