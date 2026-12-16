import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/gift.dart';
import '../models/feed_post.dart';
import '../repositories/feed_repository.dart';
import '../services/impression_reporter.dart';
import '../services/send_outbox.dart';
import '../utils/api_error_message.dart';
import 'api_client_provider.dart';

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => FeedRepository(ref.read(apiClientProvider)),
);

/// What For You has put on screen, reported so the next session moves on.
final impressionReporterProvider = Provider<ImpressionReporter>((ref) {
  final reporter = ImpressionReporter(
    (ids) => ref.read(feedRepositoryProvider).recordImpressions(ids),
  );
  ref.onDispose(reporter.dispose);
  return reporter;
});

/// Which list of posts a [PostListNotifier] reads.
///
/// A value type rather than a bare string so a Riverpod family key cannot be
/// typo'd into a second, silently empty provider.
class PostListSource {
  final String kind;
  final String? userId;

  const PostListSource._(this.kind, [this.userId]);

  /// The main feed: everyone, newest first.
  static const recent = PostListSource._('recent');

  /// Posts you have liked.
  static const liked = PostListSource._('liked');

  /// Posts you have saved.
  static const saved = PostListSource._('saved');
  factory PostListSource.folder(String id) => PostListSource._('folder', id);

  /// Posts from the accounts you follow. The top bar's Following tab.
  static const following = PostListSource._('following');

  /// Posts carrying a video. The top bar's Videos tab.
  static const videos = PostListSource._('videos');

  /// Posts with a picture or a video, ranked. The grid on Explore.
  static const explore = PostListSource._('explore');

  /// One account's posts, for a profile screen.
  factory PostListSource.author(String userId) =>
      PostListSource._('author', userId);

  /// One account's posts that carry a photo, GIF or clip.
  factory PostListSource.authorMedia(String userId) =>
      PostListSource._('author:media', userId);

  /// One account's posts that carry a video.
  factory PostListSource.authorVideos(String userId) =>
      PostListSource._('author:video', userId);

  /// Posts carrying a hashtag, given without its leading #.
  factory PostListSource.hashtag(String tag) =>
      PostListSource._('hashtag', tag.toLowerCase());

  /// Posts by the people who follow a topic, named by its slug.
  factory PostListSource.topic(String slug) =>
      PostListSource._('topic', slug.toLowerCase());

  /// What has been posted into one community, named by its slug.
  factory PostListSource.community(String slug) =>
      PostListSource._('community', slug.toLowerCase());

  /// Whether this is the list of [slug]'s own posts: on that page, a post
  /// need not say which community it is from.
  bool isCommunity(String slug) =>
      kind == 'community' && userId == slug.toLowerCase();

  @override
  bool operator ==(Object other) =>
      other is PostListSource && other.kind == kind && other.userId == userId;

  @override
  int get hashCode => Object.hash(kind, userId);
}

/// A list of posts, as a screen has to render it.
///
/// Every state is explicit. The screen this replaces had exactly one: twenty
/// hard-coded cards, which meant an empty feed, a failed request and a working
/// feed all looked identical.
class FeedState {
  final List<FeedPost> posts;
  final bool isLoadingFirstPage;
  final bool isLoadingMore;

  /// Set when the first page failed; the screen shows this with a retry.
  final String? error;

  /// Null once every page has been read.
  final String? nextCursor;

  /// The last page after the first failed. The list says so at its foot, with
  /// a way to try again, and stops asking on its own until then.
  ///
  /// Before this a failed page was silent, and a feed whose second page
  /// failed every time looked exactly like a feed with twenty posts in it --
  /// which is how For You stopped at twenty for eleven days without anybody
  /// being able to tell it was broken.
  final bool loadMoreFailed;

  const FeedState({
    this.posts = const [],
    this.isLoadingFirstPage = false,
    this.isLoadingMore = false,
    this.error,
    this.nextCursor,
    this.loadMoreFailed = false,
  });

  bool get hasMore => nextCursor != null;

  /// True only once a load has actually finished and found nothing, so the
  /// empty state never flashes before the first page arrives.
  bool get isEmpty => posts.isEmpty && !isLoadingFirstPage && error == null;

