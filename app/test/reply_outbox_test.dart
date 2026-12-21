import 'package:kyron_app/models/music_clip.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_app/models/feed_post.dart';
import 'package:kyron_app/models/post_comment.dart';
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/providers/comment_thread_provider.dart';
import 'package:kyron_app/providers/composer_provider.dart';
import 'package:kyron_app/providers/feed_provider.dart'
    show feedRepositoryProvider;
import 'package:kyron_app/providers/post_detail_provider.dart';
import 'package:kyron_app/repositories/feed_repository.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/services/send_outbox.dart';
import 'package:kyron_app/utils/flutter_fallback_localizations.dart';
import 'package:kyron_app/widgets/comment_tile.dart';

import 'support/signed_in_as.dart';

final when = DateTime(2026, 12, 10);

OutboxSend replySend(
  String id, {
  String content = 'same words',
  String postId = 'post-1',
  String? parentId,
}) =>
    OutboxSend(
      id: id,
      content: content,
      postId: postId,
      parentId: parentId,
      createdAt: when,
    );

PostComment drawn(
  String id, {
  PostSendState state = PostSendState.sending,
  String? parentId,
  String postId = 'post-1',
}) =>
    PostComment(
      id: id,
      content: 'same words',
      createdAt: when,
      author: const FeedAuthor(id: 'me', name: 'Me'),
      parentId: parentId,
      mine: true,
      postId: postId,
      sendState: state,
    );

PostComment delivered(String id,
        {String? parentId, String postId = 'post-1'}) =>
    PostComment(
      id: id,
      content: 'same words',
      createdAt: when,
      author: const FeedAuthor(id: 'me', name: 'Me'),
      parentId: parentId,
      mine: true,
      postId: postId,
    );

/// A repository that answers from memory, so the reply's road to the server
/// can be watched without a server.
class FakeReplyRepository extends FeedRepository {
  FakeReplyRepository() : super(ApiClient());

  /// The client id of every comment the server took, in order.
  final calls = <String>[];

  /// The parent each taken comment answered.
  final parents = <String?>[];
  final clips = <MusicClip?>[];

  /// What the next addComment throws, if anything.
  Object? fault;

  /// A refusal from the server: a status the queue does not retry.
  static Object refusal() => DioException(
        requestOptions: RequestOptions(path: '/feed/posts/post-1/comments'),
        response: Response<void>(
          requestOptions: RequestOptions(path: '/feed/posts/post-1/comments'),
          statusCode: 422,
        ),
      );

  @override
  Future<PostComment> addComment(
    String postId,
    String content, {
    String? parentId,
    MusicClip? music,
    List<PendingMedia> media = const [],
    String? clientRequestId,
  }) async {
    if (fault != null) throw fault!;
    calls.add(clientRequestId ?? '');
    parents.add(parentId);
    clips.add(music);
    return delivered(
      'server-${calls.length}',
      parentId: parentId,
      postId: postId,
    );
  }

  @override
  Future<CommentThread> commentThread(String commentId) async => CommentThread(
        postId: 'post-1',
        root: delivered(commentId),
        replies: const [],
      );

  @override
  Future<FeedPost> byId(String postId) async => FeedPost(
        id: postId,
        content: 'the post',
        createdAt: when,
        author: const FeedAuthor(id: 'you', name: 'You'),
        comments: 1,
      );

  @override
  Future<CommentPage> comments(
    String postId, {
    String? cursor,
    int limit = 20,
    CommentSort sort = CommentSort.top,
  }) async =>
      CommentPage(items: [delivered('c1')]);
}

ProviderContainer container(FakeReplyRepository repo) => ProviderContainer(
      overrides: [
        feedRepositoryProvider.overrideWithValue(repo),
        // The tests run as a phone, where the queue would open the device's
        // database; here it lives in memory, where its rows can be watched.
        outboxStoreProvider.overrideWithValue(MemoryOutboxStore()),
        signedInAs(),
      ],
    );

