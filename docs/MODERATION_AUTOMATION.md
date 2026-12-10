# Automated moderation: the funnel the large platforms run, and the one Kyron runs

All five phases below have landed. [docs/MODERATION.md](MODERATION.md)
describes what was already there. The two are meant to join: every machine
decision below lands as an ordinary `ModerationAction`, so the notices, the
appeals, the standing rules and the record this codebase already keeps carry
the automation instead of running beside it. How sending changes so the author
is not held hostage by their own uploads while any of this runs is
[SENDING.md](SENDING.md), and the Messages section is out of both.

## Why this document

Kyron's moderation is entirely reactive. A post is public from the moment of
upload, and nothing is looked at until a human reports it. Worst case: the
worst material sits in the feed for as long as nobody happens to see it, and
the person who sees it has to do the work.

The large platforms do not have humans reading everything, either. They have
machines looking at all of it and humans looking at almost none of it. Their
reviewers see roughly the one percent the machines could not decide. This
document sets out how that works and what version of it fits this codebase.

## How the large platforms do it

Every platform named in the brief -- Bluesky, X, Instagram, Facebook, TikTok,
Rednote, YouTube, Pinterest -- runs some version of the same three layers. The
differences are budget and staffing more than design.

### Layer 1: everything is machine-scanned

100% of uploads pass through automated checks; humans see none of this stage.

- **Hash matching.** Known-bad media is reduced to a fingerprint and stored in
  shared databases. Microsoft's PhotoDNA hash is the industry standard for
  child sexual abuse material, checked against the NCMEC and IWF hash lists.
  Terrorist content is matched through GIFCT's shared hash database;
  non-consensual intimate images through StopNCII, which Meta built and
  operates across the industry. A hash match is not a guess: removal is
  automatic and takes seconds, with no human in the loop.
- **Perceptual hashing.** The same idea at a distance, so a re-encoded,
  cropped or rotated copy still matches. This is what catches re-upload
  farms: the second copy is caught on upload rather than never.
- **Classifiers.** Computer-vision models score nudity, violence and gore on
  every frame or keyframe; language models score text for hate, harassment,
  self-harm and grooming. Nobody trains all of this in-house any more; the
  vendors are AWS Rekognition, Google Cloud Vision, Hive Moderation, OpenAI's
  moderation endpoints, and Thorn Safer, which exists specifically for
  platforms of Kyron's size.
- **Pre-publication gating.** TikTok and YouTube hold some uploads in
  "processing" before they go live. The gate is not applied to everyone: new
  accounts, accounts with strikes, and content matching flagged keywords
  waits for a scan; everyone else posts first and is scanned within seconds.

### Layer 2: machines act, humans only see the middle

- **Clear violations never reach a person.** CSAM hash match: removal, NCMEC
  report, account lock, automatically, because in the United States 18 U.S.C.
  section 2258A requires it and no reviewer should have to look either.
- **Borderline content is demoted, not removed.** TikTok marks items "not
  eligible for For You"; YouTube applies limited ads and age gates; Instagram
  keeps things out of Explore. Where the classifier is not confident enough to
  delete, the content loses distribution instead of existing. Removal
  decisions are the expensive ones; demotion is nearly free.
- **Priority queues, not first-in-first-out.** Imminent harm is reviewed in
  minutes; ordinary reports in hours or days. X and Bluesky run the same
  funnel with thinner staffing, which is the difference people notice.
- **Virality triggers re-review.** Meta escalates anything crossing a view
  threshold back to humans even when the classifiers passed it. A post with
  twelve views gets machine judgment only; the same post at 120,000 gets
  looked at.

### Layer 3: humans, and the system around them

- Reviewers see only classifier-flagged and reported items, tiered by
  urgency. TikTok and Meta outsource this at enormous scale; Bluesky has
  almost none and leans on independent labelling services and its open-source
  review tool, Ozone.
