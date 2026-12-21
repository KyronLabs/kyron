# Android music-post preview

Use a disposable test database and the test API. Apply the new nullable Post.music migration with the usual Prisma migration workflow. Set `KYRON_MUSIC_PREVIEW=true` on the test API only. From app run `flutter run --dart-define=KYRON_MUSIC_PREVIEW=true` against that API. The switch is off by default. Existing releases cannot render music-only posts, so keep production disabled.

Each post stores one versioned reference to a bundled instrumental. The fields in `v1:0:15:1` represent the catalogue version, track index, start second and timed text flag. The clip lasts 30 seconds. Both tracks run for 45 seconds. The first has sample text for layout and timing tests. Neither is a commercial song. Keep the version and indices stable for existing posts. Never accept an arbitrary media URL through this field.

## Review

1. Open Post and tap Music beside Video. Search for Sea glass. Only Last bus to Osu should show LYRICS.
2. Select Last bus to Osu, enable lyrics, move the clip start to 15 seconds and save a draft. Reopen and verify the same start time and text setting.
3. Post with no caption. Check the pending post, retry after a network interruption and refresh the feed. The attachment should stay intact.
4. Tap play. Hold the exposed record, drag both ways and release. Check the lyric line and resume position. Repeat while paused. Confirm that scrolling the record fully off screen, leaving the app and receiving a call stop audible playback.
5. Check a second account on a supported test build. Do not enable the feature on mixed public versions.

## Checks

Run `sh tool/check_vinyl.sh` with Java 21 and `flutter test test/music_persistence_test.dart test/vinyl_preview_test.dart`. To reproduce the UI captures use `flutter test test/render_vinyl.dart --dart-define=KYRON_MUSIC_PREVIEW=true --dart-define=shots=/tmp/kyron-vinyl`. That render uses simulated transport state to capture a reproducible playback position.

For commercial recordings, verify clip distribution, waveform access, reversible PCM manipulation, cover artwork and timed lyric permissions by territory before adding a catalogue adapter. No third-party client or YouTube stream extraction is used.