/// Lets the births of notifiers -- each of which asks the fake for its first
/// page -- finish, without guessing how many turns that takes.
Future<void> until(bool Function() done) async {
  for (var i = 0; i < 100 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
}

void main() {
  group('the pending-reply registry', () {
    test('rows come out in the order they were drawn', () {
      final registry = PendingRepliesNotifier();
      registry.add(drawn('a'), replySend('a'));
      registry.add(drawn('b'), replySend('b'));

      expect(registry.take('a')!.display.id, 'a');
      expect(registry.take('a'), isNull);
      expect(registry.take('b')!.display.id, 'b');
      expect(registry.take('b'), isNull);
    });

    test('a failure dims the row and keeps the send for its retry', () {
      final registry = PendingRepliesNotifier();
      registry.add(drawn('a'), replySend('a'), threadRootId: 'root-1');

      final dimmed = registry.markFailed('a', 'no network');
      expect(dimmed!.sendState, PostSendState.failed);
      expect(dimmed.sendError, 'no network');
      // The page it was drawn on is still where its Retry lives.
      expect(registry.find('a')!.threadRootId, 'root-1');

      final back = registry.markSending('a');
      expect(back!.sendState, PostSendState.sending);
      expect(back.sendError, isNull);
    });

    test('a discarded send is gone', () {
      final registry = PendingRepliesNotifier();
      registry.add(drawn('a'), replySend('a'));

      registry.discard('a');
      expect(registry.find('a'), isNull);
    });
  });

  group('the road a reply takes to the server', () {
    test('a reply written on a thread page lands back on that page', () async {
      final repo = FakeReplyRepository();
      final c = container(repo);
      addTearDown(c.dispose);

      // The page is open, so it is the one watching for the answer.
      c.read(commentThreadProvider('root-1').notifier);
      await until(() => c.read(commentThreadProvider('root-1')).root != null);

      final send = replySend('send-1', parentId: 'root-1');
      c.read(pendingRepliesProvider.notifier).add(
            drawn('send-1', parentId: 'root-1'),
            send,
            threadRootId: 'root-1',
          );

      await c.read(sendOutboxProvider).enqueue(send);
      await c.read(sendOutboxProvider).idle();

      expect(repo.calls, ['send-1']);
      expect(repo.parents, ['root-1']);
      expect(c.read(pendingRepliesProvider), isEmpty);

      final thread = c.read(commentThreadProvider('root-1'));
      expect(thread.replies.map((r) => r.id), ['server-1']);
      // The comment the page is about now says it has an answer.
      expect(thread.root?.replies, 1);
    });

    test('a reply written on the post page lands on the post page', () async {
      final repo = FakeReplyRepository();
      final c = container(repo);
      addTearDown(c.dispose);

      c.read(postDetailProvider('post-1').notifier);
      await until(() => c.read(postDetailProvider('post-1')).post != null);

      c
          .read(pendingRepliesProvider.notifier)
          .add(drawn('send-1'), replySend('send-1'));

      await c.read(sendOutboxProvider).enqueue(replySend('send-1'));
      await c.read(sendOutboxProvider).idle();

      expect(repo.calls, ['send-1']);
      expect(c.read(pendingRepliesProvider), isEmpty);

      final detail = c.read(postDetailProvider('post-1'));
      expect(detail.comments.map((r) => r.id), contains('server-1'));
      // The post's own count moves only when the reply is really there.
      expect(detail.post?.comments, 2);
    });

    test('a reply whose page is gone still goes out, and harms nothing',
        () async {
      final repo = FakeReplyRepository();
      final c = container(repo);
      addTearDown(c.dispose);

      // No thread page instantiated, no post page: the process that drew
      // the row is gone. The server takes the reply all the same.
      c
          .read(pendingRepliesProvider.notifier)
          .add(drawn('send-1'), replySend('send-1'), threadRootId: 'root-9');

      await c.read(sendOutboxProvider).enqueue(replySend('send-1'));
      await c.read(sendOutboxProvider).idle();

      expect(repo.calls, ['send-1']);
      expect(c.read(pendingRepliesProvider), isEmpty);
    });

    test('a music reply keeps its clip across storage and retry', () async {
      final repo = FakeReplyRepository();
      final c = container(repo);
      addTearDown(c.dispose);
      final send = OutboxSend(
        id: 'song',
        content: '',
        postId: 'post-1',
        parentId: 'root-1',
        music: const MusicClip(2, offset: 175),
        createdAt: when,
      );
      c.read(pendingRepliesProvider.notifier).add(drawn('song'), send);
      final queue = c.read(sendOutboxProvider);
      repo.fault = FakeReplyRepository.refusal();
      await queue.enqueue(send);
      await queue.idle();
      final saved = c.read(pendingRepliesProvider).single.send.toJson();
      repo.fault = null;
      await queue.enqueue(OutboxSend.fromJson(saved));
      await queue.idle();
      expect(repo.clips.single?.toJson(), 'v2:2:175:0');
      expect(repo.parents.single, 'root-1');
    });

    test('a reply the server refused stays in the registry, dimmed', () async {
      final repo = FakeReplyRepository();
      repo.fault = FakeReplyRepository.refusal();
      final c = container(repo);
      addTearDown(c.dispose);

      c
          .read(pendingRepliesProvider.notifier)
          .add(drawn('send-1'), replySend('send-1'));

      await c.read(sendOutboxProvider).enqueue(replySend('send-1'));
      await c.read(sendOutboxProvider).idle();

      // A 422 is an answer, not a lost letter: no retries were spent.
      expect(repo.calls, isEmpty);
      final entry = c.read(pendingRepliesProvider).single;
      expect(entry.display.sendState, PostSendState.failed);
      expect(entry.display.sendError, isNotEmpty);
      expect(entry.send.id, 'send-1');
    });
  });

  group('a comment sent from the post page', () {
    late FakeReplyRepository repo;
    late ProviderContainer c;

    setUp(() {
      repo = FakeReplyRepository();
      c = container(repo);
      addTearDown(c.dispose);
    });

    test('it appears at once from the device, and lands without another word',
        () async {
      c.read(postDetailProvider('post-1').notifier);
      await until(() => c.read(postDetailProvider('post-1')).post != null);
      final detail = c.read(postDetailProvider('post-1').notifier);

      final error = await detail.comment('nice one');
      expect(error, isNull);

      // Drawn before the server has it: in the registry, with the clock on.
      final entry = c.read(pendingRepliesProvider).single;
      expect(entry.display.content, 'nice one');
      expect(entry.display.sendState, PostSendState.sending);
      expect(entry.display.mine, isTrue);
      expect(entry.display.postId, 'post-1');
      expect(entry.threadRootId, isNull);
      expect(entry.send.postId, 'post-1');

      await c.read(sendOutboxProvider).idle();

      expect(repo.calls, hasLength(1));
      expect(repo.calls.single, entry.send.id);
      expect(repo.parents, [null]);

      final state = c.read(postDetailProvider('post-1'));
      expect(state.comments.map((r) => r.id), contains('server-1'));
      expect(state.post?.comments, 2);
      expect(c.read(pendingRepliesProvider), isEmpty);
    });

    test('an empty box sends nothing', () async {
      c.read(postDetailProvider('post-1').notifier);
      await until(() => c.read(postDetailProvider('post-1')).post != null);

      final error = await c.read(postDetailProvider('post-1').notifier).comment(
            '   ',
          );

      expect(error, isNull);
      expect(c.read(pendingRepliesProvider), isEmpty);
      await c.read(sendOutboxProvider).idle();
      expect(repo.calls, isEmpty);
    });

    test('a reply opens its parent and lands under it, counted', () async {
      c.read(postDetailProvider('post-1').notifier);
      await until(() => c.read(postDetailProvider('post-1')).post != null);
      final detail = c.read(postDetailProvider('post-1').notifier);

      final error = await detail.comment('thought', parentId: 'c1');
      expect(error, isNull);

      // A folded parent would hide the drawn row: the branch opens at once.
      expect(
        c.read(postDetailProvider('post-1')).expanded,
        contains('c1'),
      );
      expect(c.read(pendingRepliesProvider).single.display.parentId, 'c1');
      // The count waits: the reply is not on the server yet.
      expect(
        c.read(postDetailProvider('post-1')).comments.first.replies,
        0,
      );

      await c.read(sendOutboxProvider).idle();

      expect(repo.parents, ['c1']);
      final state = c.read(postDetailProvider('post-1'));
      expect(state.replies['c1']!.map((r) => r.id), ['server-1']);
      // Delivered, the parent says it has an answer, and the post with it.
      expect(state.comments.first.replies, 1);
      expect(state.post?.comments, 2);
    });
  });

  group('the tile drawn before the server has the reply', () {
    late FakeReplyRepository repo;
    late ProviderContainer c;

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => ListView(
                  children: [
                    for (final entry in ref.watch(pendingRepliesProvider))
                      CommentTile(
                        comment: entry.display,
                        onReply: () {},
                        onLike: () {},
                        onSave: () {},
                        onAction: (_) {},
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
      repo = FakeReplyRepository();
      c = container(repo);
      addTearDown(c.dispose);
    });

    testWidgets('a send still going out shows its clock and nothing to do',
        (tester) async {
      c
          .read(pendingRepliesProvider.notifier)
          .add(drawn('send-1'), replySend('send-1'));
      await pump(tester);

      expect(find.byIcon(Iconsax.clock_copy), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Discard'), findsNothing);
    });

    testWidgets('a refused reply is dimmed, with its way out', (tester) async {
      c.read(pendingRepliesProvider.notifier).add(
            drawn('send-1', state: PostSendState.failed)
                .copyWith(sendError: 'no network'),
            replySend('send-1'),
          );
      await pump(tester);

      expect(find.byIcon(Iconsax.close_circle_copy), findsOneWidget);
      expect(find.text('no network'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);

      final opacity = tester.widget<Opacity>(
        find.byType(Opacity),
      );
      expect(opacity.opacity, lessThan(1.0));
    });

    testWidgets('discarding takes the row away', (tester) async {
      c.read(pendingRepliesProvider.notifier).add(
            drawn('send-1', state: PostSendState.failed)
                .copyWith(sendError: 'no network'),
            replySend('send-1'),
          );
      await pump(tester);

      await tester.tap(find.text('Discard'));
      await tester.pump();

      expect(c.read(pendingRepliesProvider), isEmpty);
      expect(find.text('no network'), findsNothing);
    });

    testWidgets('retrying puts the send back in flight and the reply lands',
        (tester) async {
      c.read(pendingRepliesProvider.notifier).add(
            drawn('send-1', state: PostSendState.failed)
                .copyWith(sendError: 'no network'),
            replySend('send-1'),
          );
      await pump(tester);

      await tester.tap(find.text('Try again'));
      // Back in flight, not failed: the clock is back on, before the queue
      // has had a turn to land it.
      expect(
        c.read(pendingRepliesProvider).single.display.sendState,
        PostSendState.sending,
      );
      await tester.pump();

      await c.read(sendOutboxProvider).idle();
      await tester.pump();

      expect(repo.calls, ['send-1']);
      expect(c.read(pendingRepliesProvider), isEmpty);
      expect(find.text('no network'), findsNothing);
      expect(find.text('Try again'), findsNothing);
    });
  });
}
