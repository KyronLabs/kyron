// lib/providers/comment_thread_provider.dart
import 'package:flutter_riverpod/legacy.dart';

import '../models/feed_post.dart' show FeedAuthor, PostSendState;
import '../models/gift.dart' show withGift;
import '../models/post_comment.dart';
import '../repositories/feed_repository.dart';
import '../services/send_outbox.dart';
import '../utils/api_error_message.dart';
import 'feed_provider.dart' show feedRepositoryProvider;

/// One comment, everything under it, and what is being done to it.
class CommentThreadState {
  final PostComment? root;

  /// Every descendant, flat. The screen threads them.
  final List<PostComment> replies;

  final String? postId;

  /// Who wrote the post the comment is on.
  final String? postAuthorId;
  final bool loading;
  final String? error;

  /// Folded runs the reader has opened.
  final Set<String> expanded;

  const CommentThreadState({
    this.root,
    this.replies = const [],
    this.postId,
    this.postAuthorId,
    this.loading = true,
    this.error,
    this.expanded = const {},
  });

  CommentThreadState copyWith({
    PostComment? root,
    List<PostComment>? replies,
    String? postId,
    bool? loading,
    String? error,
    bool clearError = false,
    Set<String>? expanded,
  }) =>
      CommentThreadState(
        root: root ?? this.root,
        replies: replies ?? this.replies,
        postId: postId ?? this.postId,
        postAuthorId: postAuthorId,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
        expanded: expanded ?? this.expanded,
      );
}

class CommentThreadNotifier extends StateNotifier<CommentThreadState> {
  final FeedRepository _repo;
  final String _commentId;

