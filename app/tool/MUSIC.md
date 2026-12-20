# Internal Android audio

[Carefree](https://incompetech.com/music/royalty-free/?isrc=USUAN1400037) and [Monkeys Spinning Monkeys](https://incompetech.com/music/royalty-free/?isrc=USUAN1400011) by Kevin MacLeod (incompetech.com), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Converted to mono PCM, trimmed and available for interactive scratching. Kyron supplies the sleeve artwork.

Run `sh tool/prepare_music.sh` from app on Ubuntu with ffmpeg and python3-numpy installed. Use a clean checkout for public releases. Recordings 0 and 1 use VinylTransport synthesis. Recording 0 adds synthetic speech from Flite. Never reuse a recording ID. Update the waveform amplitudes, duration limits, attribution and API allowlist when adding a recording. Only worldwide licensed recordings are supported.

## Public catalogue preparation

Recording 4 is [Auld Lang Syne, sung by Bautsch](https://commons.wikimedia.org/wiki/File:AuldLangSyne.ogg). The performer released the recording under [CC0](https://creativecommons.org/publicdomain/zero/1.0/). Traditional song associated with Robert Burns. The first 42 seconds are converted to mono PCM. Words were transcribed and timed manually for this recording.

For an isolated Android candidate run `sh tool/prepare_music.sh catalogue` in a clean app checkout. Set only `KYRON_MUSIC_CATALOGUE=true` in both the candidate Dart defines and candidate API environment. Never enable both music flags. The public allowlist currently includes only recording 4. Neither flag is enabled by default. Disable selection and new posts with `KYRON_DISABLED_TRACKS=4`. Bundled recordings remain playable on existing devices. Do not bundle recordings that require remote revocation.

Before expanding beyond this allowlist verify recording, composition, lyrics, artwork, territories, editing, scratching, offline storage and social sharing permissions for each recording version. Contract-restricted recordings require server checks at playback, expiring access and provider-specific usage reporting. Keep provider secrets on the API. Never infer licensed coverage from a matching title or a preview URL.

LyricTimeline uses absolute milliseconds and end-exclusive UTF-16 ranges. Validate the recording version before ingest. Use line LRC for line timing, enhanced LRC for tagged segments, and explicit spans for syllables, characters or phrases. Untimed text must be an approved static excerpt. Do not fabricate karaoke timing.

## Wikimedia Commons catalogue

The API searches Wikimedia Commons audio and admits only CC0 or public-domain files with a duration of at least 30 seconds. Files marked as needing license review, MIDI files, and other licenses are excluded. The server stores the stable Commons page ID in `v4:<page-id>:<offset>` attachments; lyrics are not enabled for these recordings. Playback normalises the source to the same padded 60-second mono PCM used by bundled recordings and caches it under `KYRON_COMMONS_MUSIC_CACHE` (or the system temporary directory). License metadata is rechecked at publication and playback, and `KYRON_DISABLED_TRACKS` can revoke a page ID.
