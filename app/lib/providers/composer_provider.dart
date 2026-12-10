import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:characters/characters.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';

import '../models/feed_post.dart';
import '../models/post_media.dart';
import '../services/app_log.dart';
import '../models/composer_model.dart';
import '../services/draft_service.dart';
import '../services/video_still.dart';
import '../utils/api_error_message.dart';
import '../utils/client_request_id.dart';
import 'feed_provider.dart';
import '../models/composer_poll.dart';

/// Where saved drafts live.
///
/// Behind a provider rather than constructed inline so it can be replaced --
/// by a test, or by anything that has no local database to talk to.
final draftServiceProvider = Provider<DraftService>((ref) => DraftService());

final composerProvider = StateNotifierProvider<ComposerNotifier, ComposerState>(
  (ref) => ComposerNotifier(ref, ref.read(draftServiceProvider)),
);

class ComposerState {
  final String content;
  final bool isPosting;
  final bool hasUnsavedChanges;
  final String placeholderText;

  /// Attachments chosen on the device, uploading or uploaded.
  final List<PendingMedia> media;

  /// Who may reply to the post being written.
  final ReplyPolicy replyPolicy;

  /// The post being quoted, if this composer was opened from one.
  final QuotedPost? quoting;

  /// The poll being attached, or null. A post carries at most one.
  final ComposerPoll? poll;

  /// Topics the author has filed this post under, by slug.
  ///
  /// The author's choice, not something derived from what they wrote: a topic
  /// is a deliberate act of filing, which is exactly what makes it worth more
  /// than the hashtags the text happens to contain.
  final List<String> topics;

  /// Set when the last attempt to post failed, so the screen can say why
  /// rather than clearing the box and hoping.
  final String? error;

  const ComposerState({
    required this.content,
    this.isPosting = false,
    this.hasUnsavedChanges = false,
    required this.placeholderText,
    this.media = const [],
    this.replyPolicy = ReplyPolicy.everyone,
    this.quoting,
    this.poll,
    this.topics = const [],
    this.error,
  });

  /// The server's limit. Named here so the field, the counter and the check
  /// below cannot disagree about it.
  static const maxCharacters = 1000;

  /// How many attachments one post may carry, matching the server. Ten: the
  /// grid shows three and counts the rest, so this is no longer the number of
  /// tiles that fit.
  static const maxMedia = 10;

  /// How many topics one post may be filed under, matching the server.
  static const maxTopics = 3;

  ComposerState copyWith({
    String? content,
    bool? isPosting,
    bool? hasUnsavedChanges,
    String? placeholderText,
    List<PendingMedia>? media,
    ReplyPolicy? replyPolicy,
    QuotedPost? quoting,
    ComposerPoll? poll,
    List<String>? topics,
    String? error,
    bool clearError = false,
    bool clearPoll = false,
  }) {
    return ComposerState(
      content: content ?? this.content,
      isPosting: isPosting ?? this.isPosting,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
      placeholderText: placeholderText ?? this.placeholderText,
      media: media ?? this.media,
      replyPolicy: replyPolicy ?? this.replyPolicy,
      quoting: quoting ?? this.quoting,
      poll: clearPoll ? null : (poll ?? this.poll),
      topics: topics ?? this.topics,
      error: clearError ? null : (error ?? this.error),
    );
  }

  int get charCount => content.characters.length;

  double get charProgress => (charCount / maxCharacters).clamp(0.0, 1.0);

  bool get isOverLimit => charCount > maxCharacters;

  bool get hasMedia => media.isNotEmpty;

  bool get isUploading => media.any((m) => m.isUploading);

  /// True when there is something a draft would be worth keeping.
  bool get hasContent =>
      content.trim().isNotEmpty || media.isNotEmpty || poll != null;

  /// A poll takes the whole post: an answer people are meant to pick between
  /// should not be competing with four photographs above it.
  bool get canAddMedia => media.length < maxMedia && poll == null;

  bool get hasPoll => poll != null;

