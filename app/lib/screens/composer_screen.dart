import '../l10n/app_localizations.dart';

// lib/screens/composer_screen.dart
import 'dart:async';

import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import '../widgets/vinyl_preview.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../models/feed_post.dart';
import '../models/post_media.dart';
import '../providers/composer_provider.dart';
import '../providers/current_user_provider.dart';
import '../routes.dart';
import '../utils/mention_token.dart';
import '../services/share_inbox.dart';
import '../widgets/app_sheet.dart';
import '../widgets/post_note_card.dart';
import '../widgets/create_post/char_counter.dart';
import '../widgets/create_post/poll_editor.dart';
import '../widgets/create_post/voice_recorder_sheet.dart';
import '../widgets/create_post/url_preview.dart';
import '../widgets/draft_sheet.dart';
import '../widgets/gif_picker_sheet.dart';
import '../widgets/interaction_settings_sheet.dart';
import '../widgets/media_tray.dart';
import '../widgets/mention_picker_sheet.dart';
import '../widgets/quoted_post_card.dart';
import '../widgets/toast.dart';
import '../widgets/topic_picker.dart';
import '../widgets/kyron_app_bar.dart';
import '../widgets/action_button.dart';

/// Writing a post.
///
/// The screen this replaces had a ribbon of five controls, of which one did
/// anything: privacy and scheduling the API has never accepted, an AI Assist
/// panel that opened a "coming soon" card, a media picker whose attachments
/// were dropped on send, and hashtag, mention and voice buttons that were
/// empty TODOs. The Post button itself slept for a second, printed to the
/// console and cleared the box without writing anything.
class ComposerScreen extends ConsumerStatefulWidget {
  /// Set when the composer was opened to quote a post.
  final QuotedPost? quoting;

  /// Opens with a blank poll already attached.
  final bool startWithPoll;

  /// Opens the voice recorder straight away, for the Voice post entry on the
  /// create menu.
  final bool startWithVoice;

  /// Text and pictures another app shared, to start the post with.
  final SharedContent? shared;

  const ComposerScreen({
    super.key,
    this.quoting,
    this.startWithPoll = false,
    this.startWithVoice = false,
    this.shared,
  });

  @override
  ConsumerState<ComposerScreen> createState() => _ComposerScreenState();
}

