import 'package:kyron_app/models/music_clip.dart';
// lib/models/post_comment.dart

import 'feed_post.dart';
import 'post_media.dart';

/// How a post's comments are ordered: the most liked first, or the newest.
enum CommentSort {
  top,
  recent;

  /// As the API names it.
  String get wire => name;
}

/// One comment on a post, or one reply to a comment.
class PostComment {
  final String id;
  final String content;
  final DateTime createdAt;
  final FeedAuthor author;

  /// Null on a top-level comment.
  final String? parentId;

  /// How many replies hang off it.
  final int replies;

  /// The first few people who answered it, for the faces on the marker that
  /// opens a folded run. Empty when nobody has: never padded out, because a
  /// face there is a claim that this person is in the conversation.
  final List<FeedAuthor> replyFaces;

  /// Whether you wrote it, and so may delete it.
  final bool mine;

  /// Whether the team is checking it before anyone else may see it. Only
  /// ever true for the row's own writer: to everyone else the comment simply
  /// is not there yet.
  final bool held;

  /// Whether the post's own author wrote it.
  ///
  /// Decided by the server, because a comment page can be opened on its own
  /// and has no post in hand to compare against.
  final bool byAuthor;

  /// Attachments, in the order they were added.
  final MusicClip? music;
  final List<PostMedia> media;

  /// How many people liked it, and whether you are one of them.
  final int likes;
  final bool liked;

  /// The post's author, when they liked it. Drawn as their face with a heart
  /// beside the menu: of all the likes a reply can get, the one from the
  /// person whose post it is says the most.
  final FeedAuthor? authorLike;

  /// Whether you saved it. Private: nobody else ever sees this.
  final bool saved;

  /// The post it was written under. Empty from an older server.
  final String postId;

  /// Gifts sent to it, and up to three of their kinds, best first -- drawn
  /// on its heart as a post's are.
  final int gifts;
  final List<String> topGifts;

  /// Who wrote the post it answers. Only on a saved comment, whose list has
  /// no post in hand to say what it was a reply to.
  final FeedAuthor? onPostBy;

  /// Where this row is in its journey to the server: drawn by the device
  /// before the server has it ([PostSendState.sending]), refused and waiting
  /// for its author's word ([PostSendState.failed]), or real
  /// ([PostSendState.live]). Everything the server has answered for is live.
  final PostSendState sendState;

  /// Why the send failed, when it did. Shown on the row, under the words.
  final String? sendError;

  const PostComment({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.author,
    this.parentId,
    this.replies = 0,
    this.replyFaces = const [],
    this.mine = false,
    this.held = false,
    this.byAuthor = false,
    this.music,
    this.media = const [],
    this.likes = 0,
    this.liked = false,
    this.authorLike,
    this.saved = false,
    this.postId = '',
    this.gifts = 0,
    this.topGifts = const [],
    this.onPostBy,
    this.sendState = PostSendState.live,
    this.sendError,
  });

