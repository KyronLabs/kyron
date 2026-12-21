import 'package:kyron_app/models/music_clip.dart';
import '../l10n/app_localizations.dart';

// lib/screens/comment_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../models/feed_post.dart' show FeedAuthor;
import '../models/post_comment.dart';
import '../models/post_media.dart' show MediaKind;
import '../providers/current_user_provider.dart';
import '../providers/comment_thread_provider.dart';
import '../providers/composer_provider.dart' show sendOutboxProvider;
import '../providers/feed_provider.dart' show feedRepositoryProvider;
import '../repositories/moderation_repository.dart' show ReportTarget;
import '../routes.dart';
import '../models/feed_post.dart' show PostSendState;
import '../services/send_outbox.dart';
import 'report_screen.dart';
import '../utils/thread_layout.dart';
import '../utils/media_basket.dart';
import '../utils/client_request_id.dart';
import '../widgets/comment_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/jump_to_end.dart';
import '../widgets/gif_picker_sheet.dart';
import '../widgets/gift_sheet.dart';
import '../widgets/reply_bar.dart';
import '../widgets/thread.dart';
import '../widgets/toast.dart';
import '../widgets/skeleton.dart';
import '../widgets/kyron_app_bar.dart';

/// One comment, and the conversation under it.
///
/// A reply used to be reachable only by expanding it in place on the post,
/// which meant a long exchange was read through a keyhole and could not be
/// linked to. This is that exchange on its own page, threaded, with the
/// comment it is about at the top.
class CommentScreen extends ConsumerStatefulWidget {
  final String commentId;

  const CommentScreen({super.key, required this.commentId});

  @override
  ConsumerState<CommentScreen> createState() => _CommentScreenState();
}

class _CommentScreenState extends ConsumerState<CommentScreen> {
  final _box = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  MusicClip? _music;
  PostComment? _replyingTo;

  /// The same basket the post composer and the chat use, so a reply can carry
  /// a picture without this screen growing its own upload code.
  late final MediaBasket _media = MediaBasket(ref.read(feedRepositoryProvider))
    ..addListener(_onMedia);

  @override
  void dispose() {
    _box.dispose();
    _focus.dispose();
    _scroll.dispose();
    _media.removeListener(_onMedia);
    _media.dispose();
    super.dispose();
  }

  void _onMedia() {
    if (mounted) setState(() {});
  }

  Future<void> _attachFromGallery() async {
    final choice = await pickReplyAttachment(context);
    if (choice == null || !mounted) return;
    final message = switch (choice) {
      ReplyAttachment.photo => await _media.attach(video: false),
      ReplyAttachment.camera => await _media.capture(),
      ReplyAttachment.video => await _media.attach(video: true),
    };
    if (message != null && mounted) Toast.show(context, message);
  }

  Future<void> _attachGif() async {
    final path = await GifPickerSheet.show(context);
    if (path == null || !mounted) return;
    final message = await _media.attachFile(path, MediaKind.gif);
    if (message != null && mounted) Toast.show(context, message);
  }

  CommentThreadNotifier get _notifier =>
      ref.read(commentThreadProvider(widget.commentId).notifier);

  void _replyTo(PostComment comment) {
    setState(() => _replyingTo = comment);
    _focus.requestFocus();
  }

  Future<void> _act(CommentAction action, PostComment comment) async {
    switch (action) {
      case CommentAction.openThread:
        if (comment.id != widget.commentId) _open(comment);
      case CommentAction.report:
        await ReportScreen.open(
          context,
          target: ReportTarget.comment,
          targetId: comment.id,
          subject: 'this comment',
        );
      case CommentAction.delete:
        final gone = await _confirmDelete();
        if (!gone) return;
        final error = await _notifier.delete(comment);
        if (!mounted) return;
        if (error != null) {
          Toast.show(context, error);
        } else if (comment.id == widget.commentId) {
          Navigator.pop(context);
        }
      case CommentAction.copy:
        break; // Handled inside the tile, which owns the clipboard.
    }
  }

