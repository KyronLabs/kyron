import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:kyron_app/models/post_note.dart';
import 'package:kyron_app/models/composer_poll.dart';
import 'package:kyron_app/models/feed_post.dart';
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/repositories/feed_repository.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/services/send_outbox.dart';

OutboxSend send(
  String id, {
  String content = 'hello',
  List<PendingMedia> media = const [],
  PostNote? note,
  ComposerPoll? poll,
  List<String> topics = const [],
  QuotedPost? quoting,
}) =>
    OutboxSend(
      id: id,
      content: content,
      media: media,
      note: note,
      poll: poll,
      topics: topics,
      quoting: quoting,
      createdAt: DateTime(2026, 12, 10),
    );

FeedPost posted(String id) => FeedPost(
      id: id,
      content: '',
      createdAt: DateTime(2026, 12, 10),
      author: const FeedAuthor(id: 'me'),
    );

/// A repository that answers from memory, so the outbox can be watched
/// sending without a server.
class FakeRepository extends FeedRepository {
  FakeRepository() : super(ApiClient());

  /// The client ids of every create, in order. A retry must repeat the same
  /// one, never mint a second.
  final creates = <String>[];

  /// Every create the outbox attempted, successful or not.
  final attempts = <String>[];

  /// What the next create throws, if anything. Null clears the fault.
  Object? createFault;

  /// How many creates fail before one is allowed through -- for a network
  /// that comes back between attempts.
  int createFaults = 0;

  /// The paths of every upload started from disk.
  final uploads = <String>[];

  Object? uploadFault;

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
    attempts.add(clientRequestId ?? '');
    if (createFaults > 0) {
      createFaults--;
      throw const SocketException('network went away');
    }
    if (createFault != null) throw createFault!;
    creates.add(clientRequestId ?? '');
    return posted('post-${creates.length}');
  }

  @override
  Future<PendingMedia> uploadMedia(PendingMedia pending) async {
    if (uploadFault != null) throw uploadFault!;
    uploads.add(pending.path);
    return pending.copyWith(url: 'https://cdn.kyron.app/${pending.path}');
  }
}

/// A queue in memory, so persistence is exercised without a database.
class MemoryQueue implements OutboxStore {
  final Map<String, PersistedSend> rows = {};

  @override
  Future<List<PersistedSend>> loadAll() async =>
      rows.values.toList(growable: false);

  @override
  Future<void> write(PersistedSend row) async => rows[row.send.id] = row;

  @override
  Future<void> delete(String id) async => rows.remove(id);
}

