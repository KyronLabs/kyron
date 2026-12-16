# Re-encoding clips off the request

Uploading a clip used to mean waiting for ffmpeg. The request handler probed
the file, cut a poster, re-encoded it, and only then answered — so somebody
posting a 4K clip from their phone watched a spinner for the whole encode.

The upload now stores the clip and answers. Re-encoding happens afterwards, on
a queue, and writes a smaller file back over the same path. The poster moved
to that queue too: the composer's own still rides along in the same request
and covers the first seconds, and the worker later replaces it with a frame
cut from the clip that was actually stored.

## What the request still does

Probe. It is quick, and the response has to carry what it produces -- the
clip's shape and how long it runs. The poster is no longer the request's
to cut: the client's still is stored beside the clip at `path.poster.jpg`
and its URL is what the response hands back as `thumbnailUrl`, so the feed
has a picture the moment the upload lands.

What the request used to wait for, when probe and poster were both its job --
measured on a 10-second 3840×2160 clip, 17.7 MB, on a four-core machine:

| | |
|:--|--:|
| `prepare()` -- probe + poster, what the request used to wait for | **388 ms** |
| `reencode()` -- what moved to the queue | 4771 ms |
| Request before the queue | 5159 ms |

Those numbers were taken before the poster moved. The request now waits for
the probe alone, which is the cheaper half of what `prepare()` did; restate
both for your own machine with:

```
npx ts-node scripts/measure-media-request.ts
```

It renders the same synthetic clip and times each half. A real phone clip
encodes slower than a synthetic one, which makes the gap wider, not
narrower.

## What the queue does

`MediaJob` is a table. A row says a stored clip is owed work -- a poster, a
re-encode, or both; the worker claims one at a time, fetches the bytes from
storage, and first cuts a poster: one frame from the clip, written over
`path.poster.jpg`, the same file the client's still was stored at in the
upload. Where the composer could send a still, these bytes replace it with a
frame from the clip that was actually stored; where it could not, this is the
only picture the clip will ever have. The worker then re-encodes what the
probe says is worth it and writes the result back **over the same path**.

Both writes land behind URLs handed out before any of this ran -- the clip's
own URL, already inside somebody's post, and the poster's, already the
`thumbnailUrl` the upload response carried. The bytes behind them improve and
nothing else has to change. No row to update, no second URL, no window where
a post points at a file that does not exist yet.

One honest exception: a clip uploaded with no still can only gain its poster
from the queue, and the worker finds the post's `Media` row by the clip's
URL. If the post row does not exist yet when the job runs, there is nothing
to fill and the clip keeps `thumbnailUrl` empty -- the same outcome a server
without ffmpeg has always had.

A table rather than a promise in memory: the work takes tens of seconds, so a
deploy lands in the middle of one regularly. Held in memory that work would
vanish with nothing recording that it had, and the clip would keep its upload
bitrate forever.

## What it costs

**Overwriting is not free.** Two honest consequences:

- A viewer streaming the clip at the instant it is replaced may see that
  request fail. They are watching a clip uploaded seconds ago, so this is rare,
  and a retry fixes it.
- A CDN or cache that already holds the original keeps serving it until it
  expires. That is the larger file, which plays correctly — the saving arrives
  late for those viewers rather than not at all.

The alternative — writing to a new path and updating every row that links to
the old one — trades those for a window where a post can point at a file that
is not there. This is the better trade for a clip that is seconds old.

## When it does not run

Nothing here is load-bearing for playing a clip. The original is stored, plays,
and has a picture before the queue is involved at all -- the composer's still,
stored in the upload itself. Every outcome below costs a smaller file, or a
nicer poster, and nothing else:

| Outcome | What happened |
|:--|:--|
| `SKIPPED` | ffmpeg is not installed, or it read the clip and refused, or the re-encode came out *bigger* than the original, or the clip is already within the ceiling |
| `FAILED` | Three attempts failed. `lastError` says why |
| `PENDING` after a failure | A transient failure — a storage blip, a machine that went away. It will be picked up again |

Every clip is queued when it is uploaded; the queue outlives the request, so
whether one is worth re-encoding is decided when the job runs, from the clip's
own shape, not from a flag the upload left. A clip the probe finds already
inside the ceiling -- taller than 1280 or fatter than 2.5 Mbps is the line --
is recorded `SKIPPED` and costs a probe, not a file. A phone's own recording
is usually already H.264 at a sane bitrate, and re-encoding it costs quality
and CPU for nothing.

## Clips that arrive a piece at a time

A clip on a phone network does not travel in one request any more. It goes
up in 4 MB pieces under an id the device made up: asking the server with
that id is answered with how much of the clip it already holds, and each
piece is acknowledged on its own. A drop at 90% costs the pieces after 90%,
not the clip.

- The pieces live in the **private bucket** at `chunk/{uploadId}/{offset}`
  -- one addressable object per piece, nothing public until the clip is
  whole.
- A **`MediaUpload` row** holds the offset and the declared total. Every
  piece is checked against the offset, so a piece whose answer was lost on
  the wire cannot be written twice by its retry: the retry meets a 409
  carrying the offset to move to.
- The **last piece assembles** the clip: pieces are read back in offset
  order and handed to the ordinary upload -- same sniffing, same ceilings,
  same public bucket, same queue. The composer's still rides ahead of the
  pieces, so the picture is there the moment the clip finishes. The pieces
  and the row are swept only after the clip is safely stored; a failure
  before that leaves the resume in place.
- Anything **never finished** is swept after a day by the worker, about
  once an hour -- pieces and row together. A day is the grace, long enough
  that an upload paused overnight resumes rather than restarts.

Photos stay one request. The ceiling bounds them, and their senders are not
the ones on the trains.

## Sharing one machine