  FeedState copyWith({
    List<FeedPost>? posts,
    bool? isLoadingFirstPage,
    bool? isLoadingMore,
    String? error,
    String? nextCursor,
    bool? loadMoreFailed,
    bool clearError = false,
    bool clearCursor = false,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      isLoadingFirstPage: isLoadingFirstPage ?? this.isLoadingFirstPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}

/// One list of posts, whichever list it is.
///
/// The feed, a profile's posts, your likes and your saves differ only in which
/// endpoint they read: same page size, same cursor rules, same states. Written
/// once so a fix to one is a fix to all.
class PostListNotifier extends StateNotifier<FeedState> {
  final Ref _ref;
  final PostListSource _source;
  bool get _isCollection => _source.kind == 'saved' || _source.kind == 'folder';

  PostListNotifier(this._ref, this._source) : super(const FeedState()) {
    final changes = _ref.read(saveChangesProvider);
    void sync() {
      final id = changes.id;
      final post = _find(id);
      if (_isCollection) {
        if (!changes.saved ||
            (_source.kind == 'folder' && changes.folder != _source.userId)) {
          if (post != null)
            state = state.copyWith(
                posts: state.posts.where((p) => p.id != id).toList());
        } else if (post == null) {
          refresh();
        }
      } else if (post != null) {
        _replace(post.copyWith(saved: changes.saved));
      }
    }

    changes.addListener(sync);
    _ref.onDispose(() => changes.removeListener(sync));
    refresh();
  }

  FeedRepository get _repo => _ref.read(feedRepositoryProvider);

  Future<FeedPage> _page({String? cursor}) {
    switch (_source.kind) {
      case 'liked':
        return _repo.liked(cursor: cursor);
      case 'folder':
        return _repo.folder(_source.userId!, cursor: cursor);
      case 'saved':
        return _repo.saved(cursor: cursor);
      case 'following':
        return _repo.following(cursor: cursor);
      case 'videos':
        return _repo.videos(cursor: cursor);
      case 'explore':
        return _repo.explore(cursor: cursor);
      case 'author':
        return _repo.byAuthor(_source.userId!, cursor: cursor);
      case 'author:media':
        return _repo.byAuthor(_source.userId!, cursor: cursor, has: 'media');
      case 'author:video':
        return _repo.byAuthor(_source.userId!, cursor: cursor, has: 'video');
      case 'hashtag':
        return _repo.byHashtag(_source.userId!, cursor: cursor);
      case 'topic':
        return _repo.byTopic(_source.userId!, cursor: cursor);
      case 'community':
        return _repo.byCommunity(_source.userId!, cursor: cursor);
      default:
        return _repo.recent(cursor: cursor);
    }
  }

  /// Loads the first page, replacing whatever is held.
  Future<void> refresh() async {
    // A first page is a new ranking of For You, so what it shows counts as
    // shown again.
    if (_source == PostListSource.recent) {
      _ref.read(impressionReporterProvider).startSession();
    }
    state = state.copyWith(isLoadingFirstPage: true, clearError: true);
    try {
      final page = await _page();
      // The sends still in flight outlive a refresh: they were drawn into
      // this list before the page was asked for, and a refresh that replaced
      // the list underneath them would make the post vanish the moment the
      // author pulled to refresh. Only the home list ever holds them.
      final pending = _source == PostListSource.recent
          ? _ref.read(pendingPostsProvider).map((entry) => entry.display)
          : const <FeedPost>[];
      state = FeedState(
        posts: dedupePosts([...pending, ...page.items]),
        nextCursor: page.nextCursor,
      );
    } catch (e) {
      // The session is live here -- these screens are only reachable signed in
      // -- so a 401 is the server refusing a good token, not an expired one.
      state = FeedState(error: describeApiError(e, sessionIsLive: true));
    }
  }

  /// Appends the next page. Safe to call repeatedly while scrolling: it is a
  /// no-op while one is in flight, once the end is reached, and after a
  /// failure until [retryMore] -- scrolling at the foot of a list whose next
  /// page keeps failing would otherwise send a request on every frame.
  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null ||
        state.isLoadingMore ||
        state.isLoadingFirstPage ||
        state.loadMoreFailed) {
      return;
    }

    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await _page(cursor: cursor);
      state = state.copyWith(
        posts: dedupePosts([...state.posts, ...page.items]),
        isLoadingMore: false,
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
      );
    } catch (_) {
      // A failed page is not a failed list: keep what is on screen and say
      // at its foot that the rest did not come, rather than replacing
      // everything with an error.
      state = state.copyWith(isLoadingMore: false, loadMoreFailed: true);
    }
  }

  /// Asks again for the page that failed: the foot of the list's Try again.
  Future<void> retryMore() {
    state = state.copyWith(loadMoreFailed: false);
    return loadMore();
  }

  /// Puts a newly written post at the top without a round trip for the page.
  void prepend(FeedPost post) {
    state = state.copyWith(posts: dedupePosts([post, ...state.posts]));
  }

  /// Puts a post back where it was, for an Undo: at [index] if the list is
  /// still that long, at the end if it is not, and nowhere if it is already
  /// there.
  void restore(FeedPost post, int index) {
    if (state.posts.any((p) => p.id == post.id)) return;
    final posts = [...state.posts];
    posts.insert(index.clamp(0, posts.length), post);
    state = state.copyWith(posts: posts);
  }

  /// What the gift sheet says a post's count is now, and [type], the gift
  /// the reader just sent it, which the heart becomes. Nothing to predict and
  /// nothing to roll back: the sheet only answers once the gift has gone.
  void giftsChanged(String postId, int gifts, {String? type}) {
    final post = _find(postId);
    if (post != null) {
      _replace(
        post.copyWith(
          gifts: gifts,
          viewerGift: type == null || type.isEmpty ? null : type,
          topGifts: type == null || type.isEmpty
              ? null
              : withGift(post.topGifts, type),
        ),
      );
    }
  }

  /// Drops a post from this list.
  ///
  /// For hiding, muting and blocking: an action whose whole point is "stop
  /// showing me this" that leaves it on screen has not visibly done anything.
  void remove(String postId) {
    state = state.copyWith(
      posts: state.posts.where((p) => p.id != postId).toList(),
    );
  }

  /// Reposts or undoes it, moving the count immediately and putting it back if
  /// the request fails. Returns an error message to show, or null on success.
  Future<String?> toggleRepost(String postId) async {
    final post = _find(postId);
    if (post == null) return null;

    final next = !post.reposted;
    _replace(
      post.copyWith(
        reposted: next,
        reposts: (post.reposts + (next ? 1 : -1)).clamp(0, 1 << 31),
      ),
    );

    try {
      final reposts = await _repo.setReposted(postId, next);
      final current = _find(postId);
      if (current != null) _replace(current.copyWith(reposts: reposts));
      return null;
    } catch (e) {
      _replace(post);
      return describeApiError(e, sessionIsLive: true);
    }
  }

  /// Likes or unlikes, moving the count immediately and putting it back if the
  /// request fails. Returns an error message to show, or null on success.
  Future<String?> toggleLike(String postId) async {
    final post = _find(postId);
    if (post == null) return null;

    final next = !post.liked;
    _replace(
      post.copyWith(
        liked: next,
        likes: (post.likes + (next ? 1 : -1)).clamp(0, 1 << 31),
      ),
    );

    try {
      final likes = await _repo.setLiked(postId, next);
      // The server's recount wins: someone else may have liked it too.
      final current = _find(postId);
      if (current != null) _replace(current.copyWith(likes: likes));
      return null;
    } catch (e) {
      _replace(post);
      return describeApiError(e, sessionIsLive: true);
    }
  }

  /// Saves or unsaves. On the saved list an unsave also drops the post, since
  /// leaving it there would show a saved post that is no longer saved.
  Future<String?> toggleSave(String postId) async {
    final post = _find(postId);
    if (post == null) return null;

    final next = !post.saved;
    if (!next && _isCollection) {
      state = state.copyWith(
        posts: state.posts.where((p) => p.id != postId).toList(),
      );
    } else {
      _replace(post.copyWith(saved: next));
    }

    try {
      await _repo.setSaved(postId, next);
      if (_ref.mounted) _ref.read(saveChangesProvider).publish(postId, next);
      return null;
    } catch (e) {
      // Put it back where it was, in its original position on the saved list.
      if (!next && _isCollection) {
        await refresh();
      } else {
        _replace(post);
      }
      return describeApiError(e, sessionIsLive: true);
    }
  }

  FeedPost? _find(String id) {
    for (final post in state.posts) {
      if (post.id == id) return post;
    }
    return null;
  }

  /// Swaps in a post the server has just returned.
  ///
  /// Used after a poll vote, where the answer comes back with recounted
  /// totals: showing the server's numbers rather than incrementing our own
  /// keeps two people voting at once from each seeing their own count.
  void replace(FeedPost post) => _replace(post);

  /// Swaps the row named [oldId] for [post], wherever it sits.
  ///
  /// The optimistic row's id is the send's own; the delivered post answers
  /// with the server's. Replacing in place keeps the row where the author can
  /// see it rather than moving it under them.
  void replaceId(String oldId, FeedPost post) {
    state = state.copyWith(
      posts: [
        for (final p in state.posts)
          if (p.id == oldId) post else p,
      ],
    );
  }

  void _replace(FeedPost post) {
    state = state.copyWith(
      posts: [for (final p in state.posts) p.id == post.id ? post : p],
    );
  }
}

