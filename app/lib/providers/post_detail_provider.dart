import 'package:kyron_app/models/music_clip.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:image_picker/image_picker.dart';

import '../models/gift.dart';
import '../models/feed_post.dart';
import '../models/post_comment.dart';
import '../models/post_media.dart';
import '../repositories/feed_repository.dart';
import '../services/send_outbox.dart';
import '../utils/api_error_message.dart';
import '../utils/client_request_id.dart';
import 'comment_thread_provider.dart' show pendingRepliesProvider;
import 'composer_provider.dart' show sendOutboxProvider;
import 'current_user_provider.dart';
import 'feed_provider.dart';

/// One post and its thread.
class PostDetailState {
  final FeedPost? post;
  final List<PostComment> comments;

  /// Replies, keyed by the comment they hang off. Absent until expanded.
  final Map<String, List<PostComment>> replies;

  /// Which threads the reader has opened.
  final Set<String> expanded;

  /// Which are still fetching their replies.
  ///
  /// Held apart from [expanded] on purpose. Marking a comment expanded the
  /// moment it was tapped took its "show replies" row away before the replies
  /// existed, so the branch showed nothing at all for the length of the
  /// request -- which reads as the thread having been deleted.
  final Set<String> loadingReplies;

  final bool isLoading;
  final bool isSending;

  /// Attachments on the comment being written.
  final List<PendingMedia> media;
  final String? error;
  final String? nextCursor;

  /// How the comments are ordered: Top unless the reader chose Recent.
  final CommentSort sort;

  /// The comments are being fetched again in a new order. The ones on screen
  /// stay until they arrive, faded, rather than the thread blanking out.
  final bool isSorting;

  const PostDetailState({
    this.post,
    this.comments = const [],
    this.replies = const {},
    this.expanded = const {},
    this.loadingReplies = const {},
    this.isLoading = true,
    this.isSending = false,
    this.media = const [],
    this.error,
    this.nextCursor,
    this.sort = CommentSort.top,
    this.isSorting = false,
  });

  bool get hasMore => nextCursor != null;

  /// How many attachments one comment may carry, matching the server.
  static const maxMedia = 4;

  bool get canAttach => media.length < maxMedia;

  bool get isUploading => media.any((m) => m.isUploading);

  /// True only once a load has finished and found nothing, so the empty state
  /// never flashes before the thread arrives.
  bool get threadIsEmpty => comments.isEmpty && !isLoading && error == null;

  PostDetailState copyWith({
    FeedPost? post,
    List<PostComment>? comments,
    Map<String, List<PostComment>>? replies,
    Set<String>? expanded,
    Set<String>? loadingReplies,
    bool? isLoading,
    bool? isSending,
    List<PendingMedia>? media,
    String? error,
    String? nextCursor,
    bool clearError = false,
    bool clearCursor = false,
    CommentSort? sort,
    bool? isSorting,
  }) {
    return PostDetailState(
      sort: sort ?? this.sort,
      isSorting: isSorting ?? this.isSorting,
      post: post ?? this.post,
      comments: comments ?? this.comments,
      replies: replies ?? this.replies,
      expanded: expanded ?? this.expanded,
      loadingReplies: loadingReplies ?? this.loadingReplies,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      media: media ?? this.media,
      error: clearError ? null : (error ?? this.error),
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
    );
  }
}

final postDetailProvider =
    StateNotifierProvider.family<PostDetailNotifier, PostDetailState, String>(
  (ref, postId) => PostDetailNotifier(ref, postId),
);

class PostDetailNotifier extends StateNotifier<PostDetailState> {
  final Ref _ref;
  final String _postId;

  /// Injected so a test can advance time without waiting for it.
  final DateTime Function() _now;

  /// When the reader started on this post, or null if they are not on it.
  DateTime? _readingSince;

  PostDetailNotifier(
    this._ref,
    this._postId, {
    DateTime Function() now = DateTime.now,
  })  : _now = now,
        super(const PostDetailState()) {
    final changes = _ref.read(saveChangesProvider);
    void sync() {
      final post = state.post;
      if (post != null && post.id == changes.id)
        state = state.copyWith(post: post.copyWith(saved: changes.saved));
    }

    changes.addListener(sync);
    _ref.onDispose(() => changes.removeListener(sync));
    load();
  }

  /// Below this, a read is a back-tap and not worth a round trip.
  static const minimumDwellMs = 1000;