  /// Whether a voice recording is attached. A post carries one or none.
  bool get hasVoice => media.any((m) => m.isVoice);

  /// Attachments that actually uploaded. Only these are sent.
  bool get hasReadyMedia => media.any((m) => m.isReady);

  /// True when every attachment failed and nothing else would go with it.
  ///
  /// Failed, not merely not ready: this used to be "nothing has uploaded",
  /// which is also what an attachment still uploading looks like, so the
  /// banner saying they had failed came up the moment one was added.
  bool get onlyFailedMedia =>
      content.trim().isEmpty &&
      media.isNotEmpty &&
      media.every((m) => m.error != null);

  /// A post carrying only an attachment is a post; one that is empty and
  /// unattached is not, which is what the server enforces too.
  ///
  /// Checked against *uploaded* attachments, not chosen ones. With pictures
  /// that all failed to upload the old check saw content and enabled Post,
  /// which then sent no text and no media and came back "A post needs text
  /// or an attachment" -- naming a problem the composer was already showing
  /// on every tile.
  ///
  /// An attachment still uploading does not hold the button any more: the
  /// send waits for it ([ComposerNotifier.post]) instead of the writer
  /// waiting for it. A post with nothing ready yet -- only uploads in
  /// flight, and no words -- still does, because it would name no bytes at
  /// all.
  bool get canPost =>
      (content.trim().isNotEmpty || hasReadyMedia) &&
      // A poll needs a question above it and two answers under it, so the
      // Post button is inert until both are there rather than the server
      // rejecting it after the fact.
      (poll == null || (poll!.isComplete && content.trim().isNotEmpty)) &&
      !isPosting &&
      !isOverLimit;
}

class ComposerNotifier extends StateNotifier<ComposerState> {
  final Ref _ref;
  final DraftService _draftService;
  final ImagePicker _picker = ImagePicker();
  Timer? _placeholderTimer;

  /// Uploads still running, by the attachment's path.
  ///
  /// Pressing Post does not wait for these to finish -- that is the point of
  /// it being pressable -- so the send waits for them instead, in [post].
  final Map<String, Future<void>> _inFlightUploads = {};

  /// A change waiting to be written, and the timer that will write it.
  bool _dirty = false;
  Timer? _saveTimer;

  /// How long after a change the draft is written.
  ///
  /// Long enough that typing a sentence is one write and not forty, short
  /// enough that a phone killed mid-sentence loses a couple of words rather
  /// than the post. This is not the three-second poll that used to be here:
  /// nothing is written unless something was edited.
  static const defaultAutosaveDelay = Duration(seconds: 2);

  /// Shortened by tests, which should not wait two seconds to watch a save.
  final Duration _autosaveDelay;

  ComposerNotifier(
    this._ref,
    this._draftService, {
    Duration autosaveDelay = defaultAutosaveDelay,
  })  : _autosaveDelay = autosaveDelay,
        super(
          ComposerState(content: '', placeholderText: _randomPlaceholder()),
        ) {
    _loadDraft();
  }

  static final _placeholders = [
    "What's rattling around your head?",
    'Say something only you can say…',
    'Drop a hot take (or a warm one)',
    'This is your signal — send it',
    'Type, speak, or think-out-loud',
  ];

  static String _randomPlaceholder() => _placeholders[
      DateTime.now().millisecondsSinceEpoch % _placeholders.length];

  /// Every edit, rather than a call at each of the ten places one can happen.
  ///
  /// Saving used to know a list of fields, and the composer grew several it
  /// was never told about -- which is how a poll somebody had filled in came
  /// back from a draft as a bare sentence. Hanging it off the state means a
  /// field added later is kept without anyone remembering to add it here.
  @override
  set state(ComposerState value) {
    super.state = value;
    if (value.hasUnsavedChanges && !value.isPosting) {
      _dirty = true;
      _saveTimer?.cancel();
      _saveTimer = Timer(_autosaveDelay, () => saveDraft());
    }
  }