- **Strikes.** X, YouTube and TikTok accumulate strikes per account and
  escalate automatically: throttling first, restrictions later. Only the
  first decision of each kind is human.
- **Appeals** re-enter the same queues with raised priority. The EU's Digital
  Services Act requires six months of appeal eligibility; this codebase
  already allows 180 days and tells the account every time.

## What Kyron has

The reactive half is built and works: reports, decisions, appeals, standing,
ban evasion by address hash, the permanent record
([docs/MODERATION.md](MODERATION.md)). What it does not have is any signal
that does not start with a human:

- No media-layer check at all. `Media` rows go straight from upload to
  visible, and "media is judged through its post" is a known limit, not a
  safeguard.
- No automatic escalation. Repeated warnings sit on the record until a
  reviewer reads them.
- No demotion path. `RankingService` has no way to score a post down for
  being suspected rather than confirmed.

What the codebase already offers is the hard part of the plumbing. The media
module runs work off the request path on a Postgres-backed queue
(`MediaJob`, `MediaQueue`, `MediaWorker` in `api/src/modules/media/`, claimed
with `FOR UPDATE SKIP LOCKED`), and every machine decision can land as an
ordinary `ModerationAction` that the app already renders, notifies about, and
accepts appeals for.

## What to build, in order

Each phase is useful on its own. The order is by how much worst-case risk
each removes per unit of work.

### Phase 1: hash matching and the urgent auto-case

The piece that is not optional regardless of platform size. On upload of any
image or clip, compute a hash and check it against a shared CSAM database
(Thorn Safer or PhotoDNA Cloud are the candidates; both handle the NCMEC and
IWF lists).

On a match, without a human:

- remove the content;
- ban the account, since the existing urgent-case guidance says exactly
  this and the law generally requires reporting to the relevant tipline
  (NCMEC's CyberTipline in the US, the IWF in the UK, the national hotline
  elsewhere);
- open a case in the existing queue flagged urgent, with the banner the app
  already draws, and keep the case number.

Every such decision is still told about, still appealable, still on the
record, per [docs/MODERATION.md](MODERATION.md)'s principles. An address can
change hands, and the appeal exists for the day it does.

Phase 1 has landed. `MediaHashService` checks every public upload -- post
media, a profile picture, a cover -- against a list configured in the
environment (`CSAM_HASH_URL`, `CSAM_HASH_KEY`); nothing is stored before the
answer. On a match the upload is refused with the ban's own refusal, and
`EnforcementService.autoAct` bans the account, opens the urgent case in the
report queue filed by nobody, and tells both the account and the team -- all
as ordinary records, appealable like any other. A list that is down holds
nobody up: the upload goes on unchecked, logged. Nothing about a member of
the team is decided by the machine; it files the case and a person decides.
And the same match never makes a second case: the decision that stands is
found, not repeated. Direct messages and view-once attachments are untouched,
and community chat media waits for Phase 2's answer on where a moderator
could already look.

### Phase 2: the media scan stage

A `MediaScan` stage in the same queue shape the transcoder already uses:
after storage, classify, and act.

- Images and video keyframes: nudity, violence, gore. A vendor API, or a
  model on the box if the volumes stay small enough to justify it.
- Text: post content and community chat snapshots through a text moderation
  endpoint.
- Actions, mapped onto what exists:
  - confident violation, and the rule is one a machine may judge (sexual
    content, violence): open a `ModerationAction` of kind `REMOVE` with a
    message in Kyron's words, attributed to the system actor, appealable like
    any other;
  - less confident: mark the media held rather than removed, and put the case
    in the queue. Held is TikTok's "processing" state: not in the feed until
    a person decides.
- What is never scanned: direct messages. They are end-to-end encrypted and
  the server holds nothing readable, which is the point of them.
  Community chat media is scanned only where a moderator could already be
  sent to look at it.

