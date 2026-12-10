# Sending: why it waits, and the plan for when it does not

A plan, now built: press Post whenever -- the send waits for its own bytes
rather than the button waiting for the writer -- with one id per send so a
retry cannot double-post. The send leaves the
composer into a queue that outlives the screen, retries on its own, survives
the process being killed, and hands a post that cannot land back with its
reason; the reader's side, the messages, the resumable clips and the
publish-before-processing all landed with it. It covers how
posts, replies and messages leave the device, and how that joins the automated
moderation in [MODERATION_AUTOMATION.md](MODERATION_AUTOMATION.md).
One boundary first:

**Nothing in this plan or in MODERATION_AUTOMATION touches the Messages
section.** Direct messages are end-to-end encrypted; the server holds nothing
readable, so there is nothing for a machine to judge and this plan does not
propose changing that. Community chats are a separate surface with their own
moderators; the report-driven review they already have stands, and the scan
proposed for them in MODERATION_AUTOMATION is scoped to what a moderator could
already be sent to look at. The Messages section itself is out.

## What is wrong today

The pieces that matter are already in the right places. Media upload is its
own endpoint, separate from creating the post, "so a slow upload does not hold
a half-typed post hostage" (`api/src/modules/media/media.controller.ts`). An
attachment begins uploading the moment it is chosen, in the background. The
draft is saved every two seconds while somebody types.

What is wrong is one boolean, on two screens.

In the composer, `canPost` (`app/lib/providers/composer_provider.dart`) is
false while any attachment is still uploading:

```dart
bool get canPost =>
    (content.trim().isNotEmpty || hasReadyMedia) &&
    (poll == null || (poll!.isComplete && content.trim().isNotEmpty)) &&
    !isPosting &&
    !isOverLimit &&
    !isUploading;
```

The comment screen carries the same rule (`_canSend` in
`app/lib/screens/comment_screen.dart`). So the person who attached four
photographs watches them count up and stares at a disabled Post button the
whole time -- on a slow connection for most of a minute -- for a post the
server was never going to wait for anyway.

Two more consequences of how sending finishes:

- **Leaving cancels.** `post()` is one await chain inside the composer. Close
  the screen, background the app, or lose the connection mid-send and the
  send dies with the screen. The draft survives; the send does not.
- **The reader waits for the writer's upload.** A post is not visible until
  its author's last attachment finished, the create answered, and the composer
  closed. Everything is serial, and the person paying for the serial wait is
  not the person who chose the four photographs.
- **One network blip restarts everything.** `MediaService.upload` buffers the
  whole file and answers once; a request that dies at 90% has uploaded nothing
  that the retry can use.

## How the large platforms send

None of the platforms named in the brief makes the sender wait for bytes, and
each publishes long before its pipeline finishes. The pieces, from their own
published protocols:

### The upload is not the post

Instagram's upload never touches its main API host. Creating the container
returns a `uri` on `rupload.facebook.com`, and the bytes go there, in a
separate protocol, before publishing is a separate call afterwards
(`upload_type=resumable` on `POST /{ig-id}/media`, then the media container
carries the bytes). X goes further: media upload is a separate API entirely --
`INIT` reserves a slot and returns a media id, `APPEND` pushes 5 MB chunks
numbered from zero, `FINALIZE` closes the session, and only then does a post
reference the id, often before processing has finished.

Kyron already has this shape: the upload endpoint and the post endpoint are
separate, and the post points at URLs. What Kyron does not have is the part
that makes the split worth having: a client that lets the second step happen
while the first is still moving.

### Bytes resume; sends retry

Instagram's upload client asks the server where to continue: a GET returns the
byte offset already held, and the next chunk starts there -- which is why an
interrupted reel costs a few megabytes and not the whole file. X's chunked
upload lists "failed chunks can be retried individually" and "uploads can be
paused and resumed" as the point of chunking at all. The IETF is
standardising the same idea (the httpbis resumable-upload draft: a server that
records how much it processed and an offset the client resumes from), because
this is now table stakes for large media on mobile networks.

The messengers apply the same resilience to the send itself. WhatsApp writes
the message to the local database with a PENDING flag -- the clock -- and a
background sync flushes it whenever the network allows; the ticks are the
outbox reporting its progress. Telegram's clients send with a client-generated
`random_id`, so a retry of the same message is recognised as the same message
rather than a second one.

### The reader sees it before it is finished

YouTube processes in resolution stages and publishes when the first one is
ready: a video is watchable at SD while higher renditions are still being
built, and "processing up to HD" describes a video that is already live. The
content goes out when it is good enough; the bytes behind it improve in
place. Kyron's re-encode queue already works exactly this way -- the clip is
handed out at upload, then replaced by smaller bytes at the same path
([MEDIA_JOBS.md](MEDIA_JOBS.md)) -- which means the hard part of progressive
publishing is already built and simply not used for everything else.

### What each platform does, and what Kyron takes