  Future<bool> _confirmDelete() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context).deleteThisComment),
          content: Text(AppLocalizations.of(context).itWillBeRemoved),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppLocalizations.of(context).delete),
            ),
          ],
        ),
      ) ??
      false;

  void _open(PostComment comment) =>
      Navigator.pushNamed(context, Routes.comment, arguments: comment.id);

  /// Whether there is something to send. A picture on its own is a reply;
  /// an empty box is not. An attachment still uploading is fine: the send
  /// hands it to the queue, which waits for it rather than the writer
  /// waiting for it.
  bool get _canSend =>
      _music != null || _box.text.trim().isNotEmpty || _media.items.isNotEmpty;

  Future<void> _send() async {
    final text = _box.text.trim();
    final state = ref.read(commentThreadProvider(widget.commentId));
    final postId = state.postId;
    final parent = _replyingTo ?? state.root;
    if (!_canSend || postId == null || parent == null) return;

    // One send, one id: a retry cannot become a second reply.
    final send = OutboxSend(
      music: _music,
      id: clientRequestId(),
      content: text,
      media: List.of(_media.items),
      postId: postId,
      parentId: parent.id,
      createdAt: DateTime.now(),
    );

    // The reply appears now, from the device's own state -- the words, the
    // attachments as the tray shows them -- with a clock saying it is not on
    // the server yet. The queue does the work of making it true.
    final me = ref.read(currentUserProvider).value;
    final drawn = PostComment(
      music: send.music,
      id: send.id,
      content: text,
      createdAt: send.createdAt,
      author: FeedAuthor(
        id: me?.id ?? '',
        name: me?.name,
        username: me?.username,
        avatarUrl: me?.avatarUrl,
        verified: me?.verified ?? false,
      ),
      parentId: parent.id,
      mine: true,
      postId: postId,
      media: [for (final item in send.media) item.asPlaceholder],
      sendState: PostSendState.sending,
    );
    ref
        .read(pendingRepliesProvider.notifier)
        .add(drawn, send, threadRootId: widget.commentId);

    // The uploads still going up belong to the send now.
    await ref.read(sendOutboxProvider).enqueue(send, uploads: _media.uploads);

    _box.clear();
    _media.clear();
    setState(() {
      _music = null;
      _replyingTo = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(commentThreadProvider(widget.commentId));

    return Scaffold(
      appBar: KyronAppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy),
          onPressed: () => Navigator.pop(context),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        title: Text(AppLocalizations.of(context).reply),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: _body(state)),
                  // Upwards here: the comment this page is about is at the
                  // top, and a long argument buries it.
                  Positioned(
                    right: SpacingTokens.space12,
                    top: SpacingTokens.space12,
                    child: JumpToEnd(
                      controller: _scroll,
                      direction: JumpDirection.top,
                    ),
                  ),
                ],
              ),
            ),
            _composer(state),
          ],
        ),
      ),
    );
  }

  Widget _body(CommentThreadState state) {
    if (state.loading && state.root == null) {
      return SkeletonList.comments();
    }
    if (state.error != null && state.root == null) {
      return EmptyState.failed(
        title: AppLocalizations.of(context).literalcouldNotLoadThisReply,
        detail: state.error,
        onAction: _notifier.load,
      ).scrollable;
    }
    final root = state.root;
    if (root == null) {
      return EmptyState(
        art: EmptyArt.messages,
        title: AppLocalizations.of(context).literalthisReplyIsGone,
        detail: 'It was deleted, or the post it was on was.',
      ).scrollable;
    }

    // The replies still going out belong on this page: drawn from the
    // device's own state, threaded under whichever comment they answer, the
    // same way every reply that did land is.
    final pending = ref
        .watch(pendingRepliesProvider)
        .where((entry) => entry.threadRootId == widget.commentId)
        .map((entry) => entry.display);

    // The root goes through the layout with everything else rather than being
    // drawn above it. Rendered separately it had no avatar and no rail, so its
    // text started a whole avatar's width left of every reply under it -- the
    // page read as a paragraph with an unrelated thread beneath.
    final layout = buildThreadLayout(
      [root, ...state.replies, ...pending],
      expanded: state.expanded,
      // Everything, on the page that exists to show everything. Folding here
      // would mean tapping into a reply and being shown one line of it.
      collapseAfter: 1 << 30,
    );

    return RefreshIndicator(
      onRefresh: _notifier.load,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          SpacingTokens.space16,
          SpacingTokens.space12,
          SpacingTokens.space16,
          SpacingTokens.space24,
        ),
        itemCount: layout.rows.length,
        itemBuilder: (context, index) {
          final row = layout.rows[index];
          final comment = row.comment;
          final isRoot = comment.id == root.id;

          return ThreadItem(
            depth: row.depth,
            ancestorRails: row.ancestorRails,
            hasChildrenBelow: row.hasChildrenBelow,
            isLastChild: row.isLastChild,
            // The first row starts at the list's own top padding; every other
            // one carries its own gap so the rails stay unbroken across it.
            topGap: index == 0 ? 0 : ThreadGeometry.rowGap,
            avatar: CommentAvatar(comment: comment),
            child: CommentTile(
              comment: comment,
              isRoot: isRoot,
              onOpen: isRoot ? null : () => _open(comment),
              onReply: () => _replyTo(comment),
              onLike: () => _like(comment),
              onSave: () async {
                final error = await _notifier.toggleSave(comment);
                if (error != null && context.mounted) {
                  Toast.show(context, error);
                }
              },
              onGift: comment.mine
                  ? null
                  : (heart) => GiftSheet.openFor(
                        heart,
                        GiftTarget.comment(comment.id),
                        onSent: (sent) => _notifier.giftsChanged(
                          comment,
                          sent.gifts,
                          type: sent.type,
                        ),
                      ),
              onAction: (action) => _act(action, comment),
            ),
          );
        },
      ),
    );
  }

  Future<void> _like(PostComment comment) async {
    // Shown as the author's like at once when the reader wrote the post.
    final me = ref.read(currentUserProvider).asData?.value;
    final authorId =
        ref.read(commentThreadProvider(widget.commentId)).postAuthorId;
    final asAuthor = me != null && me.id == authorId
        ? FeedAuthor(
            id: me.id,
            name: me.name,
            username: me.username,
            avatarUrl: me.avatarUrl,
          )
        : null;
    final error = await _notifier.toggleLike(comment, asAuthor: asAuthor);
    if (error != null && mounted) Toast.show(context, error);
  }

  Widget _composer(CommentThreadState state) {
    final to = _replyingTo ?? state.root;

    return ReplyBar(
      music: _music,
      onMusic: (value) => setState(() => _music = value),
      controller: _box,
      focus: _focus,
      hintText:
          to == null ? 'Write a reply' : 'Reply to ${to.author.displayName}',
      // Only when it is not the comment the page is about: the hint already
      // names that one.
      replyingTo: _replyingTo?.author.displayName,
      onCancelReply: () => setState(() => _replyingTo = null),
      onChanged: (_) => setState(() {}),
      canSend: _canSend,
      onSend: _send,
      canAttach: _media.hasRoom,
      onAddMedia: _attachFromGallery,
      onAddGif: _attachGif,
      media: _media.items,
      onRemoveMedia: _media.remove,
      onRetryMedia: _media.retry,
      onDescribeMedia: (item) => _media.describe(item.path, item.alt ?? ''),
    );
  }
}
