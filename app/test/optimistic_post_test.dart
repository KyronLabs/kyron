import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:kyron_app/models/post_note.dart';
import 'package:kyron_app/models/composer_poll.dart';
import 'package:kyron_app/models/feed_post.dart';
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/providers/composer_provider.dart';
import 'package:kyron_app/providers/feed_provider.dart';
import 'package:kyron_app/repositories/feed_repository.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/services/send_outbox.dart';
import 'package:kyron_app/utils/flutter_fallback_localizations.dart';
import 'package:kyron_app/widgets/post_card.dart';

import 'support/signed_in_as.dart';

OutboxSend queuedSend(String id, {String content = 'hello'}) => OutboxSend(
      id: id,
      content: content,
      createdAt: DateTime(2026, 12, 10),
    );

FeedPost drawn(String id, {PostSendState state = PostSendState.sending}) =>
    FeedPost(
      id: id,
      content: 'hello',
      createdAt: DateTime(2026, 12, 10),
      author: const FeedAuthor(id: 'me', name: 'Me'),
      sendState: state,
    );

FeedPost delivered(String id) => FeedPost(
      id: id,
      content: 'hello',
      createdAt: DateTime(2026, 12, 10),
      author: const FeedAuthor(id: 'me', name: 'Me'),
    );

/// A repository that answers from memory, so the wiring can be watched
/// without a server.
class FakeRepository extends FeedRepository {
  FakeRepository() : super(ApiClient());

  final creates = <String>[];

  /// What the next create throws, if anything.
  Object? fault;

  /// A refusal from the server: a status the queue does not retry.
  static Object refusal() => DioException(
        requestOptions: RequestOptions(path: '/posts'),
        response: Response<void>(
          requestOptions: RequestOptions(path: '/posts'),
          statusCode: 422,
        ),
      );

  @override
  Future<FeedPost> create(
    String content, {
    List<PendingMedia> media = const [],
    String? quotedPostId,
    ReplyPolicy replyPolicy = ReplyPolicy.everyone,
    MusicClip? music,
    PostNote? note,
    ComposerPoll? poll,
    List<String> topics = const [],
    String? clientRequestId,
  }) async {
    if (fault != null) throw fault!;
    creates.add(clientRequestId ?? '');
    return delivered('server-${creates.length}');
  }

  @override
  Future<FeedPage> recent({String? cursor, int limit = 20}) async =>
      const FeedPage(items: []);
}

ProviderContainer container(FakeRepository repo) => ProviderContainer(
      overrides: [
        feedRepositoryProvider.overrideWithValue(repo),
        // The tests run as a phone, where the queue would open the device's
        // database; here it lives in memory, where its rows can be watched.
        outboxStoreProvider.overrideWithValue(MemoryOutboxStore()),
        signedInAs(),
      ],
    );