| Practice | Who | Kyron |
|:--|:--|:--|
| Upload and publish are separate calls | Instagram, X | Already built; the client gate hides it |
| Client-generated id, so a retry is never a duplicate | Telegram, WhatsApp | Take in Phase 1 -- the outbox needs it |
| Optimistic UI from local state, outbox flushes in background | WhatsApp, Telegram | Take in Phases 1-2 |
| Send states the user can read (clock, tick, tick-tick) | WhatsApp | Take in Phase 2, with a held state the messengers do not need |
| Chunked upload with per-chunk retry and server-reported offset | Instagram, X, YouTube | Take in Phase 5, for clips only, with the reason stated |
| Publish before processing finishes; improve bytes in place | YouTube | Already built for re-encode; extend to the poster in Phase 4 |
| Chunked upload for small photos | -- | Leave. A 25 MB ceiling and a photo are one request |

## The principle

Sending should never be gated on bytes that are still moving, and the person
sending should always be free to leave. Everything else -- progress, held
states, retries -- exists to make that honest rather than frightening.

What a reader sees must stay truthful. "Sent" means the server has it; a
clock means it is on its way; "being checked" means the machines are looking
at it; nothing is ever shown as delivered that is not.

## Phase 1: press Post whenever

Remove `!isUploading` from `canPost` and from `_canSend`. Pressing Post while
an attachment is mid-flight does not send a half-attachment: the notifier
serialises the send behind the uploads already running, then creates the post
with everything. The button reads "Sending…" while it does, with the upload
progress still ticking on each tile.

Worst case this is the same total wait as today, spent looking at an
affirmative button and live progress instead of a grey one. Usually it is
much less: people type while pictures upload, so by the time they press Post
the uploads are already done.

Two things make this safe, and the messengers show both are ordinary:

- **An outbox, not a screen.** The send moves out of the composer into a send
  queue that outlives it -- WhatsApp's PENDING rows are a local table, not a
  screen, and that is why the message survives the app being killed. Kyron's
  queue holds the send, uploads, and retries; leave the composer, background
  the app, open the post straight away, and the send finishes without you. A
  killed process resumes from the draft and the queue on next launch;
  attachments the system wiped from cache fail honestly, as they already do.
- **One send per intent.** Each send carries a client-generated id, and the
  server treats a repeat of the same id as the same post rather than a second
  one -- Telegram's `random_id`, applied to posts. Retries -- and there will
  be retries, because the outbox now sends from a background that loses the
  network -- must not double-post. This is the one server-side change Phase 1
  needs: an optional client id on create post and create comment, unique per
  account.

## Phase 2: the reader sees the truth

Built: the feed is told about a post the moment Post is pressed. The composer
draws the post from the device's own state -- the words, the attachments as
the tray shows them -- and gives it the send's own client id, so the delivered
post replaces it in place rather than appearing twice. While the send is in
flight the row carries a clock and nothing to press; if the queue gives up,
the row dims, shows the reason, and offers Retry and Discard. A refresh keeps
the rows still in flight on top.

Built too, for comments and replies: the comment box on the post's page and
the reply box on a comment's page both hand the send to the queue and clear
straight away, and the drawn row joins the thread it was written in -- at the
top of the comments, or under its parent, with the parent's branch opened so
the row is not hidden in a fold. A reply still going out is never the one cut
off by "View more replies". The comment thread's pages hold no pending rows
of their own; they read them from one registry both surfaces watch, so a
delivery -- or a failure -- has one place to land and every open page sees it
the same moment. A reply's parent count moves only when the reply is really
on the server, so what a reader sees stays truthful. A reply written on a
page that has since been closed simply appears the next time that page is
loaded: the server has it.

"Being checked" and "held for review" are built now, with the scan in
[MODERATION_AUTOMATION.md](MODERATION_AUTOMATION.md): a post the machine
holds -- or one born held under the strike gate -- tells its author so on the
card and on the post's own screen, and a demoted one says its reach was
lowered. A comment held the same way reads the same on its author's screen:
a quiet line where the reply sits, while every other reader sees nothing
there at all. When the
wait ends -- a person dismissing the case, or a clean scan under the gate --
a push tells the author their post is up. The author
only; a reader is never told that a wait happened or why.

| State | What the author sees | What a reader sees |
|:--|:--|:--|
| Sending | the post, with a clock and per-attachment progress | nothing yet |
| Sent, being checked | "being checked", and a push when it clears | nothing yet, unless the check clears in seconds -- then the ordinary post |
| Sent | the post, live | the post |
| Held for review | "being checked by the team", with the case reachable from Account status | nothing yet |
| Failed | the post dimmed, with the error and Retry | nothing |

"Sent, being checked" is where this plan joins
[MODERATION_AUTOMATION.md](MODERATION_AUTOMATION.md): once the media scan
exists, a post with attachments is visible to others when its scan clears --
usually seconds -- and a match or a borderline score holds it instead of
publishing it. The author is never left guessing which of the four states
theirs is in, and the copy never says "approved", because most posts are not
looked at by anybody.

## Phase 3: messages send like posts, minus the watching

