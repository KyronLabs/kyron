import 'post_media.dart';
import 'music_clip.dart';
import 'post_note.dart';
import 'poll.dart';
import '../widgets/create_post/url_preview.dart' show firstLinkIn;

/// Where a post is on its way to the server, when it is on its way at all.
///
/// Everything read back from the API is [live]: it exists there, and the
/// word means what it says. The other two belong to the one post this device
/// has sent but the server has not answered about yet -- a card drawn from
/// the device's own state while the outbox finishes the work.
enum PostSendState {
  live,

  /// In the send queue, not on the server yet.
  sending,

  /// The queue gave up on it. Still only on this device, with its reason,
  /// until it is retried or discarded.
  failed,
}

/// A post exactly as GET /feed/recent returns it.
///
/// Deliberately not PostModel. That one carries likes, reposts, reach,
/// bookmarks and media, none of which the API knows about; constructing it
/// here would mean inventing those numbers, and a fabricated engagement count
/// is dummy data whether it comes from List.generate or from a default value.
/// This grows a field when the API grows one.
class FeedPost {
  final String id;
  final String content;
  final DateTime createdAt;
  final FeedAuthor author;

  /// Whether this row exists on the server yet. Everything read back from
  /// the API is [PostSendState.live]; only an optimistic row -- one drawn
  /// from the send queue on the way out -- is [PostSendState.sending] or
  /// [PostSendState.failed], and only its author ever sees it.
  final PostSendState sendState;

  /// Why the send failed, when it did. A sentence to read, shown on the
  /// dimmed card beside its Retry.
  final String? sendError;

  /// When its words were last changed by its author; null if never. Shown
  /// as "Edited", so a reply to the first version is not left looking wrong.
  final DateTime? editedAt;

  /// The author only: the machine is looking at this post before anyone else
  /// sees it. A reader sees the post or does not, and is never told that a
  /// wait happened. See docs/MODERATION_AUTOMATION.md, Phases 2 and 4.
  final bool held;

  /// The author only: the machine flagged it below the hold line, so it
  /// reaches fewer people. A reader sees the reach, never the flag. See
  /// docs/MODERATION_AUTOMATION.md, Phase 3.
  final bool demoted;

  /// How long after posting its words can still be changed. The server's
  /// rule (FeedService.editWindowMs), mirrored to know when to offer it.
  static const editWindow = Duration(minutes: 15);

  /// Whether [now] is still inside the window for changing its words.
  bool canEditAt(DateTime now) => now.difference(createdAt) < editWindow;

  /// How many people have liked it.
  final int likes;

  /// How many comments and replies it has.
  final int comments;

  /// Plain reposts. A quote is a post of its own and counted as one.
  final int reposts;

  /// Gifts it has been sent.
  final int gifts;

  /// The gift you last sent it, by catalogue type, or null if you have not.
  /// Drawn in place of the heart.
  final String? viewerGift;

  /// The kinds of gift it has been given by anyone, most valuable first, at
  /// most three. Stacked, tiny, on its heart.
  final List<String> topGifts;

  /// Attachments, in the order the author put them.
  final List<PostMedia> media;

  /// The post this one quotes, one level deep. Null for most posts, and null
  /// when the quoted post has since been deleted.
  final QuotedPost? quotedPost;

  /// Who may reply.
  final ReplyPolicy replyPolicy;

  /// Whether you have. Saves are private, so there is no count for them.
  final bool liked;
  final bool saved;
  final bool reposted;

  final MusicClip? music;
  final PostNote? note;

  /// The poll attached to it, or null. Most posts have none.
  final Poll? poll;

  /// The community it was posted in, or null for a post to the wall.
  ///
  /// The home feed carries posts from the communities you are in, so a post
  /// has to be able to say where it came from -- without it, one reads as
  /// somebody posting to everybody.
  final PostCommunity? community;

