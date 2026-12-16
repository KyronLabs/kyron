import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/conversation.dart';
import 'package:kyron_app/models/message_link_card.dart';
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/providers/keys_provider.dart';
import 'package:kyron_app/providers/messages_provider.dart';
import 'package:kyron_app/repositories/feed_repository.dart';
import 'package:kyron_app/repositories/keys_repository.dart';
import 'package:kyron_app/repositories/messages_repository.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/services/message_vault.dart';
import 'package:kyron_app/services/send_outbox.dart';

final when = DateTime(2026, 12, 10);

const recording = PendingMedia(
  path: '/tmp/note.m4a',
  kind: MediaKind.voice,
  duration: Duration(seconds: 4),
  waveform: [10, 60, 30],
);

/// A repository that answers from memory, so a message's road through the
/// queue can be watched without a server.
class _Repo extends MessagesRepository {
  _Repo(this.thread) : super(ApiClient());

  List<DirectMessage> thread;

  /// What the next send throws, if anything. Null clears the fault.
  Object? fault;

  final bodies = <String>[];
  final clientIds = <String>[];
  final repliedTo = <String?>[];
  final sentMedia = <List<PendingMedia>>[];
  final onceUploads = <String>[];

  /// Holds every send until [release] fires, so a send can be watched while
  /// it is still in the queue's hands.
  Completer<void>? held;

  @override
  Future<MessagePage> messages(
    String id, {
    String? cursor,
    int limit = 40,
  }) async =>
      MessagePage(
        items: thread,
        people: const [],
        lastReadAt: null,
      );

  @override
  Future<DirectMessage> send(
    String id,
    String body, {
    List<PendingMedia> media = const [],
    String? replyToId,
    String? clientRequestId,
    String? linkCard,
    OnceUpload? once,
  }) async {
    final hold = held;
    if (hold != null) await hold.future;
    if (fault != null) throw fault!;
    bodies.add(body);
    clientIds.add(clientRequestId ?? '');
    repliedTo.add(replyToId);
    sentMedia.add(media);
    return DirectMessage(
      id: 'sent-${bodies.length}',
      body: body,
      senderId: 'me',
      createdAt: when,
      replyToId: replyToId,
      clientRequestId: clientRequestId,
    );
  }

  @override
  Future<OnceUpload> uploadOnce(PendingMedia pending) async {
    onceUploads.add(pending.path);
    return OnceUpload(ref: 'once-1', kind: pending.kind);
  }

  @override
  Future<void> markRead(String id) async {}
}

/// Puts an attachment on the public bucket, the way the app's real uploads
/// would, without touching a file system.
class _Uploads extends FeedRepository {
  _Uploads() : super(ApiClient());

  @override
  Future<PendingMedia> uploadMedia(PendingMedia media) async =>
      media.copyWith(url: 'https://cdn.invalid/${media.kind.name}.m4a');
}

MessageVault _vault() => MessageVault(KeysRepository(ApiClient()));

SendOutbox _outbox(
  _Repo repo, {
  OutboxStore? store,
  FeedRepository? uploads,
  List<Duration> retryDelays = const [Duration.zero, Duration.zero],
  void Function(OutboxSend, DirectMessage)? onPosted,
  void Function(OutboxSend)? onGaveUp,
}) =>
    SendOutbox(
      repository: FeedRepository(ApiClient()),
      store: store ?? MemoryOutboxStore(),
      retryDelays: retryDelays,
      onDeliverMessage: (send, waiting) => MessageSender(repo, _vault())
          .deliver(send, waiting: waiting, publicUploads: uploads),
      onMessagePosted: onPosted,
      onGiveUp: (send, error) async => onGaveUp?.call(send),
    );

ThreadNotifier _thread(_Repo repo, SendOutbox outbox) =>
    ThreadNotifier(repo, _vault(), 'c1', outbox: outbox);

/// A thread and its queue, wired the way the app wires them: the queue's
/// answer takes the row the thread drew, and its giving up dims that row.
(ThreadNotifier, SendOutbox) _wired(
  _Repo repo, {
  OutboxStore? store,
  FeedRepository? uploads,
  void Function(OutboxSend)? onGaveUp,
}) {
  late final ThreadNotifier thread;
  final outbox = _outbox(
    repo,
    store: store,
    uploads: uploads,
    onPosted: (send, message) => thread.delivered(send.id, message),
    onGaveUp: (send) {
      onGaveUp?.call(send);
      thread.sendGaveUp(send);
    },
  );
  thread = _thread(repo, outbox);
  return (thread, outbox);
}

