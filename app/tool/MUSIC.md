# Internal Android audio

[Carefree](https://incompetech.com/music/royalty-free/?isrc=USUAN1400037) and [Monkeys Spinning Monkeys](https://incompetech.com/music/royalty-free/?isrc=USUAN1400011) by Kevin MacLeod (incompetech.com), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Converted to mono PCM, trimmed and available for interactive scratching. Kyron supplies the sleeve artwork.

Run `sh tool/prepare_music.sh` from app on Ubuntu with ffmpeg and python3-numpy installed. Use a clean checkout for public releases. Recordings 0 and 1 use VinylTransport synthesis. Recording 0 adds synthetic speech from Flite. Never reuse a recording ID. Update the waveform amplitudes, duration limits, attribution and API allowlist when adding a recording. Only worldwide licensed recordings are supported.