  /// Whether you follow the author, as the server last knew. A follow from
  /// the button on the picture is in [followOverridesProvider] until the list
  /// is next read; the card reads both.
  final bool followingAuthor;

  const FeedPost({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.author,
    this.editedAt,
    this.held = false,
    this.demoted = false,
    this.likes = 0,
    this.comments = 0,
    this.reposts = 0,
    this.gifts = 0,
    this.viewerGift,
    this.topGifts = const [],
    this.media = const [],
    this.quotedPost,
    this.replyPolicy = ReplyPolicy.everyone,
    this.liked = false,
    this.saved = false,
    this.reposted = false,
    this.music,
    this.note,
    this.poll,
    this.community,
    this.followingAuthor = false,
    this.sendState = PostSendState.live,
    this.sendError,
  });

  factory FeedPost.fromJson(Map<String, dynamic> json) => FeedPost(
        id: json['id'] as String,
        content: json['content'] as String? ?? '',
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ??
                DateTime.now(),
        author: FeedAuthor.fromJson(
          (json['author'] as Map<String, dynamic>?) ?? const {},
        ),
        editedAt:
            DateTime.tryParse(json['editedAt'] as String? ?? '')?.toLocal(),
        held: json['held'] == true,
        demoted: json['demoted'] == true,
        likes: (json['likes'] as num?)?.toInt() ?? 0,
        comments: (json['comments'] as num?)?.toInt() ?? 0,
        reposts: (json['reposts'] as num?)?.toInt() ?? 0,
        gifts: (json['gifts'] as num?)?.toInt() ?? 0,
        viewerGift: json['viewerGift'] as String?,
        topGifts: (json['topGifts'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .where((type) => type.isNotEmpty)
            .take(3)
            .toList(),
        media: PostMedia.listFrom(json['media']),
        quotedPost: json['quotedPost'] is Map<String, dynamic>
            ? QuotedPost.fromJson(json['quotedPost'] as Map<String, dynamic>)
            : null,
        replyPolicy: ReplyPolicy.fromJson(json['replyPolicy']),
        liked: json['likedByViewer'] == true,
        saved: json['savedByViewer'] == true,
        reposted: json['repostedByViewer'] == true,
        music: MusicClip.read(json['music']),
        note: PostNote.read(json['note']),
        poll: json['poll'] is Map<String, dynamic>
            ? Poll.fromJson(json['poll'] as Map<String, dynamic>)
            : null,
        community: json['community'] is Map<String, dynamic>
            ? PostCommunity.fromJson(json['community'] as Map<String, dynamic>)
            : null,
        followingAuthor: json['followingAuthor'] == true,
      );

  FeedPost copyWith({
    int? likes,
    int? comments,
    int? reposts,
    int? gifts,
    String? viewerGift,
    List<String>? topGifts,
    bool? liked,
    bool? saved,
    bool? reposted,
    Poll? poll,
    PostSendState? sendState,
    String? sendError,
    bool clearSendError = false,
  }) =>
      FeedPost(
        id: id,
        content: content,
        createdAt: createdAt,
        author: author,
        editedAt: editedAt,
        held: held,
        demoted: demoted,
        likes: likes ?? this.likes,
        comments: comments ?? this.comments,
        reposts: reposts ?? this.reposts,
        gifts: gifts ?? this.gifts,
        viewerGift: viewerGift ?? this.viewerGift,
        topGifts: topGifts ?? this.topGifts,
        media: media,
        quotedPost: quotedPost,
        replyPolicy: replyPolicy,
        liked: liked ?? this.liked,
        saved: saved ?? this.saved,
        reposted: reposted ?? this.reposted,
        music: music,
        note: note,
        poll: poll ?? this.poll,
        community: community,
        followingAuthor: followingAuthor,
        sendState: sendState ?? this.sendState,
        sendError: clearSendError ? null : (sendError ?? this.sendError),
      );

  /// The first link in the text, or null.
  ///
  /// Shares the composer's detector rather than keeping a second copy: a card
  /// that appears while writing and not when read -- or the reverse -- is
  /// exactly what two regexes drifting apart produces. Bare hosts count, so
  /// "m.facebook.com" gets a card without anyone typing a scheme.
  String? get firstLink => firstLinkIn(content);
}

/// Just enough of a community to name it and open it from a post.
class PostCommunity {
  final String id;
  final String slug;
  final String name;
  final String? avatarUrl;

  const PostCommunity({
    required this.id,
    required this.slug,
    required this.name,
    this.avatarUrl,
  });

  factory PostCommunity.fromJson(Map<String, dynamic> json) => PostCommunity(
        id: json['id'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        name: json['name'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String?,
      );

  /// What to show when the community has no picture.
  String get initial {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '#' : trimmed[0].toUpperCase();
  }
}

class FeedAuthor {
  final String id;
  final String? name;
  final String? username;
  final String? avatarUrl;

  /// Somebody on the Kyron team checked it is who it says it is.
  final bool verified;

  /// The country on their profile, ISO 3166-1, or null.
  final String? country;

  const FeedAuthor({
    required this.id,
    this.name,
    this.username,
    this.avatarUrl,
    this.verified = false,
    this.country,
  });

  factory FeedAuthor.fromJson(Map<String, dynamic> json) => FeedAuthor(
        id: json['id'] as String? ?? '',
        name: json['name'] as String?,
        username: json['username'] as String?,
        avatarUrl: json['avatarUrl'] as String?,
        verified: json['verified'] == true,
        country: json['country'] as String?,
      );

  /// What to show above a post.
  ///
  /// Falls back through name, then handle, then a neutral label -- never to a
  /// placeholder like "@user", which is what the old feed rendered for
  /// everyone and made a real account indistinguishable from filler.
  String get displayName {
    final n = name?.trim();
    if (n != null && n.isNotEmpty) return n;
    final u = username?.trim();
    if (u != null && u.isNotEmpty) return u;
    return 'Someone on Kyron';
  }

  /// The @handle, or null when the account has none set.
  String? get handle {
    final u = username?.trim();
    return (u == null || u.isEmpty) ? null : '@$u';
  }

  /// For writing an author back out to the device, so a saved draft still
  /// knows whose post it was quoting.
  Map<String, dynamic> toJson() => {
        'id': id,
        if (name != null) 'name': name,
        if (username != null) 'username': username,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      };
}

/// A quoted post, without its own quote. One level, so a chain of quotes
/// cannot render into an unbounded stack of cards.
class QuotedPost {
  final String id;
  final String content;
  final DateTime createdAt;
  final FeedAuthor author;
  final List<PostMedia> media;

  const QuotedPost({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.author,
    this.media = const [],
  });

  factory QuotedPost.fromJson(Map<String, dynamic> json) => QuotedPost(
        id: json['id'] as String? ?? '',
        content: json['content'] as String? ?? '',
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ??
                DateTime.now(),
        author: FeedAuthor.fromJson(
          (json['author'] as Map<String, dynamic>?) ?? const {},
        ),
        media: PostMedia.listFrom(json['media']),
      );

  /// Kept whole in a draft rather than by id alone: a draft restored without
  /// its quote turns a reply into a bare post, and re-fetching it needs a
  /// network the composer may not have.
  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'author': author.toJson(),
        if (media.isNotEmpty)
          'media': [for (final item in media) item.toJson()],
      };
}

/// One page of the feed.
class FeedPage {
  final List<FeedPost> items;

  /// Pass back as `cursor` for the next page; null means this is the end.
  final String? nextCursor;

  const FeedPage({required this.items, this.nextCursor});

  factory FeedPage.fromJson(Map<String, dynamic> json) => FeedPage(
        items: ((json['items'] as List<dynamic>?) ?? const [])
            .map((e) => FeedPost.fromJson(e as Map<String, dynamic>))
            .toList(),
        nextCursor: json['nextCursor'] as String?,
      );
}