The API and ffmpeg run on the same box, so the encoder is capped at
`cpus - 1` threads. libx264 takes every core it can see otherwise, which turns
"the upload is quick now" into "everything else got slow instead".

The worker runs **one** clip at a time for the same reason. ffmpeg is a child
process, so it never blocks the event loop — what it competes for is CPU, and
two encodes at once make every request served alongside them slower without
finishing the queue any sooner.

## Watching it

Two gauges on `/metrics`:

- `kyron_media_reencode_pending` — clips waiting. Should sit near zero and come
  back down after a burst. A number that only grows means the encoder cannot
  keep up with uploads.
- `kyron_media_reencode_failed` — clips given up on. Each still plays. Any
  sustained non-zero value is worth reading `lastError` for.

Both are read on the worker's tick rather than at scrape time, so scraping
never puts a query on the database.

## Checking the queue itself

The claim is raw SQL — `FOR UPDATE SKIP LOCKED`, an interval, an enum
comparison — and a jest spec with a faked Prisma exercises none of it. The
failures that would hide there are the expensive ones: two workers running the
same encode, or a job never picked up again after the process holding it died.

`api/scripts/check-media-queue.ts` runs the real `MediaQueue` against a real
Postgres and checks exactly those:

```
DATABASE_URL=postgresql://... npx ts-node scripts/check-media-queue.ts
```

It imports the service rather than restating its SQL, so it cannot drift into
checking a copy. All nine checks pass against Postgres 16, including two
workers racing for one job and a job abandoned by a killed process being
reclaimed on its second attempt.

There is one API process today, so `SKIP LOCKED` is not strictly needed. It is
there because it is the difference between "correct on one machine" and
"correct", and it costs a clause.

## Clips that predate all of this

The queue only ever received clips as they were uploaded. Everything posted
before it existed kept whatever the phone recorded, because that is what this
service does when it cannot help: **"a clip that ffmpeg cannot read, or a
server with no ffmpeg on it, means the original bytes are stored exactly as
they arrived — which is what happened to every clip before this existed."**

So an old 4K clip is still 4K. The app cannot make decoding one cheap, and it
is felt in a feed: a phone has a hard ceiling on concurrent decoders, and a
clip well over the size ceiling eats a disproportionate share of one.

`api/scripts/backfill-media.ts` queues them. It reports by default and only
writes when told to:

```
npx ts-node scripts/backfill-media.ts              # count, change nothing
npx ts-node scripts/backfill-media.ts --probe      # ...and read each file
npx ts-node scripts/backfill-media.ts --commit     # queue the work
npx ts-node scripts/backfill-media.ts --limit 20   # look at no more than 20
```

Three things worth knowing before running it with `--commit`:

1. **It queues; it does not encode.** `MediaWorker` drains the rows one at a
   time and probes each clip first, so anything already inside the ceiling is
   recorded `SKIPPED`. Queueing a clip that turns out not to need it costs a
   probe, not a file.
2. **A re-encode replaces the original bytes.** The path does not change, so
   no URL breaks and nothing linking to a clip needs updating — but the file
   that was there is gone. There is no undo.
3. **It is idempotent.** A clip with a `MediaJob` of any status is left alone,
   so a second run queues nothing and a `DONE` clip is never re-encoded.

The default report says what can be known from the database alone: how many
video attachments there are, how many have a storage path the script can act
on, how many were queued at some point already, and how many are taller than
1280 by their stored height. That height is a **floor rather than the answer** —
it cannot show a 720p clip at 8 Mbps, which is over the bitrate ceiling and
every bit as expensive to decode. `--probe` downloads each clip and asks
ffprobe, which is the only way to count those; it costs a whole download per
clip, so pair it with `--limit` the first time.

A URL the script does not recognise is counted with its reason rather than
guessed at. `storedPathFromUrl` is strict on purpose: a path is where the
smaller file gets written back, so a wrong one aims a write at the wrong
object.

Verified end to end against Postgres 16 with the schema and a spread of seeded
rows — clips over and under the ceiling, one with no dimensions recorded, a
percent-encoded name, one already queued, one on another host, and a picture.
The dry run counted every group correctly, `--commit` wrote five `PENDING`
rows and left the `DONE` one alone, and a second `--commit` queued nothing.
The download itself was served by a local stand-in, so what has **not** been
exercised here is a real Supabase fetch — that path is the same
`storage.downloadFile` the worker already uses in production.

## The second queue: the scan stage

The re-encode queue's shape earned a second tenant: the machine's look at
what got stored. `MediaScanJob` is the same table shape claimed with
`FOR UPDATE SKIP LOCKED`, worked by `MediaScanWorker` one post or comment at
a time on the same five-second tick, retried the same bounded three times.

It differs from the re-encode queue in two ways. One row per subject, not
per file: a post's media and its words are judged together, and an edit
re-queues the same row rather than adding a second one -- the newest look is
the one that counts. And a finished scan is the normal end, not a
side effect: the verdicts go to `EnforcementService` (a removal at high
confidence, a hold for a person below it, a demotion below that -- a post
that loses reach rather than a case), and the queue row only ever says
whether the look happened. A `FAILED` scan is not a hidden violation -- the
content stays exactly as it was, and the hash list and the reports still
catch what this missed. See docs/MODERATION_AUTOMATION.md, Phases 2 and 3.

The clean verdict does one more thing since Phase 4: it releases the strike
gate's hold. What a gated account posts is born held (Phase 2's hold state,
set at creation), and a scan that saw nothing -- no removal, no hold, no
demotion -- is the look the gate waited for, so the hold lifts. It does not
lift while a system report stands for the row: a hold with a case behind it
is a person's to spend, not the scan's. A hold the classifiers' doubt put
there was never the gate's, and ends the way a person ends it, as before.