  bool get isReply => parentId != null;

  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
        id: json['id'] as String? ?? '',
        content: json['content'] as String? ?? '',
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ??
                DateTime.now(),
        author: FeedAuthor.fromJson(
          (json['author'] as Map<String, dynamic>?) ?? const {},
        ),
        parentId: json['parentId'] as String?,
        replies: (json['replies'] as num?)?.toInt() ?? 0,
        replyFaces: ((json['replyFaces'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(FeedAuthor.fromJson)
            .toList(),
        mine: json['mine'] == true,
        held: json['held'] == true,
        byAuthor: json['byAuthor'] == true,
        music: MusicClip.read(json['music']),
        media: PostMedia.listFrom(json['media']),
        likes: (json['likes'] as num?)?.toInt() ?? 0,
        liked: json['liked'] == true,
        authorLike: json['authorLike'] is Map<String, dynamic>
            ? FeedAuthor.fromJson(json['authorLike'] as Map<String, dynamic>)
            : null,
        saved: json['saved'] == true,
        postId: json['postId'] as String? ??
            (json['onPost'] as Map<String, dynamic>?)?['id'] as String? ??
            '',
        gifts: (json['gifts'] as num?)?.toInt() ?? 0,
        topGifts: ((json['topGifts'] as List<dynamic>?) ?? const [])
            .whereType<String>()
            .where((t) => t.isNotEmpty)
            .take(3)
            .toList(),
        onPostBy: (json['onPost'] as Map<String, dynamic>?)?['author']
                is Map<String, dynamic>
            ? FeedAuthor.fromJson(
                (json['onPost'] as Map<String, dynamic>)['author']
                    as Map<String, dynamic>,
              )
            : null,
      );

  /// [authorLike] replaces the author's like when given; [clearAuthorLike]
  /// takes it away. A null alone keeps what was there.
  PostComment copyWith({
    int? replies,
    int? likes,
    bool? liked,
    FeedAuthor? authorLike,
    bool clearAuthorLike = false,
    bool? saved,
    int? gifts,
    List<String>? topGifts,
    PostSendState? sendState,
    String? sendError,
    bool clearSendError = false,
  }) =>
      PostComment(
        id: id,
        content: content,
        createdAt: createdAt,
        author: author,
        parentId: parentId,
        replies: replies ?? this.replies,
        replyFaces: replyFaces,
        mine: mine,
        held: held,
        byAuthor: byAuthor,
        music: music,
        media: media,
        likes: likes ?? this.likes,
        liked: liked ?? this.liked,
        authorLike: clearAuthorLike ? null : (authorLike ?? this.authorLike),
        saved: saved ?? this.saved,
        postId: postId,
        gifts: gifts ?? this.gifts,
        topGifts: topGifts ?? this.topGifts,
        onPostBy: onPostBy,
        sendState: sendState ?? this.sendState,
        sendError: clearSendError ? null : (sendError ?? this.sendError),
      );

  /// This comment with the reader's like set to [wanted]. When the reader is
  /// the post's author -- [asAuthor] -- their like is the author's like too,
  /// and the badge comes and goes with it.
  PostComment withLike(bool wanted, {int? likes, FeedAuthor? asAuthor}) =>
      copyWith(
        liked: wanted,
        likes: likes ?? (this.likes + (wanted ? 1 : -1)).clamp(0, 1 << 31),
        authorLike: asAuthor != null && wanted ? asAuthor : null,
        clearAuthorLike: asAuthor != null && !wanted,
      );
}

/// One comment, everything under it, and which post it belongs to.
class CommentThread {
  final String postId;

  /// Who wrote the post, so the page can tell whether the reader is them.
  final String? postAuthorId;
  final PostComment root;
  final List<PostComment> replies;

  const CommentThread({
    required this.postId,
    required this.root,
    required this.replies,
    this.postAuthorId,
  });

  factory CommentThread.fromJson(Map<String, dynamic> json) => CommentThread(
        postId: json['postId'] as String? ?? '',
        postAuthorId: json['postAuthorId'] as String?,
        root: PostComment.fromJson(
          (json['root'] as Map<String, dynamic>?) ?? const {},
        ),
        replies: ((json['replies'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(PostComment.fromJson)
            .toList(),
      );
}

/// One page of a thread.
class CommentPage {
  final List<PostComment> items;
  final String? nextCursor;

  const CommentPage({required this.items, this.nextCursor});

  factory CommentPage.fromJson(Map<String, dynamic> json) => CommentPage(
        items: ((json['items'] as List<dynamic>?) ?? const [])
            .map((e) => PostComment.fromJson(e as Map<String, dynamic>))
            .toList(),
        nextCursor: json['nextCursor'] as String?,
      );
}

/// How a post is doing, as its author sees it.
/// One kind of gift a post was sent: how many, and what they carried.
class GiftTally {
  final String type;
  final String name;
  final String emoji;
  final int count;
  final int coins;

  const GiftTally({
    required this.type,
    required this.name,
    required this.emoji,
    required this.count,
    required this.coins,
  });

  factory GiftTally.fromJson(Map<String, dynamic> json) => GiftTally(
        type: json['type'] as String? ?? '',
        name: json['name'] as String? ?? 'Gift',
        emoji: json['emoji'] as String? ?? '🎁',
        count: (json['count'] as num?)?.toInt() ?? 0,
        coins: (json['coins'] as num?)?.toInt() ?? 0,
      );
}

class PostAnalytics {
  /// Distinct people who opened it. Counted once each, not once per open, and
  /// never counting the author.
  final int views;
  final int likes;
  final int saves;
  final int comments;
  final DateTime createdAt;

  /// Gifts it was sent, the coins they carried, and how many people sent
  /// them.
  final int gifts;
  final int giftCoins;
  final int gifters;

  /// Each kind of gift it was sent, the most valuable share first.
  final List<GiftTally> giftsByType;

  /// Views per day since it was posted, oldest first.
  final List<DailyViews> timeline;

  const PostAnalytics({
    required this.views,
    required this.likes,
    required this.saves,
    required this.comments,
    required this.createdAt,
    required this.timeline,
    this.gifts = 0,
    this.giftCoins = 0,
    this.gifters = 0,
    this.giftsByType = const [],
  });

  /// Everyone who did something with it, over everyone who saw it.
  ///
  /// Null when nobody has seen it: a rate over zero is not 0%, it is unknown,
  /// and printing 0% reads as "nobody engaged" rather than "nobody looked".
  double? get engagementRate {
    if (views == 0) return null;
    return (likes + saves + comments) / views;
  }

  factory PostAnalytics.fromJson(Map<String, dynamic> json) => PostAnalytics(
        views: (json['views'] as num?)?.toInt() ?? 0,
        likes: (json['likes'] as num?)?.toInt() ?? 0,
        saves: (json['saves'] as num?)?.toInt() ?? 0,
        comments: (json['comments'] as num?)?.toInt() ?? 0,
        // Absent from a server older than gifts in analytics: zero, which is
        // what an older server knew of them.
        gifts: (json['gifts'] as num?)?.toInt() ?? 0,
        giftCoins: (json['giftCoins'] as num?)?.toInt() ?? 0,
        gifters: (json['gifters'] as num?)?.toInt() ?? 0,
        giftsByType: ((json['giftsByType'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(GiftTally.fromJson)
            .where((tally) => tally.type.isNotEmpty)
            .toList(),
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ??
                DateTime.now(),
        timeline: ((json['timeline'] as List<dynamic>?) ?? const [])
            .map((e) => DailyViews.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class DailyViews {
  final String date;
  final int views;

  const DailyViews({required this.date, required this.views});

  factory DailyViews.fromJson(Map<String, dynamic> json) => DailyViews(
        date: json['date'] as String? ?? '',
        views: (json['views'] as num?)?.toInt() ?? 0,
      );
}
