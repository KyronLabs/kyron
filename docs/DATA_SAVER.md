# Data saver

Research for a data-saver system: where Kyron's bytes actually go, what the
server and the OS each offer, and a phased plan. Written before any
implementation, on purpose — the shape of the fix depends on which of these
findings hold. File and line references were verified against
`kyron-play-test` at `b467113` (media pipeline and preferences untouched by
the two preceding UI PRs).

## Where the data goes today

The app loads media at 47 distinct image sites (`Image.network` /
`NetworkImage`): avatars across roughly twenty screens and widgets
(`thread_screen`, `post_card`, `account_avatar`, `notification_item`, ...),
feed media (`media_grid.dart:146`), the media viewer, link preview cards
(`link_preview_card.dart:54`), story pills, the video feed, chat wallpaper,
the GIF picker, and the inline video poster (`inline_video.dart:549`).
There is no `cached_network_image` and no other HTTP disk cache anywhere in
the project. The single `precacheImage` call warms a bundled asset, not a
network one.

What the server stores and serves, per type:

| Media type | Upload cap | What is stored | Displayed at |
|:--|:--|:--|:--|
| Feed images | a few MB | Original bytes, untouched — no image pipeline exists | grid cells, `cacheWidth` decode only |
| Avatars | size/MP check only (`profile.service.ts:492`) | Full original photo | 24–56 px circles |
| Video | 25 MB (`media.service.ts:85`) | One rendition: ≤1280p, ≤2.5 Mbps, CRF 24 (`transcode.service.ts:64-68`), plus a 1280 w poster (~42 KB) | inline player |
| GIFs | 12 MB | Full Giphy file; `previewUrl` is parsed (`gif_search.dart:57`) but only `full.url` is stored | chat bubbles |
| Link cards | — | Fetched client-side (`link_card_reader.dart`), rendered via `MemoryImage` | card thumb |

Three leaks stand out.

**Avatars.** A 4-megapixel phone photo is 2–4 MB. It is downloaded whole to
render a 28 px circle, across every feed and thread. This is almost
certainly the largest single consumer.

**No persistent cache.** `Image.network` keeps only Flutter's in-memory
cache. Every app restart and most widget remounts refetch everything from
the network. Bytes are paid for twice.

**`cacheWidth` is decode-only.** `media_grid.dart:146` passes `cacheWidth`,
which shrinks the decoded bitmap in RAM — the network still carries the
full original file. It saves memory, not data.

Also worth noting: link card images are fetched client-side, outside the
server's control, so any server-side fix must account for them
separately.

## What the OS offers for free

**Android.** `ConnectivityManager.getRestrictBackgroundStatus()` returns
`ENABLED`, `WHITELISTED`, or `DISABLED` for the system Data Saver;
`isActiveNetworkMetered` reports whether the current network counts
against a cap. An "Auto" mode can defer heavy media whenever the OS says
data is restricted or the network is metered.

**iOS 13+.** `URLSessionConfiguration.allowsConstrainedNetworkAccess` and
`NWPath.isConstrained` expose Low Data Mode on the same principle.

**Telegram's shape** (the model this project is following) is not magic:
a Data Saver toggle, per-network auto-download rules (Wi-Fi: everything;
mobile data: less; roaming: nothing), and an upload-quality setting. A
policy layer over per-network thresholds — which maps one-to-one onto what
Kyron can build.

## The server is the missing lever

The most valuable change is not in the app. **Supabase Storage Image
Transformations** (verified against the docs):

- Requested through the storage client:
  `getPublicUrl('bucket/image.jpg', transform: TransformOptions(width: 500))`
  serves `/storage/v1/render/image/public/bucket/image.jpg?width=500` — a
  deterministic URL with **automatic WebP/AVIF content negotiation** per
  client.
- Limits: source ≤ 50 MB / 110 MP; width and height 1–2500; `resize`
  contain or cover; `quality` 1–100; optional forced `format`.
- **Pricing**: billed per *distinct origin image transformed* per billing
  month — 100 free per project, then **$5 per 1,000** (package
  granularity), up to ~20 transform variants per image. Requires the
  **Pro plan** and the Storage → Settings toggle, off by default.