Phase 2 has landed. Every new post and comment is queued as it goes up --
creation, and again on an edit, because new words are new evidence -- and a
worker behind the feed asks two classifiers about it: each picture (and, for
a clip, a keyframe cut with the same ffmpeg the transcoder uses) against
`MEDIA_SCAN_URL`, the written words against `TEXT_SCAN_URL`, both answering
`{ flag, confidence, category }` with the vendor's own word for the category.
Confident enough on a rule the machine may judge -- sexual content, violence,
hate, mapped from that word by `MediaScanService.ruleFor` -- the content
takes the same path a moderator's REMOVE takes: an ordinary appealable
`ModerationAction`, a case in the queue filed by nobody, the account told in
its own words. Flagged but short of that, `EnforcementService.autoHold`
marks the row `heldAt` and files the case, with no action and no notice:
nothing restricts the account, so there is nothing to appeal and nothing to
be told yet. Held content stays out of every listing through `withFilters`
and its comment counterparts -- except to its author, who still sees a post
of theirs and can delete it. A held comment waits the same way now: its
author sees it in the list and the thread, marked as being checked, and
nobody else sees it at all. A person's decision ends the
hold: dismissing the case is a person saying the doubt was nothing, and
acting on it supersedes the wait. And when a hold ends with nothing decided
-- a person dismissing the case, or a clean scan letting a gate-held row out
(Phase 4) -- the author is told their post or reply is up, the other half of
the "being checked" the app shows them; nothing about why, because nothing
about the row was decided. A category the rule map does not know is
one the machine may not judge, so it holds rather than removes and hands the
vendor's word to whoever picks the case up. What is scanned is what is
stored and public: community chat media is not scanned before anybody has
reported it, because a report already puts a person in front of it, and the
report is the trigger that works there. A classifier that answers nothing is
retried a bounded number of times and then the content simply stays as it
was, with the row saying so out loud.

### Phase 3: demotion instead of deletion for the borderline

`RankingService` scores the candidate pool already; a `demoted` state on
suspected content is one more input, not a redesign. The post stays up, loses
reach, and the account is told what happened and why. This is the change that
keeps the grey volume out of the queue entirely: demotion decisions do not
need a reviewer, and the ones that turn out to be wrong cost a small reach
loss rather than a taken-down post.

Phase 3 has landed. Between the hold line and doing nothing there is a third
band (`MEDIA_SCAN_DEMOTE_AT`, 0.3 by default): flagged there, and the post
keeps a quarter of its score in the feed's ranking, Home and Explore alike --
reach lost, not existence denied, so it is a multiplier rather than a filter,
and a post somebody follows its author for still surfaces. No case is filed,
because there is nothing for a person to decide; instead the account is told
its post will reach fewer people and under which rule, in the same words in
every language the pushes have. What lifts it is not a reviewer either: a
scan that saw nothing -- which an edit asks for, because new words are new
evidence -- takes the flag off and the reach comes back on its own. A post a
person is currently looking at is never demoted behind their back, and a
demotion never stands on a held post, so ending a hold does not inherit a
second judgment nobody was shown. A comment is not ranked, so it has no
reach to lose and the band does not apply to it.

### Phase 4: automatic escalation

A strike count per account. A `WARN` on the record is already a strike; N
warnings inside a window proposes a `SUSPEND`, and repeated confirmed
violations gate the account's future uploads behind the Phase 2 hold. This
removes the "no automatic escalation" known limit from
[docs/MODERATION.md](MODERATION.md). The guard still shows the record on
every case; the machine proposes, the queue holds, a person confirms anything
that restricts an account.