/// The list with each post once, keeping the first of any repeat.
///
/// A page boundary that moves while someone is posting hands back a row the
/// list already has, and a post written here is prepended to a list a refresh
/// may then also return. Two cards for one post is wrong on its own; it is
/// also two widgets sharing a key, which a list refuses to build.
List<FeedPost> dedupePosts(List<FeedPost> posts) {
  final seen = <String>{};
  return [
    for (final post in posts)
      if (seen.add(post.id)) post,
  ];
}

final postListProvider =
    StateNotifierProvider.family<PostListNotifier, FeedState, PostListSource>(
  (ref, source) => PostListNotifier(ref, source),
);

/// One send this device has in flight, as it looks on screen and as it went
/// out.
class PendingPostEntry {
  /// The optimistic row: the post drawn from the device's own state, its id
  /// the send's own client id, its media the local files.
  final FeedPost display;

  /// What the outbox holds for it. Kept whole so a failed send can be
  /// retried without the composer, which may be closed or writing something
  /// else by then.
  final OutboxSend send;

  const PendingPostEntry({required this.display, required this.send});
}

/// The sends still on their way, oldest first.
///
/// Purely a registry: it holds what the composer drew and what the outbox is
/// carrying, and answers questions about it. Every list change -- the swap to
/// the delivered post, the dimming on a failure -- is done by the code that
/// knows both sides, so this never needs to reach into the lists or the
/// queue. A send the server refused stays here, dimmed, with its retry.
class PendingPostsNotifier extends StateNotifier<List<PendingPostEntry>> {
  PendingPostsNotifier() : super(const []);