  /// Opens the composer on a draft chosen from the drafts screen.
  ///
  /// The whole draft, not only its words. Restoring the text alone dropped
  /// the poll, the topics, the reply setting and the quote every time a draft
  /// was opened -- silently, and after the composer had already offered to
  /// save them.
  void restore(ComposerDraft draft) {
    state = ComposerState(
      content: draft.content,
      placeholderText: state.placeholderText,
      replyPolicy: draft.replyPolicy,
      poll: draft.poll,
      topics: draft.topics,
      quoting: draft.quoting,
      hasUnsavedChanges: true,
    );
    // Opening a draft is not editing it, so it does not move to the top of
    // the list for having been looked at.
    _markSaved();
  }

  /// Writes anything pending now rather than in a moment.
  ///
  /// For the app going to the background, where the process can be killed
  /// without warning and a timer that has not fired yet dies with it.
  Future<void> flushDraft() async {
    if (!_dirty) return;
    await saveDraft();
  }

  void _markSaved() {
    _dirty = false;
    _saveTimer?.cancel();
    _saveTimer = null;
  }

  void rotatePlaceholder() {
    state = state.copyWith(placeholderText: _randomPlaceholder());
  }

  void startPlaceholderRotation() {
    _placeholderTimer?.cancel();
    _placeholderTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => rotatePlaceholder(),
    );
  }

  void stopPlaceholderRotation() => _placeholderTimer?.cancel();

  Future<void> _loadDraft() async {
    // Guarded, because this runs while the composer is being built and there
    // is nothing above it to catch a throw. A device with no readable draft
    // store should open an empty composer, not fail to open one.
    try {
      final draft = await _draftService.getLatestDraft();
      if (draft != null && draft.hasContent) {
        state = state.copyWith(
          content: draft.content,
          replyPolicy: draft.replyPolicy,
          poll: draft.poll,
          topics: draft.topics,
          quoting: draft.quoting,
          hasUnsavedChanges: true,
        );
        // What was just read is not a change to write back. Without this the
        // restore rewrites its own row and moves the draft to the top of the
        // list for having been opened.
        _markSaved();
      }
    } catch (error) {
      AppLog.instance.error('composer', 'Draft would not load: $error');
    }
  }

  void updateContent(String value) {
    // No haptic here. This fires on every keystroke, so typing a sentence
    // buzzed the handset forty times.
    state = state.copyWith(
      content: value,
      hasUnsavedChanges: true,
      clearError: true,
    );
  }

  /// Files this post under a topic, or takes it back out.
  ///
  /// Capped rather than refused past the limit: the chip is simply not
  /// selectable once three are on, which is a rule you can see rather than a
  /// message you get after tapping.
  void toggleTopic(String slug) {
    final chosen = [...state.topics];
    if (!chosen.remove(slug)) {
      if (chosen.length >= ComposerState.maxTopics) return;
      chosen.add(slug);
    }
    state = state.copyWith(topics: chosen, hasUnsavedChanges: true);
  }

  void setReplyPolicy(ReplyPolicy policy) {
    HapticFeedback.selectionClick();
    state = state.copyWith(replyPolicy: policy, hasUnsavedChanges: true);
  }

  /// Opens the composer on a post being quoted.
  void quote(QuotedPost post) {
    state = state.copyWith(quoting: post);
  }

  // ---- Attachments --------------------------------------------------------

  /// Picks images or a video and starts uploading them straight away.
  ///
  /// Uploading as they are chosen rather than on send: a slow upload should
  /// happen while the post is still being written, not after the Post button
  /// has been pressed.
  Future<String?> addMedia({required bool video}) async {
    if (!state.canAddMedia) {
      return 'A post can carry at most ${ComposerState.maxMedia} attachments.';
    }

    try {
      final List<XFile> picked;
      if (video) {
        final clip = await _picker.pickVideo(
          source: ImageSource.gallery,
          // image_picker does not compress, so this is the only lever on how
          // big the file arrives. A minute of phone video is already close to
          // the server's limit.
          maxDuration: const Duration(minutes: 1),
        );
        picked = clip == null ? const [] : [clip];
      } else {
        picked = await _picker.pickMultiImage(
          limit: ComposerState.maxMedia - state.media.length,
        );
      }

      if (picked.isEmpty) return null;

      final room = ComposerState.maxMedia - state.media.length;
      for (final file in picked.take(room)) {
        await _attach(file, video: video);
      }
      return null;
    } catch (e) {
      AppLog.instance.error('composer', 'Could not pick media: $e');
      return 'Could not open your gallery.';
    }
  }

  /// Attaches something already downloaded, such as a chosen GIF.
  Future<void> attachFile(String path, MediaKind kind) async {
    await _attach(XFile(path), video: kind == MediaKind.video, kind: kind);
  }

  /// The server's limit, mirrored so an oversized file is refused here rather
  /// than after uploading it and being told 413.
  static const maxAttachmentBytes = 25 * 1024 * 1024;

  Future<void> _attach(
    XFile file, {
    required bool video,
    MediaKind? kind,
  }) {
    // Recorded while it runs, so the send can wait for exactly what is still
    // moving rather than being told to wait at the button.
    // The callback's value matters: an arrow here would return the removed
    // entry, which is the very future whenComplete is chaining on, and the
    // chain would wait for itself forever.
    final running = _attachNow(file, video: video, kind: kind).whenComplete(() {
      _inFlightUploads.remove(file.path);
    });
    _inFlightUploads[file.path] = running;
    return running;
  }

  Future<void> _attachNow(
    XFile file, {
    required bool video,
    MediaKind? kind,
  }) async {
    final resolved = kind ?? (video ? MediaKind.video : MediaKind.image);

    final bytes = await file.length();
    if (bytes > maxAttachmentBytes) {
      state = state.copyWith(
        media: [
          ...state.media,
          PendingMedia(
            path: file.path,
            kind: resolved,
            error: 'That file is larger than '
                '${maxAttachmentBytes ~/ (1024 * 1024)} MB.',
          ),
        ],
      );
      return;
    }

    // Measured here, where the image is already being decoded for the preview.
    // Doing it on the server would mean decoding untrusted image data there
    // for a number used only for layout.
    var width = 0;
    var height = 0;
    if (resolved != MediaKind.video) {
      final size = await _decodeSize(file.path);
      width = size.$1;
      height = size.$2;
    }

    var pending = PendingMedia(
      path: file.path,
      kind: resolved,
      width: width > 0 ? width : null,
      height: height > 0 ? height : null,
    );

    // Shown before the still is ready, so choosing a clip does not leave the
    // composer looking like nothing happened while a frame is decoded.
    state = state.copyWith(
      media: [...state.media, pending],
      hasUnsavedChanges: true,
    );

    if (resolved == MediaKind.video) {
      // The still is both the preview in the tray and the picture every list
      // later draws the post with. Its dimensions are the clip's own, with the
      // file's rotation already applied -- which is why they are read from the
      // frame rather than from the player, whose size for a portrait phone
      // recording is the landscape frame it is stored as.
      final still = await extractVideoStill(file.path);
      if (still != null) {
        pending = pending.copyWith(
          thumbnailPath: still.path,
          width: still.width,
          height: still.height,
        );
      }
      // The composer may have been cleared while the frame was decoding.
      if (!state.media.any((m) => m.path == pending.path)) return;
      _replaceMedia(pending.path, pending);
    }

    try {
      final uploaded =
          await _ref.read(feedRepositoryProvider).uploadMedia(pending);
      _replaceMedia(pending.path, uploaded);
    } catch (e) {
      _replaceMedia(
        pending.path,
        pending.copyWith(error: describeApiError(e, sessionIsLive: true)),
      );
      AppLog.instance.error('composer', 'Attachment upload failed: $e');
    }
  }

  Future<(int, int)> _decodeSize(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final descriptor = await ui.instantiateImageCodec(bytes);
      final frame = await descriptor.getNextFrame();
      final size = (frame.image.width, frame.image.height);
      frame.image.dispose();
      descriptor.dispose();
      return size;
    } catch (_) {
      // Not fatal: without dimensions the grid falls back to a fixed box.
      return (0, 0);
    }
  }

  void removeMedia(String path) {
    state = state.copyWith(
      media: state.media.where((m) => m.path != path).toList(),
      hasUnsavedChanges: true,
    );
  }

  void describeMedia(String path, String alt) {
    state = state.copyWith(
      media: [
        for (final m in state.media) m.path == path ? m.copyWith(alt: alt) : m,
      ],
    );
  }

  /// Retries one failed upload without disturbing the others.
  Future<void> retryMedia(String path) async {
    final failed = state.media.where((m) => m.path == path).firstOrNull;
    if (failed == null) return;

    _replaceMedia(path, failed.copyWith(clearError: true));
    try {
      final uploaded =
          await _ref.read(feedRepositoryProvider).uploadMedia(failed);
      _replaceMedia(path, uploaded);
    } catch (e) {
      _replaceMedia(
        path,
        failed.copyWith(error: describeApiError(e, sessionIsLive: true)),
      );
    }
  }

  void _replaceMedia(String path, PendingMedia updated) {
    state = state.copyWith(
      media: [for (final m in state.media) m.path == path ? updated : m],
    );
  }

  // ---- Sending ------------------------------------------------------------

  /// Publishes the post and puts it at the top of the feed.
  ///
  /// This used to sleep for a second, print the content to the debug console
  /// and clear the box. The Post button reported success every time and no
  /// post was ever written.
  /// Attaches a blank poll, or removes the one already there.
  ///
  /// Removing does not ask: nothing has been posted, and the answers are two
  /// short strings that are quick to retype. Attaching one clears any
  /// attachments, because a post carries either.
  void togglePoll() {
    if (state.poll != null) {
      state = state.copyWith(clearPoll: true, hasUnsavedChanges: true);
      return;
    }
    state = state.copyWith(
      poll: ComposerPoll.blank(),
      media: const [],
      hasUnsavedChanges: true,
    );
  }

  void setPoll(ComposerPoll poll) {
    state = state.copyWith(poll: poll, hasUnsavedChanges: true);
  }

  /// Attaches a finished voice recording and uploads it.
  ///
  /// Only ever one: a post is a voice post or it is not, and two recordings
  /// stacked in one post give a reader no way to know which to play first.
  Future<void> attachVoice(PendingMedia recording) async {
    state = state.copyWith(
      // Replaces rather than appends, and clears any pictures: a voice post
      // carries its own attachment and nothing else.
      media: [recording],
      clearPoll: true,
      hasUnsavedChanges: true,
      clearError: true,
    );

    final running = _uploadVoice(recording).whenComplete(() {
      _inFlightUploads.remove(recording.path);
    });
    _inFlightUploads[recording.path] = running;
    await running;
  }

  Future<void> _uploadVoice(PendingMedia recording) async {
    try {
      final uploaded =
          await _ref.read(feedRepositoryProvider).uploadMedia(recording);
      _replaceMedia(recording.path, uploaded);
    } catch (e) {
      _replaceMedia(
        recording.path,
        recording.copyWith(error: describeApiError(e, sessionIsLive: true)),
      );
      AppLog.instance.error('composer', 'Voice upload failed: \$e');
    }
  }

  /// Set by [post] when the post went out but part of it did not come back.
  ///
  /// Not part of the state: the composer clears itself on a successful post,
  /// and this has to outlive that so the screen can say what happened.
  String? _warning;

  /// The warning from the last post, if any. Reading it clears it.
  String? takeWarning() {
    final warning = _warning;
    _warning = null;
    return warning;
  }

  /// The post the last [post] made, for the screen to offer to open. Kept
  /// out of the state for the same reason as [_warning].
  String? _postedId;

  /// The id of the post just made, if one was. Reading it clears it.
  String? takePostedId() {
    final id = _postedId;
    _postedId = null;
    return id;
  }

  Future<bool> post() async {
    if (!state.canPost) return false;

    state = state.copyWith(isPosting: true, clearError: true);
    HapticFeedback.mediumImpact();

    // The send waits for the bytes it names; the button did not wait for
    // them, and that is the whole point of it being pressable. Attachments
    // still going up settle here -- failures carry their own errors into the
    // tray -- and only the ones that made it are named in the create.
    if (_inFlightUploads.isNotEmpty) {
      await Future.wait(_inFlightUploads.values.toList());
    }

    final attachedPoll = state.poll;
    final attachedMedia = state.media.where((m) => m.isReady).length;
    _warning = null;
    _postedId = null;

    try {
      final FeedPost created = await _ref.read(feedRepositoryProvider).create(
            state.content.trim(),
            media: state.media,
            quotedPostId: state.quoting?.id,
            replyPolicy: state.replyPolicy,
            poll: state.poll,
            topics: state.topics,
            // One send, one id: if the answer to this request never arrives
            // and the send is tried again, the server answers with the post
            // that already exists rather than writing a second one.
            clientRequestId: clientRequestId(),
          );

      // The post is written either way, so this is not a failure to retry --
      // but it is not a success to report as one. A poll that goes out and
      // comes back missing means the server did not store it, and saying so
      // is the difference between a bug and a mystery.
      if (attachedPoll != null && created.poll == null) {
        _warning = 'Your post went out, but its poll was not saved. '
            'The server did not return one.';
        AppLog.instance.error(
          'composer',
          'Post ${created.id} came back without the poll that was sent '
              '(${attachedPoll.filled.length} answers).',
        );
      } else if (attachedMedia > 0 && created.media.length < attachedMedia) {
        _warning = 'Your post went out, but not every attachment was saved.';
        AppLog.instance.error(
          'composer',
          'Post ${created.id} came back with ${created.media.length} of '
              '$attachedMedia attachments.',
        );
      }

      _postedId = created.id;

      // Straight to the top of the feed, so the post is visible the moment
      // the screen closes rather than after the next refresh.
      _ref
          .read(postListProvider(PostListSource.recent).notifier)
          .prepend(created);

      final draftId = _draftService.currentDraftId;
      if (draftId != null) await _draftService.deleteDraft(draftId);

      clear();
      return true;
    } catch (e) {
      final message = describeApiError(e, sessionIsLive: true);
      AppLog.instance.error('composer', 'Post failed: $message');
      // The text stays put. Losing what someone wrote because the network
      // blinked is worse than the failure itself.
      state = state.copyWith(isPosting: false, error: message);
      // And written to the device now rather than at the next debounce: a
      // failed post is exactly when somebody force-quits the app, and until
      // this the text existed only in memory.
      await saveDraft();
      return false;
    }
  }

  /// Keeps what has been written so it survives leaving the screen -- or the
  /// app being killed with the composer still open.
  ///
  /// Attachments are not kept: they live in a cache directory the system may
  /// clear, so a restored draft would point at files that are no longer there.
  /// Everything else the composer holds is.
  Future<void> saveDraft() async {
    _markSaved();
    // A post that is only a photograph therefore has nothing to save, and a
    // row written for it would come back empty.
    if (state.content.trim().isEmpty && state.poll == null) return;

    try {
      await _draftService.saveDraft(
        content: state.content,
        replyPolicy: state.replyPolicy,
        poll: state.poll,
        topics: state.topics,
        quoting: state.quoting,
      );
    } catch (error) {
      // Logged rather than shown. The reader is writing a post, and a device
      // whose draft store will not take a write is not something they can act
      // on mid-sentence -- but it must not disappear either.
      AppLog.instance.error('composer', 'Draft would not save: $error');
    }
  }

  Future<void> discardDraft() async {
    final id = _draftService.currentDraftId;
    if (id != null) await _draftService.deleteDraft(id);
    clear();
  }

  void clear() {
    _markSaved();
    state = ComposerState(content: '', placeholderText: _randomPlaceholder());
  }

  @override
  void dispose() {
    _placeholderTimer?.cancel();
    _saveTimer?.cancel();
    super.dispose();
  }
}