Phase 4 has landed, with one deliberate narrowing: the machine never proposes
a suspension, only a review. Strikes are not stored anywhere -- they are read
off the record the way standing is -- so every live `WARN` and `REMOVE` on an
account within `MODERATION_STRIKES_WINDOW_DAYS` (180) is one strike, whoever
made it, and an appeal that overturns one drops the count the moment it is
reversed. At `MODERATION_STRIKES_FOR_REVIEW` (3), one system case is filed
proposing that a person looks at the account -- deduplicated against the one
already open, because a machine that files the same proposal on every repeat
is noise -- and the account is told at the crossing, not on every strike
after. At `MODERATION_GATE_AFTER` (2) removals within
`MODERATION_GATE_WINDOW_DAYS` (90), the account's uploads are born into the
Phase 2 hold instead of the feeds: its posts and comments still reach it
instantly, but the scan is the look the gate waited for, and a scan that saw
nothing lets them out -- unless a system report stands for the row, in which
case a person already has it. Both thresholds are environment settings; set
either to 0 and that tier is off. `applyStanding` is untouched: nothing here
suspends, bans, or restricts, and a team account is never escalated about.

### Phase 5: virality and report-velocity triggers

A post crossing a view threshold, or a burst of reports in an hour, jumps
ahead in the staff queue regardless of when it arrived. The ranking and
impression tables already count what this needs; what is missing is the
escalation rule and the sort order.

Phase 5 has landed, and it touches no content and no account -- only the
order the queue reads in. Each case in the queue now carries a `boost` saying
why it jumped, when it did: `reports` when `MODERATION_REPORT_BURST` (5)
reports of the same target landed within the same hour -- one per person, so
it is a crowd and not a brigade -- and `reach` when a reported post has been
seen by `MODERATION_VIRAL_VIEWS` (10,000) distinct accounts, a number the
impressions table had already counted. Urgent reasons (child safety,
self-harm, violence) still read before any boosted case; boosted cases read
before everything else; within a band, oldest first, as before. Nothing files
a case that nobody reported and nothing pushes: the volume of attention
raises a case's place in the reading order, and what a person does about it
stays entirely theirs. Both thresholds are environment settings; set either
to 0 and the queue reads in plain arrival order.

## What stays human

Everything this document does not automate, on purpose:

- every appeal, including appeals against machine decisions -- a machine
  decision is a first answer, not a last one;
- any rule requiring context a classifier cannot see: impersonation,
  intellectual property, misinformation, the SOMETHING_ELSE catch-all;
- child safety beyond the hash match, where the material is new;
- anything about a member of the team, which the guard already refuses to
  ordinary moderators.

## What is deliberately not proposed

- **Device fingerprinting or IP-based ban evasion defence.** The ban-evasion
  section of [docs/MODERATION.md](MODERATION.md) records why Kyron does not
  collect these, and automation does not change that answer.
- **Reading direct messages.** End-to-end encrypted, and staying that way.
- **Joining a federated labelling service.** Bluesky's independent labelers
  are interesting, but they presume a protocol Kyron does not have.
- **Outsourced review staffing.** A queue this size is worked by the team
  that has it; the automation above is what makes that tenable.

## Cost and risk, plainly

- **False positives.** A machine decision that is wrong has already been
  taken down before a person sees it. The mitigations are the appeal, the
  reversal that restores everything, and confidence thresholds that hold
  rather than remove below the line. The record makes the error rate
  measurable; measure it.
- **Evasion.** Classifiers are beaten. Hash matching is beaten on first
  upload. This funnel raises the cost of being bad on Kyron; it does not end
  it, and a document that claimed otherwise would be selling something.
- **Cost.** Hash matching is cheap per item. Classifiers are priced per call
  and this is the line item to watch; scanning keyframes rather than every
  frame, and text rather than re-reading everything, is how the platforms
  keep it sane.
- **Latency.** The hold state adds a step between upload and visibility for
  gated cases. Applied to everyone it would be the thing people hate about
  the app; applied to the risky sliver it is barely visible.

## Testing it

When this is built, each phase gets a spec beside the code it touches: the
scan stage against `media-worker.service.spec.ts`'s harness, machine
decisions against the enforcement flow `enforcement.db.spec.ts` already runs
against real Postgres, and the escalation rules as pure functions. The
machine decisions must pass the same assertions human ones do: notice sent,
appeal open, reversal complete.