  /// Adds the optimistic row of a send just handed to the queue.
  void add(FeedPost display, OutboxSend send) {
    state = [
      ...state,
      PendingPostEntry(display: display, send: send),
    ];
  }

  /// Takes the send that has been waiting longest, for the delivery that
  /// just came back. The queue is serial, so answers arrive in the order the
  /// sends went out -- which makes first-in, first-out the match, and no
  /// round trip needs to carry the client id back to find it.
  PendingPostEntry? takeOldest() {
    if (state.isEmpty) return null;
    final entry = state.first;
    state = state.sublist(1);
    return entry;
  }

  /// The entry for [id], or null when there is none -- for a delivered send
  /// whose optimistic row no longer exists, say after a restart.
  PendingPostEntry? find(String id) {
    for (final entry in state) {
      if (entry.display.id == id) return entry;
    }
    return null;
  }

  /// Marks a send failed, with the reason, and answers the row as it now
  /// looks -- dimmed, and carrying its Retry.
  FeedPost? markFailed(String id, String error) {
    return _restate(
      id,
      (post) => post.copyWith(
        sendState: PostSendState.failed,
        sendError: error,
      ),
    );
  }

  /// Puts a failed send back in flight, and answers the row as it now looks.
  FeedPost? markSending(String id) {
    return _restate(
      id,
      (post) => post.copyWith(
        sendState: PostSendState.sending,
        clearSendError: true,
      ),
    );
  }

  /// Forgets a send: its Retry was not taken, and its Discard was.
  void discard(String id) {
    state = [
      for (final entry in state)
        if (entry.display.id != id) entry,
    ];
  }

  FeedPost? _restate(String id, FeedPost Function(FeedPost) change) {
    PendingPostEntry? updated;
    state = [
      for (final entry in state)
        if (entry.display.id == id)
          updated = PendingPostEntry(
            display: change(entry.display),
            send: entry.send,
          )
        else
          entry,
    ];
    return updated?.display;
  }
}

final pendingPostsProvider =
    StateNotifierProvider<PendingPostsNotifier, List<PendingPostEntry>>(
  (ref) => PendingPostsNotifier(),
);

final saveChangesProvider = Provider((ref) {
  final changes = SaveChanges();
  ref.onDispose(changes.dispose);
  return changes;
});

class SaveChanges extends ChangeNotifier {
  String id = '';
  bool saved = false;
  String? folder;
  void publish(String postId, bool active, [String? folderId]) {
    id = postId;
    saved = active;
    folder = folderId;
    notifyListeners();
  }
}