void main() {
  test('a queued send goes out once and is handed to the feed', () async {
    final repo = FakeRepository();
    final queue = MemoryQueue();
    final delivered = <FeedPost>[];
    final outbox = SendOutbox(
      repository: repo,
      store: queue,
      retryDelays: const [Duration.zero, Duration.zero],
      onPosted: delivered.add,
      fileExists: (_) async => true,
    );

    await outbox.enqueue(send('send-1'));
    await outbox.idle();

    expect(repo.creates, ['send-1']);
    expect(delivered.map((post) => post.id), ['post-1']);
    expect(queue.rows, isEmpty);
  });

  test('the send waits for the upload it was handed and does not redo it',
      () async {
    final repo = FakeRepository();
    final outbox = SendOutbox(
      repository: repo,
      store: MemoryQueue(),
      retryDelays: const [Duration.zero, Duration.zero],
      fileExists: (_) async => true,
    );

    final midFlight = Completer<PendingMedia?>();
    const pending = PendingMedia(path: '/cache/pic.jpg', kind: MediaKind.image);

    await outbox.enqueue(
      send('send-1', media: [pending]),
      uploads: {'/cache/pic.jpg': midFlight.future},
    );
    // The upload is still running; nothing has gone out yet.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(repo.creates, isEmpty);

    midFlight.complete(pending.copyWith(url: 'https://cdn.kyron.app/pic.jpg'));
    await outbox.idle();

    expect(repo.uploads, isEmpty, reason: 'the composer had already done it');
    expect(repo.creates, ['send-1']);
  });

  test('a retry carries the same client id, so it cannot double-post',
      () async {
    final repo = FakeRepository();
    final outbox = SendOutbox(
      repository: repo,
      store: MemoryQueue(),
      retryDelays: const [Duration.zero, Duration.zero],
      fileExists: (_) async => true,
    );

    // The first attempt dies the way a dropped connection does -- no answer,
    // no status, nothing for the server to have written a post about. The
    // retry, with the network back, goes through.
    repo.createFaults = 1;
    await outbox.enqueue(send('send-1'));
    await outbox.idle();

    expect(repo.attempts, ['send-1', 'send-1']);
    expect(repo.creates, ['send-1']);
  });

  test('a send the server refuses is not retried; it is handed back', () async {
    final repo = FakeRepository();
    final returned = <OutboxSend>[];
    final errors = <String>[];
    final outbox = SendOutbox(
      repository: repo,
      store: MemoryQueue(),
      retryDelays: const [Duration.zero, Duration.zero],
      onGiveUp: (given, error) async {
        returned.add(given);
        errors.add(error);
      },
      fileExists: (_) async => true,
    );

    repo.createFault = DioException(
      requestOptions: RequestOptions(path: '/feed/posts'),
      response: Response(
        requestOptions: RequestOptions(path: '/feed/posts'),
        statusCode: 400,
      ),
    );

    await outbox.enqueue(send('send-1', content: 'words'));
    await outbox.idle();

    expect(repo.creates, isEmpty,
        reason: 'a refusal is an answer, not a delay');
    expect(returned.single.id, 'send-1');
    expect(returned.single.content, 'words');
    expect(errors.single, isNotEmpty);
  });

  test('a send that exhausts its retries is handed back with its reason',
      () async {
    final repo = FakeRepository();
    final returned = <String>[];
    final outbox = SendOutbox(
      repository: repo,
      store: MemoryQueue(),
      retryDelays: const [Duration.zero, Duration.zero],
      onGiveUp: (given, error) async => returned.add(given.id),
      fileExists: (_) async => true,
    );

    repo.createFault = SocketException('network went away');
    await outbox.enqueue(send('send-1'));
    await outbox.idle();

    // The first try plus the two retries, each carrying the same id.
    expect(repo.attempts, ['send-1', 'send-1', 'send-1']);
    expect(returned, ['send-1']);
  });

  test('a process killed mid-send finds its send again on the next launch',
      () async {
    final queue = MemoryQueue();
    final dead = SendOutbox(
      repository: FakeRepository(),
      store: queue,
      retryDelays: const [Duration.zero, Duration.zero],
      fileExists: (_) async => true,
    );
    // The row was written before the first attempt: this is the queue as the
    // process left it, mid-flight.
    await dead.enqueue(send('send-1', content: 'from the last run'));
    expect(queue.rows.keys, ['send-1']);

    final repo = FakeRepository();
    final delivered = <FeedPost>[];
    final nextRun = SendOutbox(
      repository: repo,
      store: queue,
      retryDelays: const [Duration.zero, Duration.zero],
      onPosted: delivered.add,
      fileExists: (_) async => true,
    );

    await nextRun.resume();
    await nextRun.idle();

    expect(repo.creates, ['send-1'], reason: 'the id survived the kill');
    expect(delivered, isNotEmpty);
    expect(queue.rows, isEmpty);
  });

  test('an attachment the device no longer has fails honestly', () async {
    final repo = FakeRepository();
    final returned = <String>[];
    final outbox = SendOutbox(
      repository: repo,
      store: MemoryQueue(),
      retryDelays: const [Duration.zero, Duration.zero],
      onGiveUp: (given, error) async => returned.add(error),
      fileExists: (_) async => false,
    );

    // No words, and the one picture is gone from a wiped cache: there is no
    // post left to make, and the queue says so rather than asking the server.
    await outbox.enqueue(
      send(
        'send-1',
        content: '',
        media: [
          const PendingMedia(path: '/cache/gone.jpg', kind: MediaKind.image)
        ],
      ),
    );
    await outbox.idle();

    expect(repo.creates, isEmpty);
    expect(returned.single, contains('text or an attachment'));
  });

  test('a surviving attachment is re-fought for from the file on disk',
      () async {
    final repo = FakeRepository();
    final outbox = SendOutbox(
      repository: repo,
      store: MemoryQueue(),
      retryDelays: const [Duration.zero, Duration.zero],
      fileExists: (_) async => true,
    );

    await outbox.enqueue(
      send(
        'send-1',
        media: [
          const PendingMedia(path: '/cache/pic.jpg', kind: MediaKind.image),
        ],
      ),
    );
    await outbox.idle();

    expect(repo.uploads, ['/cache/pic.jpg']);
    expect(repo.creates, ['send-1']);
  });

  test('a send round-trips through the queue with everything it carried',
      () async {
    final quote = QuotedPost(
      id: 'q1',
      content: 'the quoted words',
      createdAt: DateTime(2026, 12, 9),
      author: const FeedAuthor(id: 'someone'),
    );
    final original = send(
      'send-1',
      media: [
        const PendingMedia(
          path: '/cache/pic.jpg',
          kind: MediaKind.image,
          width: 1200,
          height: 800,
          url: 'https://cdn.kyron.app/pic.jpg',
          alt: 'a picture',
        ),
        const PendingMedia(
          path: '/cache/clip.mp4',
          kind: MediaKind.video,
          thumbnailPath: '/cache/still.jpg',
        ),
      ],
      note: const PostNote(body: 'Long read', paper: 'sunset'),
      poll: const ComposerPoll(options: ['yes', 'no', ''], durationMinutes: 90),
      topics: const ['birds'],
      quoting: quote,
    );

    final queue = MemoryQueue();
    await queue.write(PersistedSend(send: original));
    final restored = (await queue.loadAll()).single.send;

    expect(restored.note?.body, 'Long read');
    expect(restored.note?.paper, 'sunset');
    expect(restored.id, 'send-1');
    expect(restored.content, 'hello');
    expect(restored.media.first.url, 'https://cdn.kyron.app/pic.jpg');
    expect(restored.media.first.width, 1200);
    expect(restored.media.first.alt, 'a picture');
    expect(restored.media.last.kind, MediaKind.video);
    expect(restored.media.last.thumbnailPath, '/cache/still.jpg');
    expect(restored.poll!.options, ['yes', 'no', '']);
    expect(restored.poll!.durationMinutes, 90);
    expect(restored.topics, ['birds']);
    expect(restored.quoting!.id, 'q1');
    expect(restored.quoting!.content, 'the quoted words');
    expect(restored.replyPolicy, ReplyPolicy.everyone);
  });
}
