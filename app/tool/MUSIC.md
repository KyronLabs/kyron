# Internal Android audio

[Carefree](https://incompetech.com/music/royalty-free/?isrc=USUAN1400037) and [Monkeys Spinning Monkeys](https://incompetech.com/music/royalty-free/?isrc=USUAN1400011) by Kevin MacLeod (incompetech.com), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Converted to mono PCM, trimmed and available for interactive scratching. Kyron supplies the sleeve artwork.

Run `sh tool/prepare_music.sh` from app on Ubuntu with ffmpeg and python3-numpy installed. Use a clean checkout for public releases. Recordings 0 and 1 use VinylTransport synthesis. Recording 0 adds synthetic speech from Flite. Never reuse a recording ID. Update the waveform amplitudes, duration limits, attribution and API allowlist when adding a recording. Only worldwide licensed recordings are supported.

## Public catalogue preparation

Recording 4 is [Auld Lang Syne, sung by Bautsch](https://commons.wikimedia.org/wiki/File:AuldLangSyne.ogg). The performer released the recording under [CC0](https://creativecommons.org/publicdomain/zero/1.0/). Traditional song associated with Robert Burns. The first 42 seconds are converted to mono PCM. Words were transcribed and timed manually for this recording.

For an isolated Android candidate run `sh tool/prepare_music.sh catalogue` in a clean app checkout. Set only `KYRON_MUSIC_CATALOGUE=true` in both the candidate Dart defines and candidate API environment. Never enable both music flags. The bundled public allowlist includes only recording 4. Server recordings are separate. Neither flag is enabled by default. Disable selection and new posts with `KYRON_DISABLED_TRACKS=4`. Bundled recordings remain playable on existing devices. Do not bundle recordings that require remote revocation.

Before expanding beyond this allowlist verify recording, composition, lyrics, artwork, territories, editing, scratching, offline storage and social sharing permissions for each recording version. Contract-restricted recordings require server checks at playback, expiring access and provider-specific usage reporting. Keep provider secrets on the API. Never infer licensed coverage from a matching title or a preview URL.

LyricTimeline uses absolute milliseconds and end-exclusive UTF-16 ranges. Validate the recording version before ingest. Use line LRC for line timing, enhanced LRC for tagged segments, and explicit spans for syllables, characters or phrases. Untimed text must be an approved static excerpt. Do not fabricate karaoke timing.

## Hosted audio

The authenticated routes GET /feed/music/providers/:provider and GET /feed/music/providers/:provider/:id return metadata. Only commons is registered. An adapter implements MusicProvider.search and resolve. The mobile delivery adapter allows only explicitly supported hosts. Never use the authenticated API client for external audio. Internet Archive is disabled pending explicit delivery permissions.

The release catalogue uses pinned Commons page IDs and file SHA-1s. Start with Smells Like Rain (175246889). Review recording, work, contributors, editing and distribution permissions before adding entries to approved in commons-music.ts. Do not repoint an existing ID. Preview-only builds with the matching preview API can additionally search a shared sample of CC0 candidates. Search terms stay inside Kyron. Cache discovery metadata for 15 minutes in memory. See [Commons delivery guidance](https://commons.wikimedia.org/wiki/Commons:HOTLINK) and [Internet Archive terms](https://archive.org/about/terms). Do not publish preview-only IDs to production. KYRON_DISABLED_TRACKS disables numeric IDs across sources.

v4:<Commons page ID>:<offset> uses the existing 16-character column. The adapter rechecks metadata at selection lookup, publication and playback. Files are capped at 8 MiB, limited to Ogg, MP3 or FLAC and checked against the current Commons file digest on Android. No provider audio or PCM is stored on the API. The device downloads the compressed file into memory and decodes at most 60 seconds. Data use can exceed the clip duration. Missing and changed files fail closed. Legacy v3 IDs continue to use the existing PCM endpoint. No external lyrics are inferred.

For device testing, use a music-enabled Android build and matching API. Search for Smells Like Rain. Preview, cancel, reopen, scrub and scratch. Publish a post and reply, reopen after restarting the app, and check Recently used. Repeat with the page ID disabled and verify old v3 posts still work. Monitor network traffic to confirm only metadata reaches Kyron and no Kyron credentials reach the media host.