  CommentThreadNotifier(this._repo, this._commentId)
      : super(const CommentThreadState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final thread = await _repo.commentThread(_commentId);
      state = CommentThreadState(
        root: thread.root,
        replies: thread.replies,
        postId: thread.postId,
        postAuthorId: thread.postAuthorId,
        loading: false,
        expanded: state.expanded,
      );
    } catch (error) {
      state = state.copyWith(
        loading: false,
        error: describeApiError(error, sessionIsLive: true),
      );
    }
  }

  void toggleExpanded(String commentId) {
    final next = {...state.expanded};
    if (!next.remove(commentId)) next.add(commentId);
    state = state.copyWith(expanded: next);
  }

  /// Likes or unlikes, moving the count before the request lands.
  ///
  /// Put back on failure rather than left showing a like that did not happen:
  /// a heart that fills and stays filled while the server says otherwise is
  /// worse than one that flickers.
  /// [asAuthor] is the reader, when the reader wrote the post.
  Future<String?> toggleLike(PostComment comment,
      {FeedAuthor? asAuthor}) async {
    final wanted = !comment.liked;
    _replace(comment.withLike(wanted, asAuthor: asAuthor));
    try {
      final likes = await _repo.setCommentLike(comment.id, wanted);
      _replace(comment.withLike(wanted, likes: likes, asAuthor: asAuthor));
      return null;
    } catch (error) {
      _replace(comment);
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// Saves a comment, or lets it go, at once; put back if refused.
  Future<String?> toggleSave(PostComment comment) async {
    final wanted = !comment.saved;
    _replace(comment.copyWith(saved: wanted));
    try {
      await _repo.setCommentSaved(comment.id, wanted);
      return null;
    } catch (error) {
      _replace(comment.copyWith(saved: !wanted));
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// A gift the reader just sent [comment]: the server's count, and its kind
  /// on the crown.
  void giftsChanged(PostComment sent, int gifts, {String? type}) {
    // As it is now, not as it was when the sheet opened: a like in between
    // would otherwise be undone by this.
    final comment = state.root?.id == sent.id
        ? state.root!
        : state.replies.firstWhere((r) => r.id == sent.id, orElse: () => sent);
    _replace(
      comment.copyWith(
        gifts: gifts,
        topGifts:
            type == null ? comment.topGifts : withGift(comment.topGifts, type),
      ),
    );
  }

  Future<String?> delete(PostComment comment) async {
    try {
      await _repo.deleteComment(comment.id);
      if (comment.id == _commentId) {
        // The whole page is about this one. Nothing left to show.
        state = state.copyWith(replies: const []);
      } else {
        state = state.copyWith(
          replies: [
            for (final row in state.replies)
              if (row.id != comment.id) row,
          ],
        );
      }
      return null;
    } catch (error) {
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// Adds a freshly written reply without a round trip for the whole thread.
  void added(PostComment reply) {
    final parentId = reply.parentId;
    // The count goes on whichever comment was answered, not always the root.
    // A reply keeps the parent it was written under, so the parent is often
    // one of the replies already on the page.
    state = state.copyWith(
      replies: [
        for (final row in state.replies)
          row.id == parentId ? row.copyWith(replies: row.replies + 1) : row,
        reply,
      ],
      root: parentId == state.root?.id
          ? state.root?.copyWith(replies: (state.root?.replies ?? 0) + 1)
          : state.root,
    );
  }

  void _replace(PostComment updated) {
    state = state.copyWith(
      root: state.root?.id == updated.id ? updated : state.root,
      replies: [
        for (final row in state.replies)
          if (row.id == updated.id) updated else row,
      ],
    );
  }
}

final commentThreadProvider = StateNotifierProvider.family<
    CommentThreadNotifier, CommentThreadState, String>(
  (ref, commentId) =>
      CommentThreadNotifier(ref.read(feedRepositoryProvider), commentId),
);

/// One reply this device has in flight, as it looks on screen and as it went
/// out.
class PendingReplyEntry {
  /// The optimistic row: the reply drawn from the device's own state, its id
  /// the send's own client id, its media the local files.
  final PostComment display;

  /// The send the row was drawn for, whole, so its Retry can put the same
  /// words -- the same client id, the same attachments -- back in the queue.
  final OutboxSend send;

  /// The comment whose thread page the reply was written on, when it was
  /// written on one. The delivered reply goes back to that page; a reply
  /// written on the post's own page has none, and goes back there instead.
  final String? threadRootId;

  const PendingReplyEntry({
    required this.display,
    required this.send,
    this.threadRootId,
  });
}

/// The replies this device has sent but the server has not answered for yet,
/// as rows.
///
/// The thread pages do not hold these: they read them from here and merge
/// them into the thread as they draw it, so a delivery -- or a failure -- has
/// one place to land and every open page sees it the same moment. Where the
/// feed's own pending rows are re-applied by the list's refresh, these are
/// re-applied by whoever is watching; a thread nobody is looking at holds no
/// rows, and the reply lands in it whenever it is next loaded.
class PendingRepliesNotifier extends StateNotifier<List<PendingReplyEntry>> {
  PendingRepliesNotifier() : super(const []);

  void add(PostComment display, OutboxSend send, {String? threadRootId}) {
    state = [
      ...state,
      PendingReplyEntry(
        display: display,
        send: send,
        threadRootId: threadRootId,
      ),
    ];
  }

  /// The reply queued under [clientId], out of the registry: the caller is
  /// about to put the server's answer in its place.
  PendingReplyEntry? take(String clientId) {
    final found = find(clientId);
    if (found == null) return null;
    state = [
      for (final entry in state)
        if (entry.send.id != clientId) entry,
    ];
    return found;
  }

  PendingReplyEntry? find(String clientId) {
    for (final entry in state) {
      if (entry.send.id == clientId) return entry;
    }
    return null;
  }

  /// The row as it looks refused, for the surface that drew it. Kept in the
  /// registry -- its Retry needs the send whole.
  PostComment? markFailed(String clientId, String error) {
    return _restate(
      clientId,
      (comment) => comment.copyWith(
        sendState: PostSendState.failed,
        sendError: error,
      ),
    );
  }

  /// The row as it looks back in flight, after its Retry was pressed.
  PostComment? markSending(String clientId) {
    return _restate(
      clientId,
      (comment) => comment.copyWith(
        sendState: PostSendState.sending,
        clearSendError: true,
      ),
    );
  }

  /// Taken away for good: the writer said so.
  void discard(String clientId) => take(clientId);

  PostComment? _restate(
      String clientId, PostComment Function(PostComment) change) {
    PendingReplyEntry? updated;
    state = [
      for (final entry in state)
        if (entry.send.id == clientId)
          updated = PendingReplyEntry(
            display: change(entry.display),
            send: entry.send,
            threadRootId: entry.threadRootId,
          )
        else
          entry,
    ];
    return updated?.display;
  }
}

final pendingRepliesProvider =
    StateNotifierProvider<PendingRepliesNotifier, List<PendingReplyEntry>>(
  (ref) => PendingRepliesNotifier(),
);