- **Caching**: transformed URLs are CDN-edge-cached when **Smart CDN** is
  enabled; the cache lifetime also governs signed URLs and transformed
  images, invalidated on object delete.

One `?width=200&quality=60` URL for every avatar is roughly a 97 % byte
reduction at the exact point where the original is absurd. Cost risk is
bounded — distinct images, not requests — and Smart CDN keeps repeat views
free.

Transformations are image-only. Video and GIFs go through the encode
queue instead.

## Video and GIFs

The current clip pipeline produces a single rendition. Two paths:

- **Cheap**: add a 480p ~600 kbps variant in `transcode.service.ts`; the
  queue (`media-queue.service.ts`, `media-worker.service.ts`) already
  exists to hang it on. The client picks a variant by policy. Roughly 4×
  less data per clip, about a day of work.
- **Proper**: an HLS ladder with adaptive bitrate. `video_player` supports
  HLS natively on Android (ExoPlayer) and iOS, and the player adapts to
  bandwidth on its own. But short-clip HLS has higher startup overhead,
  `video_player` gives no ExoPlayer tuning on iOS, and it doubles server
  work. Not now; revisit if watch time justifies it.

GIFs: Giphy's `previewUrl` (fixed-width downscaled MP4/WebP) is already
parsed in `gif_search.dart:57`. Having the picker preview the small
variant and send the full URL only on send is a pure win with no protocol
change.

## Options

| Option | Bytes saved | Cost | Risk | Verdict |
|:--|:--|:--|:--|:--|
| A. Tap-to-load (blur placeholder until tapped) | Whole downloads skipped | App-only | UX friction; needs placeholder art | Core of data saver |
| B. Supabase renditions (avatars @96 px, thumbs @~400 px, `quality=60`) | ~70–95 % per image | $5/1k distinct images/month + Pro plan | Pricing scales with new uploads; Smart CDN mitigates | Biggest structural fix |
| C. 480p video variant | ~4× per clip | Queue change only | Trivial | Cheap, do it |
| D. GIF preview-then-full | Picker bytes ~90 % down | App-only | Trivial | Do it |
| E. Persistent disk cache (`cached_network_image`) | Eliminates refetches | One dependency | None serious on mobile | Benefits everyone, always on |
| F. Auto mode from OS Data Saver / metered state | Context-aware | Small platform work | Android/iOS divergence | Third toggle state: Off / On / Auto |
| G. HLS/ABR ladder | Adaptive | Large, server + client | Over-engineering today | Park |

## Phased plan

**Phase 0 — groundwork, app-only, no visible change.** Swap the hot paths
(`media_grid`, avatars, `media_viewer`, link cards, story pills, GIF
picker) to a cached image wrapper. Add a `MediaPolicy` singleton reading
the existing `dataSaver` preference (`preferences_provider.dart:22`, set
via `setDataSaver`, currently consumed only by `inline_video.dart:330`)
plus OS metered/restricted state. This alone stops the refetch bleed.

**Phase 1 — data-saver semantics.** With the toggle on: avatars render
initials or fallbacks, feed images render a blur placeholder with
tap-to-load, inline videos require a tap, GIFs use the preview URL. The
Settings copy (`settings_screen.dart:613-625`) is rewritten — the current
`ui_settings_autoplay_help` only describes autoplay.

**Phase 2 — server renditions.** Enable Supabase transforms and plumb
`render/` URLs for avatars and grids at `width=200&quality=60`. This is
where bytes per feed drop for *everyone*, not only data-saver users.

**Phase 3 — video and Auto.** The 480p rendition, then an Auto state
honoring Android Data Saver and iOS Low Data Mode.

## Summary

Today Kyron downloads original full-size bytes for every avatar and every
feed image, twice — there is no disk cache, no server-side image
pipeline, and the existing `dataSaver` flag silences one video player.
Phases 0–1 are app-only and free. Phase 2 costs Supabase money and is the
one that fixes the root cause.