  FeedRepository get _repo => _ref.read(feedRepositoryProvider);

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      // Both at once: the post is what the screen leads with and the thread is
      // the rest of it, so waiting for one and then the other shows half a
      // screen for a whole round trip.
      final results = await Future.wait([
        _repo.byId(_postId),
        _repo.comments(_postId, sort: state.sort),
      ]);

      final post = results[0] as FeedPost;
      final page = results[1] as CommentPage;

      state = PostDetailState(
        post: post,
        comments: page.items,
        nextCursor: page.nextCursor,
        isLoading: false,
        sort: state.sort,
      );
    } catch (e) {
      state = PostDetailState(
        isLoading: false,
        error: describeApiError(e, sessionIsLive: true),
        sort: state.sort,
      );
    }
  }

  /// Orders the comments by [sort], fetching them again in that order.
  ///
  /// The server does the ordering, not this list: Top over the comments
  /// already loaded would be the top of the first twenty, not of the post.
  /// Opened replies are kept -- they are keyed by their comment, which is
  /// still the same comment wherever it now sits.
  Future<void> setSort(CommentSort sort) async {
    if (sort == state.sort) return;
    state = state.copyWith(sort: sort, isSorting: true);
    try {
      final page = await _repo.comments(_postId, sort: sort);
      // Asked for something else meanwhile: that answer wins.
      if (state.sort != sort) return;
      state = state.copyWith(
        comments: page.items,
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        isSorting: false,
      );
    } catch (_) {
      if (state.sort == sort) state = state.copyWith(isSorting: false);
    }
  }

  /// The reader has the post in front of them.
  ///
  /// Records the open and starts the clock. Called by the screen rather than
  /// from [load], because this notifier outlives the screen: coming back to a
  /// post reuses it, and a second visit is a second read. Never awaited by the
  /// render -- a reader should not wait on a counter.
  void enter() {
    if (_readingSince != null) return;
    _readingSince = _now();
    unawaited(_repo.recordView(_postId));
  }

  /// The reader has moved on. Reports how long they stayed.
  ///
  /// Time spent is what separates a post somebody read from one they scrolled
  /// past, and it is the half the server cannot observe for itself.
  void leave() {
    final since = _readingSince;
    if (since == null) return;
    _readingSince = null;

    final spent = _now().difference(since).inMilliseconds;
    if (spent < minimumDwellMs) return;
    unawaited(_repo.recordView(_postId, dwellMs: spent));
  }

  @override
  void dispose() {
    // A read that ends with the screen going away is still a read.
    leave();
    super.dispose();
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || state.isLoading) return;

    try {
      final sort = state.sort;
      final page = await _repo.comments(_postId, cursor: cursor, sort: sort);
      // A page of the old order, landing after the order changed.
      if (state.sort != sort) return;
      state = state.copyWith(
        comments: [...state.comments, ...page.items],
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
      );
    } catch (_) {
      // A failed page is not a failed thread: keep what is on screen.
    }
  }

  /// Opens or closes one comment's replies, fetching them the first time.
  Future<void> toggleReplies(String commentId) async {
    final expanded = {...state.expanded};
    if (expanded.remove(commentId)) {
      state = state.copyWith(expanded: expanded);
      return;
    }

    // Already fetched once: open it without asking again.
    if (state.replies.containsKey(commentId)) {
      state = state.copyWith(expanded: {...expanded, commentId});
      return;
    }

    // Expanded only once the replies are in hand. Setting it now would take
    // the "show replies" row away and put nothing in its place, so the branch
    // would be empty for the length of the request. The row stays, carrying a
    // spinner beside its faces.
    if (state.loadingReplies.contains(commentId)) return;
    state = state.copyWith(
      loadingReplies: {...state.loadingReplies, commentId},
    );

    try {
      final page = await _repo.replies(commentId);
      state = state.copyWith(
        replies: {...state.replies, commentId: page.items},
        expanded: {...state.expanded, commentId},
        loadingReplies: {...state.loadingReplies}..remove(commentId),
      );
    } catch (_) {
      // Opened and empty rather than left spinning: the reader asked, and a
      // row that spins forever is worse than one that shows nothing.
      state = state.copyWith(
        replies: {...state.replies, commentId: const []},
        expanded: {...state.expanded, commentId},
        loadingReplies: {...state.loadingReplies}..remove(commentId),
      );
    }
  }

  /// Likes a comment, or takes the like back.
  ///
  /// Moved before the request lands and put back if it fails: a heart that
  /// fills and stays filled while the server disagrees is worse than one that
  /// flickers.
  /// [asAuthor] is the reader, when the reader wrote the post.
  Future<String?> toggleCommentLike(
    PostComment comment, {
    FeedAuthor? asAuthor,
  }) async {
    final wanted = !comment.liked;
    _replaceComment(comment.withLike(wanted, asAuthor: asAuthor));
    try {
      final likes = await _repo.setCommentLike(comment.id, wanted);
      _replaceComment(
        comment.withLike(wanted, likes: likes, asAuthor: asAuthor),
      );
      return null;
    } catch (error) {
      _replaceComment(comment);
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// Saves a comment, or lets it go: at once on screen, put back if the
  /// server refuses.
  Future<String?> toggleCommentSave(PostComment comment) async {
    final wanted = !comment.saved;
    _replaceComment(comment.copyWith(saved: wanted));
    try {
      await _repo.setCommentSaved(comment.id, wanted);
      return null;
    } catch (error) {
      final now = _find(comment.id);
      if (now != null) _replaceComment(now.copyWith(saved: !wanted));
      return describeApiError(error, sessionIsLive: true);
    }
  }

  /// A gift the reader just sent a comment: its count from the server, and
  /// its kind joining the crown on the comment's heart where its price puts
  /// it.
  void commentGiftsChanged(String commentId, int gifts, {String? type}) {
    final comment = _find(commentId);
    if (comment == null) return;
    _replaceComment(
      comment.copyWith(
        gifts: gifts,
        topGifts:
            type == null ? comment.topGifts : withGift(comment.topGifts, type),
      ),
    );
  }

  /// One comment by id, from wherever it is held.
  PostComment? _find(String id) {
    for (final row in state.comments) {
      if (row.id == id) return row;
    }
    for (final run in state.replies.values) {
      for (final row in run) {
        if (row.id == id) return row;
      }
    }
    return null;
  }

  /// Swaps one comment for an updated copy, wherever it is held -- the
  /// top-level list, or one of the fetched reply runs.
  void _replaceComment(PostComment updated) {
    state = state.copyWith(
      comments: [
        for (final row in state.comments)
          if (row.id == updated.id) updated else row,
      ],
      replies: {
        for (final entry in state.replies.entries)
          entry.key: [
            for (final row in entry.value)
              if (row.id == updated.id) updated else row,
          ],
      },
    );
  }

  // ---- Attachments --------------------------------------------------------

  /// A file already on the device -- a GIF the picker has just fetched.
  Future<String?> attachFile(String path, MediaKind kind) async {
    if (!state.canAttach) {
      return 'A comment can carry at most ${PostDetailState.maxMedia} attachments.';
    }
    await _upload(PendingMedia(path: path, kind: kind));
    return null;
  }

  /// Picks images or a clip for the comment and uploads them straight away, so
  /// a slow upload happens while the reply is still being written.
  Future<String?> attach({required bool video}) async {
    if (!state.canAttach) {
      return 'A comment can carry at most ${PostDetailState.maxMedia} attachments.';
    }

    final picker = ImagePicker();
    try {
      final List<XFile> picked;
      if (video) {
        final clip = await picker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 2),
        );
        picked = clip == null ? const [] : [clip];
      } else {
        picked = await picker.pickMultiImage(
          limit: PostDetailState.maxMedia - state.media.length,
        );
      }
      if (picked.isEmpty) return null;

      for (final file in picked.take(
        PostDetailState.maxMedia - state.media.length,
      )) {
        await _upload(
          PendingMedia(
            path: file.path,
            kind: video ? MediaKind.video : MediaKind.image,
          ),
        );
      }
      return null;
    } catch (_) {
      return 'Could not open your gallery.';
    }
  }

  /// A photo taken there and then, as the messages screen offers.
  Future<String?> capture() async {
    if (!state.canAttach) {
      return 'A comment can carry at most ${PostDetailState.maxMedia} attachments.';
    }
    try {
      final shot = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );
      if (shot == null) return null;
      await _upload(PendingMedia(path: shot.path, kind: MediaKind.image));
      return null;
    } catch (_) {
      return 'Could not open the camera.';
    }
  }

  /// Uploads still running, by path -- handed to the send queue when the
  /// comment leaves before they finish, so the same bytes are not sent twice.
  final Map<String, Future<PendingMedia?>> _inFlightUploads = {};

  Future<void> _upload(PendingMedia pending) async {
    state = state.copyWith(media: [...state.media, pending]);
    final running = _uploadOne(pending);
    _inFlightUploads[pending.path] = running;
    try {
      await running;
    } finally {
      // Removed by path, not blindly: a retried attachment has already put a
      // newer future in its place.
      if (identical(_inFlightUploads[pending.path], running)) {
        _inFlightUploads.remove(pending.path);
      }
    }
  }

  Future<PendingMedia?> _uploadOne(PendingMedia pending) async {
    try {
      final uploaded = await _repo.uploadMedia(pending);
      _replaceMedia(pending.path, uploaded);
      return uploaded;
    } catch (e) {
      _replaceMedia(
        pending.path,
        pending.copyWith(error: describeApiError(e, sessionIsLive: true)),
      );
      return null;
    }
  }

  void detach(String path) {
    state = state.copyWith(
      media: state.media.where((m) => m.path != path).toList(),
    );
  }

  Future<void> retryAttachment(String path) async {
    final failed = state.media.where((m) => m.path == path).firstOrNull;
    if (failed == null) return;
    detach(path);
    await _upload(failed.copyWith(clearError: true));
  }

  void describeAttachment(String path, String alt) {
    state = state.copyWith(
      media: [
        for (final m in state.media) m.path == path ? m.copyWith(alt: alt) : m,
      ],
    );
  }

  void _replaceMedia(String path, PendingMedia updated) {
    state = state.copyWith(
      media: [for (final m in state.media) m.path == path ? updated : m],
    );
  }

  /// Sends a comment, or a reply to [parentId]. Returns an error to show, or
  /// null when the send left for the queue.
  ///
  /// Nothing here waits on bytes: the comment is drawn from the device's own
  /// state -- the words, the attachments as the tray shows them -- and the
  /// queue takes the uploads still running and the create after them. What
  /// the reader is looking at is what was written, with a clock saying it is
  /// not on the server yet; when the queue cannot land it, the row dims in
  /// place with its reason and its Retry.
  ///
  /// A comment carrying only a picture is a comment, which is what the server
  /// accepts too.
  Future<String?> comment(String content,
      {String? parentId, MusicClip? music}) async {
    final text = content.trim();
    if (text.isEmpty && state.media.isEmpty && music == null) return null;

    // One send, one id, minted here rather than at each attempt: every retry
    // the queue makes carries the same one, so the server answers with the
    // comment that already exists rather than writing a second one.
    final send = OutboxSend(
      music: music,
      id: clientRequestId(),
      content: text,
      media: List.of(state.media),
      postId: _postId,
      parentId: parentId,
      createdAt: DateTime.now(),
    );

    final me = _ref.read(currentUserProvider).value;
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
      parentId: parentId,
      mine: true,
      postId: _postId,
      media: [for (final item in send.media) item.asPlaceholder],
      sendState: PostSendState.sending,
    );
    _ref.read(pendingRepliesProvider.notifier).add(drawn, send);

    // A reply's row is drawn under its parent, and a folded parent would
    // hide it: the branch opens the moment the send leaves.
    if (parentId != null) {
      state = state.copyWith(expanded: {...state.expanded, parentId});
    }

    // The uploads still going up belong to the send now. The queue waits for
    // them and takes what landed; anything still airborne after that it
    // fights for again from the file on disk.
    await _ref
        .read(sendOutboxProvider)
        .enqueue(send, uploads: Map.of(_inFlightUploads));

    // The words live in the queue now, so the tray has served its purpose.
    state = state.copyWith(media: const [], clearError: true);
    return null;
  }

  /// Puts the server's comment where the drawn row was, when the page is
  /// open to see it. Called by the send queue, whose answer belongs to the
  /// comment this page is about.
  void commentDelivered(PostComment created) {
    final parentId = created.parentId;
    if (parentId == null) {
      // At the top, in either order: under Recent that is where the
      // newest belongs, and under Top the reader has just written it and
      // expects to see it -- not to hunt for it among the most liked.
      state = state.copyWith(comments: [created, ...state.comments]);
    } else {
      state = state.copyWith(
        replies: {
          ...state.replies,
          parentId: [...(state.replies[parentId] ?? const []), created],
        },
        expanded: {...state.expanded, parentId},
      );
      // The parent may be a reply itself, and its count lives wherever it
      // is held. Bumping only the top-level list left a nested comment
      // saying it had no answers while its answer was on screen under it.
      final parent = _find(parentId);
      if (parent != null) {
        _replaceComment(parent.copyWith(replies: parent.replies + 1));
      }
    }

    _bumpCommentCount(1);
  }

  Future<String?> deleteComment(PostComment comment) async {
    final before = state;
    state = state.copyWith(
      comments: state.comments.where((c) => c.id != comment.id).toList(),
      replies: {
        for (final entry in state.replies.entries)
          entry.key: entry.value.where((c) => c.id != comment.id).toList(),
      },
    );

    try {
      await _repo.deleteComment(comment.id);
      _bumpCommentCount(-1);
      return null;
    } catch (e) {
      state = before;
      return describeApiError(e, sessionIsLive: true);
    }
  }

  Future<String?> toggleLike() {
    final post = state.post;
    if (post == null) return Future<String?>.value();
    final next = !post.liked;
    return _mutate(
      post.copyWith(
        liked: next,
        likes: (post.likes + (next ? 1 : -1)).clamp(0, 1 << 31),
      ),
      // The server's recount wins over the arithmetic above: somebody else
      // may have liked it in the time this took.
      (shown) async =>
          shown.copyWith(likes: await _repo.setLiked(post.id, next)),
    );
  }

  Future<String?> toggleSave() {
    final post = state.post;
    if (post == null) return Future<String?>.value();
    final next = !post.saved;
    return _mutate(post.copyWith(saved: next), (shown) async {
      await _repo.setSaved(post.id, next);
      if (_ref.mounted) _ref.read(saveChangesProvider).publish(post.id, next);
      return shown;
    });
  }

  Future<String?> toggleRepost() {
    final post = state.post;
    if (post == null) return Future<String?>.value();
    final next = !post.reposted;
    return _mutate(
      post.copyWith(
        reposted: next,
        reposts: (post.reposts + (next ? 1 : -1)).clamp(0, 1 << 31),
      ),
      (shown) async =>
          shown.copyWith(reposts: await _repo.setReposted(post.id, next)),
    );
  }

  /// What the gift sheet says the post's count is now, here and in the feed.
  void giftsChanged(int gifts, {String? type}) {
    final post = state.post;
    if (post == null) return;
    state = state.copyWith(
      post: post.copyWith(
        gifts: gifts,
        viewerGift: type == null || type.isEmpty ? null : type,
        topGifts:
            type == null || type.isEmpty ? null : withGift(post.topGifts, type),
      ),
    );
    _ref
        .read(postListProvider(PostListSource.recent).notifier)
        .giftsChanged(post.id, gifts, type: type);
  }

  /// Takes the post as the server just returned it -- after a poll vote, say.
  void replacePost(FeedPost post) {
    state = state.copyWith(post: post);
  }

  /// Shows [predicted] at once, then reconciles it with whatever the server
  /// says, and puts the post back as it was if the request fails.
  ///
  /// The press is the answer. This used to await the request before changing
  /// anything, so the heart filled its animation and then sat grey for a
  /// second or two until the server replied -- long enough to read as the tap
  /// having missed, and long enough to press again. The feed has always done
  /// it this way round; the post page had not.
  Future<String?> _mutate(
    FeedPost predicted,
    Future<FeedPost> Function(FeedPost shown) confirm,
  ) async {
    final before = state.post;
    if (before == null) return null;

    state = state.copyWith(post: predicted);

    try {
      state = state.copyWith(post: await confirm(predicted));
      // The feed is showing the same post; keep the two from disagreeing.
      _ref.read(postListProvider(PostListSource.recent).notifier).refresh();
      return null;
    } catch (e) {
      state = state.copyWith(post: before);
      return describeApiError(e, sessionIsLive: true);
    }
  }

  void _bumpCommentCount(int delta) {
    final post = state.post;
    if (post == null) return;
    state = state.copyWith(
      post: post.copyWith(comments: (post.comments + delta).clamp(0, 1 << 31)),
    );
  }
}

/// Fire-and-forget, without the analyzer warning about a dropped future.
void unawaited(Future<void> future) {
  future.then((_) {}, onError: (_) {});
}