class _ComposerScreenState extends ConsumerState<ComposerScreen>
    with WidgetsBindingObserver {
  late final TextEditingController _textController;
  final FocusNode _focusNode = FocusNode();

  /// Held rather than read from [ref] on demand, because [dispose] needs it
  /// after this widget has already been taken off the tree.
  late final ComposerNotifier _notifier;

  int _draftCount = 0;
  PreviewSong? _preview;

  Future<void> _chooseMusic() async {
    FocusScope.of(context).unfocus();
    final song = await chooseMusic(context);
    if (mounted && song != null) setState(() => _preview = song);
  }

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _notifier = ref.read(composerProvider.notifier);
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final quoting = widget.quoting;
      if (quoting != null) {
        ref.read(composerProvider.notifier).quote(quoting);
      }

      // Only when there is not one already: arriving here from the create
      // menu with a restored draft that has a poll would otherwise throw the
      // draft's answers away.
      if (widget.startWithPoll && ref.read(composerProvider).poll == null) {
        ref.read(composerProvider.notifier).togglePoll();
      }

      // Only when nothing is attached yet, so arriving here over a restored
      // draft does not throw its recording away.
      if (widget.startWithVoice && ref.read(composerProvider).media.isEmpty) {
        unawaited(_recordVoice());
      }

      // A share goes after whatever is already being written rather than
      // over it: a half-written post is somebody's work.
      final shared = widget.shared;
      if (shared != null) {
        final notifier = ref.read(composerProvider.notifier);
        final text = shared.text;
        if (text != null) {
          final existing = ref.read(composerProvider).content.trimRight();
          notifier.updateContent(
            existing.isEmpty ? text : '$existing\n\n$text',
          );
        }
        for (final path in shared.files) {
          if (!ref.read(composerProvider).canAddMedia) break;
          unawaited(notifier.attachFile(path, MediaKind.image));
        }
      }

      // The provider may already hold a restored draft.
      final content = ref.read(composerProvider).content;
      if (content.isNotEmpty && _textController.text.isEmpty) {
        _textController.value = TextEditingValue(
          text: content,
          selection: TextSelection.collapsed(offset: content.length),
        );
      }
      _focusNode.requestFocus();
      _countDrafts();
      // The composer holds five placeholders and a method to cycle them, and
      // nothing had ever called it: the box showed whichever one the clock
      // landed on and then kept it for as long as the screen was open.
      ref.read(composerProvider.notifier).startPlaceholderRotation();
    });
  }

  Future<void> _countDrafts() async {
    // Through the provider, not the singleton. The seam is there so the store
    // can be replaced -- by a test, or by a device with none -- and reaching
    // past it made this the one place an override did not apply.
    final count = await ref.read(draftServiceProvider).count();
    if (mounted) setState(() => _draftCount = count);
  }

  /// Writes the draft when the app goes away.
  ///
  /// The autosave debounce is a couple of seconds, and the process can be
  /// killed in the background without warning: a timer that has not fired
  /// yet dies with it, taking the last sentence somebody typed.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_notifier.flushDraft());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // The provider outlives this screen -- it is where an unsent post is kept
    // -- so a timer started here has to be stopped here, or it goes on
    // rotating a placeholder nobody is looking at for the rest of the session.
    _notifier.stopPlaceholderRotation();
    // Leaving by any route other than the draft sheet -- a pop from code, a
    // route swapped underneath -- still keeps what was written.
    unawaited(_notifier.flushDraft());
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final state = ref.watch(composerProvider);

    // A draft restored after this screen was built.
    //
    // Reading one off the device takes longer than a frame, so the sync in
    // initState almost always ran while the state was still empty and the
    // draft never reached the box: the counter under it showed the restored
    // characters while the box showed nothing, and the first thing typed
    // replaced what had been recovered. Only ever fills an empty box, so it
    // cannot overwrite what somebody is in the middle of writing.
    ref.listen<ComposerState>(composerProvider, (previous, next) {
      if (next.content.isNotEmpty && _textController.text.isEmpty) {
        _textController.value = TextEditingValue(
          text: next.content,
          selection: TextSelection.collapsed(offset: next.content.length),
        );
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _close();
      },
      child: Scaffold(
        appBar: KyronAppBar(
          titleSpacing: 0,
          leading: IconButton(
            icon: const Icon(Iconsax.close_circle_copy),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: _close,
          ),
          title: Text(
            state.quoting == null
                ? AppLocalizations.of(context).newPost
                : AppLocalizations.of(context).quotePost,
          ),
          actions: [
            _DraftsButton(count: _draftCount, onTap: _openDrafts),
            const SizedBox(width: SpacingTokens.space4),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: SpacingTokens.space16,
              ),
              // ActionButton rather than a bare FilledButton, and the
              // difference is not cosmetic: the design system's button themes
              // set `minimumSize: Size.fromHeight(40)`, which is Flutter's way
              // of writing *infinite width*. That is right for the full-width
              // call to action at the foot of a form and fatal in an app bar,
              // where the actions row hands its children an unbounded width --
              // the button asked for an infinite one, failed
              // `BoxConstraints.debugAssertIsValid`, and was not drawn at all.
              // There was no Post button on this screen, and the toolbar it
              // broke stacked Drafts on top of the close button.
              //
              // `busy` is the same spinner, swapped in without the button
              // changing size.
              child: ActionButton(
                label: AppLocalizations.of(context).post,
                compact: true,
                busy: state.isPosting,
                onPressed: state.canPost && _preview == null ? _handlePost : null,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (state.error != null)
                _ErrorBanner(
                  message: state.error!,
                  onRetry: state.canPost && _preview == null ? _handlePost : null,
                )
              else if (state.onlyFailedMedia)
                _ErrorBanner(
                  message: AppLocalizations.of(context).ui(
                    'ui_composer_uploads_failed',
                    'Those attachments did not upload. Tap one to try again, or remove it.',
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(SpacingTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _AuthorLine(),
                      const SizedBox(height: SpacingTokens.space8),
                      _InteractionButton(policy: state.replyPolicy),
                      const SizedBox(height: SpacingTokens.space8),
                      _composerField(scheme),
                      if (state.note != null)
                        PostNoteCard(
                          state.note!,
                          edit: _editNote,
                          remove: _confirmRemoveNote,
                        ),
                      if (_preview != null)
                        VinylPreview(
                          song: _preview!,
                          remove: () => setState(() => _preview = null),
                        ),
                      MediaTray(
                        media: state.media,
                        onRemove:
                            ref.read(composerProvider.notifier).removeMedia,
                        onRetry: ref.read(composerProvider.notifier).retryMedia,
                        onDescribe: _describe,
                      ),
                      if (state.quoting != null) ...[
                        const SizedBox(height: SpacingTokens.space12),
                        QuotedPostCard(post: state.quoting!),
                      ],
                      const PollEditor(),
                      // Under the box rather than in the toolbar: filing is
                      // something you do to what you have written, so it
                      // belongs after it.
                      const TopicPicker(),
                      // Suppressed while a poll is attached: the card would
                      // sit under the answers and make it unclear which the
                      // reader is meant to act on.
                      if (state.poll == null) const UrlPreview(),
                    ],
                  ),
                ),
              ),
              const CharCounter(),
              _toolbar(scheme, state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _composerField(ColorScheme scheme) {
    return TextField(
      controller: _textController,
      focusNode: _focusNode,
      maxLines: null,
      minLines: 4,
      autocorrect: true,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      onChanged: ref.read(composerProvider.notifier).updateContent,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4),
      decoration: InputDecoration(
        hintText: _localizedPlaceholder(
          context,
          ref.watch(composerProvider.select((s) => s.placeholderText)),
        ),
        hintStyle: TextStyle(color: scheme.onSurface.withValues(alpha: .5)),
        border: InputBorder.none,
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        // The screen has its own counter under the field; the built-in one
        // rendered a second, differently formatted count beside it.
        counterText: '',
      ),
    );
  }

  Widget _toolbar(ColorScheme scheme, ComposerState state) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: scheme.outline.withValues(alpha: .15),
            width: .5,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _tool(
            icon: Iconsax.gallery_copy,
            tooltip: AppLocalizations.of(context).literaladdAPhoto,
            enabled: state.canAddMedia,
            onTap: () => _addMedia(video: false),
          ),
          _tool(
            icon: Iconsax.video_copy,
            tooltip: AppLocalizations.of(context).literaladdAVideo,
            enabled: state.canAddMedia,
            onTap: () => _addMedia(video: true),
          ),
          if (const bool.fromEnvironment('KYRON_MUSIC_PREVIEW') &&
              !kIsWeb && defaultTargetPlatform == TargetPlatform.android)
            _tool(
              icon: Iconsax.music_copy,
              tooltip: 'Add music',
              active: _preview != null,
              enabled: !state.hasVoice,
              onTap: _chooseMusic,
            ),
          _tool(
            icon: Iconsax.microphone_copy,
            tooltip: AppLocalizations.of(context).literalrecordAVoicePost,
            enabled: !state.hasVoice && _preview == null,
            onTap: _recordVoice,
          ),
          _tool(
            icon: Iconsax.chart_2_copy,
            tooltip: state.hasPoll
                ? AppLocalizations.of(context).literalremoveThePoll
                : AppLocalizations.of(context).literaladdAPoll,
            // Not disabled with attachments present -- it swaps to a poll and
            // clears them, which the notifier does deliberately. Greying it
            // out would leave no way to change your mind.
            active: state.hasPoll,
            onTap: ref.read(composerProvider.notifier).togglePoll,
          ),
          _tool(
            icon: Iconsax.more_copy,
            tooltip: AppLocalizations.of(context).ui('ui_more', 'More'),
            onTap: () => _showMore(state),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemoveNote() async {
    final labels = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(noteLabel(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(labels.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(labels.remove),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _notifier.removeNote();
    if (mounted) await _countDrafts();
  }

  Future<void> _editNote() async {
    _focusNode.unfocus();
    final initial = ref.read(composerProvider).note;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => NoteEditor(
          initial: initial,
          onChanged: _notifier.setNote,
        ),
      ),
    );
    if (!mounted) return;
    if (initial != null && ref.read(composerProvider).note == null) {
      await _notifier.removeNote();
    } else {
      await _notifier.flushDraft();
    }
    if (mounted) await _countDrafts();
  }

  Future<void> _showMore(ComposerState state) async {
    final labels = AppLocalizations.of(context);
    final action = await showModalBottomSheet<VoidCallback>(
      context: context,
      builder: (sheet) => SafeArea(
        top: false,
        child: ListView(
          shrinkWrap: true,
          children: [
            const SheetHandle(),
            ListTile(
              leading: const Icon(Iconsax.note_text_copy),
              title: Text(noteLabel(context)),
              onTap: () => Navigator.pop<VoidCallback>(sheet, _editNote),
            ),
            ListTile(
              leading: const Icon(Iconsax.emoji_happy_copy),
              title: Text(labels.literaladdAGif),
              enabled: state.canAddMedia,
              onTap: () => Navigator.pop<VoidCallback>(sheet, _addGif),
            ),
            ListTile(
              leading: const Icon(Iconsax.hashtag_copy),
              title: Text(labels.literaladdAHashtag),
              onTap: () =>
                  Navigator.pop<VoidCallback>(sheet, () => _insert('#')),
            ),
            ListTile(
              leading: const Icon(Iconsax.tag_user_copy),
              title: Text(labels.literaltagSomeone),
              onTap: () => Navigator.pop<VoidCallback>(sheet, _tagSomeone),
            ),
          ],
        ),
      ),
    );
    if (mounted) action?.call();
  }

  Widget _tool({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool enabled = true,
    bool active = false,
  }) {
    return IconButton(
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      color: active ? Theme.of(context).colorScheme.primary : null,
      onPressed: enabled ? onTap : null,
    );
  }

  /// Opens the recorder and attaches whatever comes back.
  Future<void> _recordVoice() async {
    final recording = await VoiceRecorderSheet.show(context);
    if (recording == null || !mounted) return;
    await ref.read(composerProvider.notifier).attachVoice(recording);
  }

  Future<void> _addMedia({required bool video}) async {
    final message =
        await ref.read(composerProvider.notifier).addMedia(video: video);
    if (message != null && mounted) {
      Toast.show(context, message);
    }
  }

  Future<void> _addGif() async {
    final path = await GifPickerSheet.show(context);
    if (path == null || !mounted) return;
    await ref.read(composerProvider.notifier).attachFile(path, MediaKind.gif);
  }

  Future<void> _describe(PendingMedia item) async {
    final alt = await askForAltText(context, item.alt);
    if (alt == null || !mounted) return;
    ref.read(composerProvider.notifier).describeMedia(item.path, alt);
  }

  Future<void> _openDrafts() async {
    await Navigator.pushNamed(context, Routes.drafts);
    if (!mounted) return;

    // The drafts screen may have loaded one into the composer.
    final content = ref.read(composerProvider).content;
    _textController.value = TextEditingValue(
      text: content,
      selection: TextSelection.collapsed(offset: content.length),
    );
    await _countDrafts();
  }

  /// Finds somebody and writes their handle in.
  ///
  /// This button used to insert a bare '@' and leave the writer to remember a
  /// handle exactly, character for character -- and a handle that does not
  /// match an account is not a tag, it is grey text. If the caret is already
  /// in a half-typed mention the picker opens on it and replaces it.
  Future<void> _tagSomeone() async {
    final value = _textController.value;
    final caret =
        value.selection.isValid ? value.selection.end : value.text.length;
    final typing = mentionAt(value.text, caret);

    final handle = await MentionPickerSheet.show(
      context,
      initialQuery: typing?.query ?? '',
    );
    if (handle == null || !mounted) return;

    final updated = insertMention(_textController.value, handle);
    _textController.value = updated;
    ref.read(composerProvider.notifier).updateContent(updated.text);
    _focusNode.requestFocus();
  }

  /// Puts [text] where the cursor is and leaves the cursor after it, so typing
  /// carries straight on. Appending to the end would drop a stray '#' at the
  /// bottom of whatever was being edited mid-sentence.
  void _insert(String text) {
    HapticFeedback.selectionClick();
    final value = _textController.value;
    final selection = value.selection;
    final base = value.text;

    final start = selection.isValid ? selection.start : base.length;
    final end = selection.isValid ? selection.end : base.length;
    final updated = base.replaceRange(start, end, text);

    _textController.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + text.length),
    );
    ref.read(composerProvider.notifier).updateContent(updated);
    _focusNode.requestFocus();
  }

  Future<void> _handlePost() async {
    final posted = await ref.read(composerProvider.notifier).post();
    if (!mounted || !posted) return;

    // Sending, not "Posted": the post is in the send queue now, not on the
    // server yet, and the copy does not get ahead of the truth.
    final l10n = AppLocalizations.of(context);

    HapticFeedback.successNotification();
    _textController.clear();
    // Held before the pop: the button is pressed after this screen has gone.
    final navigator = Navigator.of(context);
    navigator.pop();
    Toast.show(
      context,
      l10n.ui('ui_toast_sending', 'Sending…'),
      icon: Iconsax.tick_circle,
    );
  }

  /// Closing with something written offers to keep it. Closing straight away
  /// throws away what was typed; refusing to close is worse.
  Future<void> _close() async {
    final notifier = ref.read(composerProvider.notifier);
    // A send in flight is not a draft to save: it is already leaving. The
    // notifier outlives this screen, so the send finishes and the post lands
    // whether the composer is open or not.
    if (ref.read(composerProvider).isPosting) {
      if (mounted) Navigator.pop(context);
      return;
    }
    if (!ref.read(composerProvider).hasContent) {
      notifier.clear();
      if (mounted) Navigator.pop(context);
      return;
    }

    final choice = await DraftSheet.show(context);
    if (!mounted) return;

    switch (choice) {
      case DraftChoice.keepEditing:
        return;
      case DraftChoice.save:
        await notifier.saveDraft();
        notifier.clear();
        if (!mounted) return;
        final navigator = Navigator.of(context);
        navigator.pop();
        Toast.show(
          context,
          AppLocalizations.of(context).literaldraftSaved,
          icon: Iconsax.archive_tick,
          action: ToastAction(
            AppLocalizations.of(context).drafts,
            () => navigator.pushNamed(Routes.drafts),
          ),
        );
      case DraftChoice.discard:
        await notifier.discardDraft();
        if (mounted) Navigator.pop(context);
    }
  }
}

String _localizedPlaceholder(BuildContext context, String value) =>
    switch (value) {
      "What's rattling around your head?" => AppLocalizations.of(context).ui(
          'composer_placeholder_rattling',
          "What's rattling around your head?",
        ),
      'Say something only you can say…' => AppLocalizations.of(
          context,
        ).ui('composer_placeholder_say', 'Say something only you can say…'),
      'Drop a hot take (or a warm one)' => AppLocalizations.of(
          context,
        ).ui(
            'composer_placeholder_hot_take', 'Drop a hot take (or a warm one)'),
      'This is your signal — send it' => AppLocalizations.of(
          context,
        ).ui('composer_placeholder_signal', 'This is your signal — send it'),
      'Type, speak, or think-out-loud' => AppLocalizations.of(
          context,
        ).ui('composer_placeholder_think', 'Type, speak, or think-out-loud'),
      _ => value,
    };
String _localizedReplyLabel(BuildContext context, ReplyPolicy policy) =>
    switch (policy) {
      ReplyPolicy.everyone => AppLocalizations.of(
          context,
        ).ui('reply_anyone', 'Anyone can interact'),
      ReplyPolicy.followers => AppLocalizations.of(
          context,
        ).ui('reply_followers', 'People who follow you'),
      ReplyPolicy.mentioned => AppLocalizations.of(
          context,
        ).ui('reply_mentioned', 'People you mention'),
      ReplyPolicy.nobody => AppLocalizations.of(
          context,
        ).ui('reply_nobody', 'Nobody can reply'),
    };

/// The reply setting, as a chip under the author line.
class _InteractionButton extends ConsumerWidget {
  final ReplyPolicy policy;

  const _InteractionButton({required this.policy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () async {
        final chosen = await InteractionSettingsSheet.show(context, policy);
        if (chosen != null) {
          ref.read(composerProvider.notifier).setReplyPolicy(chosen);
        }
      },
      borderRadius: BorderRadius.circular(RadiusTokens.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: SpacingTokens.space12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(RadiusTokens.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconsax.global_copy, size: 14, color: scheme.primary),
            const SizedBox(width: SpacingTokens.space4),
            Text(
              _localizedReplyLabel(context, policy),
              style: TextStyle(
                fontSize: TypographyTokens.fontSize2,
                fontWeight: FontWeight.w600,
                color: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DraftsButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _DraftsButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).drafts;
    return IconButton(
      tooltip: count == 0 ? label : '$label ($count)',
      onPressed: onTap,
      icon: const Icon(Iconsax.document_text_copy, size: 22),
    );
  }
}

class _AuthorLine extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider).asData?.value;

    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: scheme.primary.withValues(alpha: 0.2),
          foregroundImage:
              user?.avatarUrl == null ? null : NetworkImage(user!.avatarUrl!),
          child: Icon(Iconsax.user_copy, size: 18, color: scheme.primary),
        ),
        const SizedBox(width: SpacingTokens.space12),
        Expanded(
          child: Text(
            user?.displayName ??
                AppLocalizations.of(context)
                    .ui('ui_composer_posting_as_you', 'Posting as you'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _ErrorBanner({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      color: scheme.errorContainer,
      padding: const EdgeInsets.symmetric(
        horizontal: SpacingTokens.space16,
        vertical: SpacingTokens.space12,
      ),
      child: Row(
        children: [
          Icon(
            Iconsax.warning_2_copy,
            size: 18,
            color: scheme.onErrorContainer,
          ),
          const SizedBox(width: SpacingTokens.space8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: TypographyTokens.fontSize2,
                color: scheme.onErrorContainer,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).retry),
            ),
        ],
      ),
    );
  }
}