void main() {
  test('a message is drawn the moment it is sent, and goes out under its id',
      () async {
    final repo = _Repo(const []);
    final (thread, outbox) = _wired(repo);
    await Future<void>.delayed(Duration.zero);

    await thread.send('hello there', senderId: 'me');
    final drawn = thread.state.messages.single;
    expect(drawn.sending, isTrue);
    expect(drawn.body, 'hello there');
    expect(repo.bodies, isEmpty);

    await outbox.idle();
    expect(repo.bodies, ['hello there']);
    expect(repo.clientIds, [drawn.id]);
    expect(thread.state.messages.single.id, 'sent-1');
    expect(thread.state.messages.single.sending, isFalse);
    expect(thread.state.messages.single.clientRequestId, drawn.id);
  });

  test(
      'a send the queue gave up on dims in its thread, and Retry hands it '
      'back under the same id', () async {
    final repo = _Repo(const [])..fault = const SocketException('offline');
    final given = <OutboxSend>[];
    final (thread, outbox) = _wired(repo, onGaveUp: given.add);
    await Future<void>.delayed(Duration.zero);

    await thread.send('hello there', senderId: 'me');
    final drawn = thread.state.messages.single;
    await outbox.idle();

    expect(given.single.id, drawn.id);
    final failed = thread.state.messages.single;
    expect(failed.failed, isTrue);
    expect(failed.sending, isFalse);
    expect(repo.bodies, isEmpty);

    repo.fault = null;
    await thread.retry(failed);
    await outbox.idle();

    // The only send that ever got through is the retry, under the id the
    // failed one was minted with.
    expect(repo.clientIds, [drawn.id]);
    expect(thread.state.messages.single.id, 'sent-1');
    expect(thread.state.messages.where((m) => m.failed), isEmpty);
  });

  test('the server echo of a queued message is not drawn beside its row',
      () async {
    final repo = _Repo(const []);
    final (thread, outbox) = _wired(repo);
    await Future<void>.delayed(Duration.zero);

    await thread.send('hello there', senderId: 'me');
    await outbox.idle();
    expect(thread.state.messages.single.id, 'sent-1');

    // The page now holds what the thread already drew: the same message,
    // under the id it was minted with.
    repo.thread = [thread.state.messages.single];
    await thread.pullNewest();
    expect(thread.state.messages.length, 1);
    expect(thread.state.messages.single.id, 'sent-1');
  });

  test('a voice note rides the queue like any other message', () async {
    final file = File(recording.path)..createSync(recursive: true);
    addTearDown(file.deleteSync);
    final repo = _Repo(const []);
    final (thread, outbox) = _wired(repo, uploads: _Uploads());
    await Future<void>.delayed(Duration.zero);

    await thread.sendVoice(recording, senderId: 'me', replyToId: 'm1');
    final drawn = thread.state.messages.single;
    expect(drawn.sending, isTrue);
    expect(drawn.media.single.url, '/tmp/note.m4a');

    await outbox.idle();
    expect(repo.bodies, ['']);
    expect(repo.repliedTo, ['m1']);
    expect(repo.clientIds, [drawn.id]);
    expect(repo.sentMedia.single.single.url, 'https://cdn.invalid/voice.m4a');
    expect(thread.state.messages.single.id, 'sent-1');
  });

  test(
      'a view-once send rides the queue, uploaded from its file when it '
      'goes out', () async {
    final repo = _Repo(const []);
    final (thread, outbox) = _wired(repo);
    await Future<void>.delayed(Duration.zero);

    await thread.sendOnce(recording, senderId: 'me', replyToId: 'm1');
    final drawn = thread.state.messages.single;
    expect(drawn.once, isNotNull);
    expect(drawn.sending, isTrue);

    await outbox.idle();
    expect(repo.onceUploads, ['/tmp/note.m4a']);
    expect(repo.bodies, ['']);
    expect(repo.clientIds, [drawn.id]);
    expect(thread.state.messages.single.id, 'sent-1');
  });

  test('a message still waiting its turn can be taken back whole', () async {
    final repo = _Repo(const []);
    final queue = MemoryOutboxStore();
    final (thread, outbox) = _wired(repo, store: queue);
    await Future<void>.delayed(Duration.zero);

    // The first send holds the queue; the second only waits.
    repo.held = Completer<void>();
    await thread.send('first', senderId: 'me');
    await thread.send('second', senderId: 'me');
    final waiting = thread.state.messages.last;
    expect(waiting.body, 'second');

    await thread.remove(waiting);
    expect(thread.state.messages.length, 1);

    repo.held!.complete();
    await outbox.idle();

    expect(repo.bodies, ['first']);
    expect(queue.rows, isEmpty);
  });
}