Message sending gets the same outbox treatment -- a bubble is written the
moment Send is pressed, and shows clock, then tick, then read, whatever the
network is doing. This is the one part of the industry that solved sending
completely: WhatsApp and Telegram deliver through tunnels and dead zones
precisely because the send is local-first and the transport's problem, not
the composer's.

This phase has landed. A message -- words, voice notes, photos, and
view-once attachments -- leaves into the same queue a post leaves into: the
thread draws its bubble under the send's own id, the queue seals the words
on the device when its turn comes, settles any upload still running from
the composer, retries what the network fails, and survives the app being
killed. The queue tells the thread twice: the bubble becomes the server's
message when the send lands, and dims in place with its Retry if the queue
ever gives up. The server holds an optional client id per message, unique
per conversation, so a retry meets the message that already exists rather
than writing a second one; the thread matches the server's echo by that id
so nothing is drawn twice. Taking back an unsent message takes it out of
the queue with it.

What messages do **not** get, from this plan or any other:

- no automated scan of content, attachments or patterns -- end-to-end
  encrypted, and the server has nothing to scan;
- no held state, no "being checked" -- a message is sent, delivered or read;
- no metadata behaviour beyond what delivery genuinely needs.

Blocking, reporting and account standing already reach messages the way
[MODERATION.md](MODERATION.md) describes, and that stays the whole of it.

## Phase 4: publish before the pipeline is done

This phase has landed. The upload no longer cuts a poster before it answers:
the composer's own still rides along in the same request as the clip, the
upload stores it beside the clip and answers with that still's URL as the
`thumbnailUrl`, so the feed has its picture the moment the request lands --
and the bytes ffmpeg was going to spend on it come off the request entirely.
The re-encode already moved off the request path by writing back over the
same path; the poster follows the same shape, which is the YouTube move:
hand out what exists, improve the bytes behind it later. The worker cuts a
frame from the clip that was actually stored and writes it over the still's
path, behind the URL the feed already holds; a clip the probe finds already
within the ceiling is recorded skipped without an encode. For clips the
composer could not send a still for, the worker's frame is the only picture,
and it fills the post's row where the upload could not.

The request now waits for the probe alone -- the smaller half of the 388 ms
`prepare()` used to cost on a 10-second 4K clip, with the whole 4771 ms
re-encode already off the path. [MEDIA_JOBS.md](MEDIA_JOBS.md) carries the
numbers, what changed about them, and the script that restates them for any
machine.

## Phase 5: clips resume

This phase has landed. A clip no longer rides on one request that one
network blip can restart: it goes up a piece at a time under an id this
device made up, and asking again with the same id -- which is what every
retry of the send queue does -- is answered with the byte offset to continue
from. Each piece is acknowledged on its own and retried on its own, so a
drop at 90% of a 60-second clip costs the pieces after 90%, not the clip,
and an app killed mid-upload resumes where it stopped on the next launch.
The still the composer made rides ahead of the pieces, so the picture a feed
tile draws is there the moment the clip finishes. The piece that completes
the clip is the one that answers with it, and from there nothing changes:
same sniffing, same ceilings, same public bucket, same queue. Photos stay
one request -- the ceiling bounds them, and their senders are not the ones
on the trains. The pieces live in the private bucket and a `MediaUpload` row
holds the offset; anything never finished is swept after a day, pieces and
row together. See [MEDIA_JOBS.md](MEDIA_JOBS.md) for the shape of it.

This is the last phase because everything before it removes more waiting for
less work. It is in the plan because "one network blip restarts everything"
is in the diagnosis, and a plan that leaves the diagnosis standing is not
finished.

## What stays human and what stays broken on purpose

- Appeals, and every rule a classifier cannot see, exactly as
  [MODERATION_AUTOMATION.md](MODERATION_AUTOMATION.md) sets out.
- Direct messages stay unreadable to the server. This is a design decision,
  not a gap, and it is written down here so nobody "fixes" it later.
- No chunked upload for photos, no edge ingest network of our own, no upload
  infrastructure before there is traffic to size it against. The platforms
  built those for volumes Kyron does not have; the plan takes their ideas,
  not their bill.
- The four-photograph author still waits for their own upload to finish
  before the post exists. What changes is that they are not held hostage by
  it: they press Post and go, and the outbox finishes the work. Making the
  bytes themselves faster is Phase 4; making the wait optional is Phases 1
  and 2.

## Testing it

- Composer: pressing Post mid-upload sends everything, in order, once. The
  existing composer specs extend: the `!isUploading` clause had a comment
  explaining what broke without it -- that story is now carried by the
  serialised send, and the spec should prove the same failure cannot happen.
- Outbox: killed mid-send, the send completes or fails honestly on next
  launch; a retry never double-posts (the client id, against a real
  Postgres, the way `enforcement.db.spec.ts` works).
- Held state: a post the scan holds is invisible to readers and visible to
  its author with the honest copy; a reversal restores it everywhere,
  including the author's own profile.
- Resumable upload, when Phase 5 lands: a connection dropped after N chunks
  resumes at the server's offset, never re-sends what was acknowledged, and
  a second client id never merges into the first upload's session.