void main() {
  group('the pending-send registry', () {
    test('answers the delivery that has waited longest first', () {
      final registry = PendingPostsNotifier();
      registry.add(drawn('a'), queuedSend('a'));
      registry.add(drawn('b'), queuedSend('b'));

      expect(registry.takeOldest()!.display.id, 'a');
      expect(registry.takeOldest()!.display.id, 'b');
      expect(registry.takeOldest(), isNull);
    });

    test('a failure dims the row and keeps the send for its retry', () {
      final registry = PendingPostsNotifier();
      registry.add(drawn('a'), queuedSend('a'));

      final dimmed = registry.markFailed('a', 'no network');
      expect(dimmed!.sendState, PostSendState.failed);
      expect(dimmed.sendError, 'no network');
      expect(registry.find('a'), isNotNull);

      final back = registry.markSending('a');
      expect(back!.sendState, PostSendState.sending);
      expect(back.sendError, isNull);
    });

    test('a discarded send is gone', () {
      final registry = PendingPostsNotifier();
      registry.add(drawn('a'), queuedSend('a'));

      registry.discard('a');
      expect(registry.find('a'), isNull);
    });
  });

  group('the list the optimistic row lives in', () {
    test('the delivered post replaces the optimistic one in place', () {
      final c = container(FakeRepository());
      addTearDown(c.dispose);
      final feed = c.read(postListProvider(PostListSource.recent).notifier);
      feed.prepend(drawn('a'));
      feed.prepend(delivered('older'));

      feed.replaceId('a', delivered('server-1'));

      expect(
        c.read(postListProvider(PostListSource.recent)).posts.map((p) => p.id),
        ['older', 'server-1'],
      );
    });

    test('a refresh puts the sends still in flight back on top', () async {
      final c = container(FakeRepository());
      addTearDown(c.dispose);
      final feed = c.read(postListProvider(PostListSource.recent).notifier);
      await feed.refresh();
      expect(feed.state.posts, isEmpty);

      c.read(pendingPostsProvider.notifier).add(drawn('a'), queuedSend('a'));
      await feed.refresh();

      expect(
        c.read(postListProvider(PostListSource.recent)).posts.map((p) => p.id),
        ['a'],
      );
    });
  });

  group('the wiring between queue, registry and feed', () {
    test('a delivery swaps the drawn row for the post that exists', () async {
      final repo = FakeRepository();
      final c = container(repo);
      addTearDown(c.dispose);
      final feed = c.read(postListProvider(PostListSource.recent).notifier);

      final registry = c.read(pendingPostsProvider.notifier);
      registry.add(drawn('send-1'), queuedSend('send-1'));
      feed.prepend(drawn('send-1'));

      await c.read(sendOutboxProvider).enqueue(queuedSend('send-1'));
      await c.read(sendOutboxProvider).idle();

      expect(repo.creates, ['send-1']);
      final posts = c.read(postListProvider(PostListSource.recent)).posts;
      expect(posts.map((p) => p.id), ['server-1']);
      expect(posts.single.sendState, PostSendState.live);
      expect(c.read(pendingPostsProvider), isEmpty);
    });

    test('a send the server refused stays in the feed, dimmed', () async {
      final repo = FakeRepository();
      repo.fault = FakeRepository.refusal();
      final c = container(repo);
      addTearDown(c.dispose);
      final feed = c.read(postListProvider(PostListSource.recent).notifier);

      final registry = c.read(pendingPostsProvider.notifier);
      registry.add(drawn('send-1'), queuedSend('send-1'));
      feed.prepend(drawn('send-1'));

      await c.read(sendOutboxProvider).enqueue(queuedSend('send-1'));
      await c.read(sendOutboxProvider).idle();

      final post = c.read(postListProvider(PostListSource.recent)).posts.single;
      expect(post.sendState, PostSendState.failed);
      expect(post.sendError, isNotEmpty);
      // The send stays findable, because the card's Retry needs it whole.
      expect(c.read(pendingPostsProvider).single.display.id, 'send-1');
    });

    test('a resumed send after a restart goes out like any other', () async {
      final repo = FakeRepository();
      final c = container(repo);
      addTearDown(c.dispose);
      final feed = c.read(postListProvider(PostListSource.recent).notifier);

      // Nothing in the registry: the process that drew the row is gone.
      await c.read(sendOutboxProvider).enqueue(queuedSend('send-1'));
      await c.read(sendOutboxProvider).idle();

      expect(repo.creates, ['send-1']);
      expect(c.read(postListProvider(PostListSource.recent)).posts.single.id,
          'server-1');
      expect(feed.state.posts, hasLength(1));
    });
  });

  group('the card drawn from the device\'s own state', () {
    late FakeRepository repo;
    late ProviderContainer c;

    Future<List<PendingPostEntry>> registry() async =>
        c.read(pendingPostsProvider);

    Future<void> pump(WidgetTester tester, FeedPost post) async {
      final feed = c.read(postListProvider(PostListSource.recent).notifier);
      // The list asks the server for its first page as it is born; let that
      // answer come back empty before the row is drawn, or it would wash the
      // row away the moment it landed.
      await tester.pump();
      feed.prepend(post);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => ListView(
                  children: [
                    for (final post in ref
                        .watch(postListProvider(PostListSource.recent))
                        .posts)
                      PostCard(
                        post: post,
                        source: PostListSource.recent,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    setUp(() {
      repo = FakeRepository();
      c = container(repo);
      addTearDown(c.dispose);
    });

    testWidgets('a send still going out shows its clock and nothing to do',
        (tester) async {
      c
          .read(pendingPostsProvider.notifier)
          .add(drawn('send-1'), queuedSend('send-1'));
      await pump(tester, drawn('send-1'));

      expect(find.byIcon(Iconsax.clock_copy), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Discard'), findsNothing);
    });

    testWidgets('a refused send is dimmed, with its way out', (tester) async {
      await pump(
        tester,
        drawn(
          'send-1',
          state: PostSendState.failed,
        ).copyWith(sendError: 'no network'),
      );

      expect(find.text('no network'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);
    });

    testWidgets('discarding takes the row away', (tester) async {
      final registryNotifier = c.read(pendingPostsProvider.notifier);
      registryNotifier.add(drawn('send-1'), queuedSend('send-1'));
      await pump(
          tester,
          drawn('send-1').copyWith(
              sendError: 'no network', sendState: PostSendState.failed));

      await tester.tap(find.text('Discard'));
      await tester.pump();

      expect(find.text('no network'), findsNothing);
      expect(await registry(), isEmpty);
      expect(
        c.read(postListProvider(PostListSource.recent)).posts,
        isEmpty,
      );
    });

    testWidgets('retrying puts the send back in flight and the post lands',
        (tester) async {
      final registryNotifier = c.read(pendingPostsProvider.notifier);
      registryNotifier.add(drawn('send-1'), queuedSend('send-1'));
      await pump(
          tester,
          drawn('send-1').copyWith(
              sendError: 'no network', sendState: PostSendState.failed));

      await tester.tap(find.text('Try again'));
      await tester.pump();
      await c.read(sendOutboxProvider).idle();
      await tester.pump();

      expect(repo.creates, ['send-1']);
      expect(find.text('no network'), findsNothing);
      expect(find.text('Try again'), findsNothing);
      expect(
        c.read(postListProvider(PostListSource.recent)).posts.single.id,
        'server-1',
      );
    });

    testWidgets('an own held post says so on the card', (tester) async {
      // Live on the server, so the actions row is drawn too -- and under it,
      // the one quiet line the author reads wherever the post appears.
      await pump(
        tester,
        FeedPost(
          id: 'server-9',
          content: 'hello',
          createdAt: DateTime(2026, 12, 10),
          author: FeedAuthor(id: 'me', name: 'Me'),
          held: true,
        ),
      );

      expect(find.text('Being checked by the team'), findsOneWidget);
    });

    testWidgets('a demoted post tells its author, on the card', (tester) async {
      await pump(
        tester,
        FeedPost(
          id: 'server-10',
          content: 'hello',
          createdAt: DateTime(2026, 12, 10),
          author: FeedAuthor(id: 'me', name: 'Me'),
          demoted: true,
        ),
      );

      expect(find.text('Fewer people will see this'), findsOneWidget);
    });

    testWidgets('a reader is drawn neither state', (tester) async {
      await pump(
        tester,
        FeedPost(
          id: 'server-11',
          content: 'hello',
          createdAt: DateTime(2026, 12, 10),
          author: FeedAuthor(id: 'someone-else', name: 'Else'),
          held: true,
          demoted: true,
        ),
      );

      expect(find.text('Being checked by the team'), findsNothing);
      expect(find.text('Fewer people will see this'), findsNothing);
    });
  });
}
