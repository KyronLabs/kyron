// lib/services/send_outbox.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/music_clip.dart';
import '../models/post_note.dart';
import '../models/composer_poll.dart';
import '../models/conversation.dart';
import '../models/feed_post.dart';
import '../models/post_comment.dart';
import '../models/post_media.dart';
import '../repositories/feed_repository.dart';
import '../utils/api_error_message.dart';
import 'app_log.dart';
import 'platform_support.dart';

/// One send held by the outbox: everything the repository needs -- a post, a
/// comment under [postId] answering [parentId], or a message into
/// [conversationId] -- plus everything the writer would need to take it back
/// if it never lands.
class OutboxSend {
  /// The client-generated id minted when Post was pressed. Every attempt of
  /// this send carries it, so the server answers a retry with the post that
  /// already exists rather than writing a second one.
  final String id;

  final String content;
  final List<PendingMedia> media;

  /// The post this send is a comment on, and the comment it answers, when it
  /// is a comment rather than a post. Both null on a post.
  final String? postId;
  final String? parentId;

  /// The thread a message goes into, when this send is a message rather than
  /// a post. Null on everything else.
  ///
  /// The body held here is the words as written, on this device only -- the
  /// same trust a draft already has. Sealing happens at delivery, on the
  /// device, in [MessageSender]: the one place a message is sealed, and the
  /// reason the queue never carries ciphertext made for a key that may have
  /// been replaced by the time the send goes out.
  final String? conversationId;

  /// The message this one answers, when it is a reply in a thread. The id
  /// only, never the quoted words -- the server stores what the phone sends
  /// and must never be handed a reason to hold plaintext.
  final String? replyToId;

  /// The card for the first link in a message's words, as the device encoded
  /// it. Sealed with the words at delivery, and dropped if the words go
  /// unsealed -- an open card would hand the address to the server, which is
  /// exactly what sealing the words was for.
  final String? linkCard;

  /// The one attachment to be opened once by each person it goes to. Held as
  /// the file on this device, and uploaded to the private bucket at delivery
  /// -- a reference from an earlier attempt outlives nothing.
  final PendingMedia? once;

  final String? quotedPostId;
  final ReplyPolicy replyPolicy;
  final MusicClip? music;
  final PostNote? note;
  final ComposerPoll? poll;
  final List<String> topics;

  /// The post being quoted, kept whole for the same reason a draft keeps it:
  /// handing a failed send back without its quote turns a reply into a bare
  /// post, and re-fetching it needs a network the device may not have.
  final QuotedPost? quoting;

  final DateTime createdAt;

  const OutboxSend({
    required this.id,
    required this.content,
    this.media = const [],
    this.postId,
    this.parentId,
    this.conversationId,
    this.replyToId,
    this.linkCard,
    this.once,
    this.quotedPostId,
    this.replyPolicy = ReplyPolicy.everyone,
    this.music,
    this.note,
    this.poll,
    this.topics = const [],
    this.quoting,
    required this.createdAt,
  });

  /// A comment: written under a post, answering a comment when [parentId]
  /// says so.
  bool get isComment => postId != null;

  /// A message: written into a thread, answering [replyToId] when it says so.
  bool get isMessage => conversationId != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'media': [for (final item in media) _pendingToJson(item)],
        if (postId != null) 'postId': postId,
        if (parentId != null) 'parentId': parentId,
        if (conversationId != null) 'conversationId': conversationId,
        if (replyToId != null) 'replyToId': replyToId,
        if (linkCard != null) 'linkCard': linkCard,
        if (once != null) 'once': _pendingToJson(once!),
        if (quotedPostId != null) 'quotedPostId': quotedPostId,
        'replyPolicy': replyPolicy.wire,
        if (music != null) 'music': music!.toJson(),
        if (note != null) 'note': note!.toJson(),
        if (poll != null)
          'poll': {
            // The options as typed, blanks included, so a poll being written
            // when the send was queued comes back exactly as it was.
            'options': poll!.options,
            'durationMinutes': poll!.durationMinutes,
          },
        if (topics.isNotEmpty) 'topics': topics,
        if (quoting != null) 'quoting': quoting!.toJson(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory OutboxSend.fromJson(Map<String, dynamic> json) {
    final poll = json['poll'];
    final topics = json['topics'];
    final quoting = json['quoting'];
    final media = json['media'];
    return OutboxSend(
      id: json['id'] as String? ?? '',
      content: json['content'] as String? ?? '',
      media: [
        if (media is List)
          for (final item in media)
            if (item is Map<String, dynamic>) _pendingFromJson(item),
      ],
      postId: json['postId'] as String?,
      parentId: json['parentId'] as String?,
      conversationId: json['conversationId'] as String?,
      replyToId: json['replyToId'] as String?,
      linkCard: json['linkCard'] as String?,
      once: json['once'] is Map<String, dynamic>
          ? _pendingFromJson(json['once'] as Map<String, dynamic>)
          : null,
      quotedPostId: json['quotedPostId'] as String?,
      replyPolicy: ReplyPolicy.fromJson(json['replyPolicy']),
      music: MusicClip.read(json['music']),
      note: PostNote.read(json['note']),
      poll: poll is Map<String, dynamic>
          ? ComposerPoll(
              options: [
                for (final option in (poll['options'] as List<dynamic>? ?? []))
                  option as String? ?? '',
              ],
              durationMinutes: (poll['durationMinutes'] as num?)?.toInt() ??
                  ComposerPoll.defaultDuration,
            )
          : null,
      topics: [
        if (topics is List)
          for (final slug in topics) slug as String,
      ],
      quoting:
          quoting is Map<String, dynamic> ? QuotedPost.fromJson(quoting) : null,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

Map<String, dynamic> _pendingToJson(PendingMedia item) => {
      'path': item.path,
      'kind': item.kind.name,
      if (item.width != null) 'width': item.width,
      if (item.height != null) 'height': item.height,
      if (item.url != null) 'url': item.url,
      if (item.alt != null) 'alt': item.alt,
      if (item.thumbnailPath != null) 'thumbnailPath': item.thumbnailPath,
      if (item.thumbnailUrl != null) 'thumbnailUrl': item.thumbnailUrl,
      if (item.duration != null) 'durationMs': item.duration!.inMilliseconds,
      if (item.waveform.isNotEmpty) 'waveform': item.waveform,
    };

PendingMedia _pendingFromJson(Map<String, dynamic> json) => PendingMedia(
      path: json['path'] as String? ?? '',
      kind: MediaKind.values.firstWhere(
        (kind) => kind.name == json['kind'],
        orElse: () => MediaKind.image,
      ),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      url: json['url'] as String?,
      alt: json['alt'] as String?,
      thumbnailPath: json['thumbnailPath'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      duration: json['durationMs'] is num
          ? Duration(milliseconds: (json['durationMs'] as num).toInt())
          : null,
      waveform: (json['waveform'] as List<dynamic>? ?? const [])
          .whereType<num>()
          .map((value) => value.toInt().clamp(0, 100))
          .toList(),
    );

/// One row of the queue: the send, and how many times it has been tried.
class PersistedSend {
  final OutboxSend send;
  final int attempts;
  final String? lastError;

  const PersistedSend({required this.send, this.attempts = 0, this.lastError});
}

/// Where the queue lives while nobody is sending.
///
/// The outbox itself never assumes one: a platform without the on-device
/// database still gets the queue, held in memory, which is every behaviour
/// short of surviving the process being killed.
abstract class OutboxStore {
  Future<List<PersistedSend>> loadAll();
  Future<void> write(PersistedSend row);
  Future<void> delete(String id);
}

/// The queue on the device, in its own database beside the drafts one.
class SqfliteOutboxStore implements OutboxStore {
  Database? _database;

  Future<Database> get _db async {
    return _database ??= await openDatabase(
      p.join(await getDatabasesPath(), 'kyron_send_queue.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE send_queue(
            id TEXT PRIMARY KEY,
            payload TEXT NOT NULL,
            attempts INTEGER NOT NULL DEFAULT 0,
            lastError TEXT,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  @override
  Future<List<PersistedSend>> loadAll() async {
    final rows = await (await _db).query('send_queue', orderBy: 'createdAt');
    return [
      for (final row in rows) _rowOf(row),
    ];
  }

  @override
  Future<void> write(PersistedSend row) async {
    await (await _db).insert(
      'send_queue',
      {
        'id': row.send.id,
        'payload': jsonEncode(row.send.toJson()),
        'attempts': row.attempts,
        'lastError': row.lastError,
        'createdAt': row.send.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> delete(String id) async {
    await (await _db).delete('send_queue', where: 'id = ?', whereArgs: [id]);
  }

  PersistedSend _rowOf(Map<String, Object?> row) {
    Map<String, dynamic> payload = const {};
    final raw = row['payload'] as String?;
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) payload = decoded;
      } on FormatException {
        // A row holding something unreadable is still a row holding
        // somebody's words; an empty send fails honestly rather than losing
        // the row.
      }
    }
    return PersistedSend(
      send: OutboxSend.fromJson(payload),
      attempts: (row['attempts'] as int?) ?? 0,
      lastError: row['lastError'] as String?,
    );
  }
}

/// Everything the app keeps in memory while a queue entry is between attempts.
///
/// Where the device has no database -- the web, the tests -- the queue lives
/// here instead: every behaviour except surviving a kill.
class MemoryOutboxStore implements OutboxStore {
  final Map<String, PersistedSend> _rows = {};

  @override
  Future<List<PersistedSend>> loadAll() async =>
      _rows.values.toList(growable: false);

  @override
  Future<void> write(PersistedSend row) async => _rows[row.send.id] = row;

  @override
  Future<void> delete(String id) async => _rows.remove(id);

  /// For a test that wants to look inside the queue between statements.
  List<PersistedSend> get rows => List.unmodifiable(_rows.values);
}

/// The queue a post leaves the composer into.
///
/// Pressing Post hands the send here and closes the screen. The queue holds
/// the uploads, the create and the retries: leave the composer, background the
/// app, open the post straight away, and the send finishes without you. Where
/// the device has a database the queue survives the process being killed, and
/// [resume] puts anything still unsent back in flight on the next launch.
///
/// Retries exist because the queue now sends from a background that loses the
/// network, and each one carries the send's own id, so it can never become a
/// second post. A send that cannot land at all is handed back with its reason
/// rather than dropped.
class SendOutbox {
  final FeedRepository _repository;
  final OutboxStore _store;

  /// Told when a queued send became a post, so the feed can show it at the
  /// top without waiting for the next refresh.
  final void Function(FeedPost post)? onPosted;

  /// Told when a queued send became a comment, with the client id it was
  /// queued under, so the thread it was drawn in can swap the row it drew
  /// for the one that exists.
  final void Function(String clientId, PostComment comment)? onCommentPosted;

  /// Turns a queued message into a sent one: seals it, settles its
  /// attachments, and answers with the message as its own thread shows it.
  ///
  /// Messaging owns this -- the queue is what holds the words and tries
  /// again, and sealing stays where it has always been, on the device, in
  /// [MessageSender]. [waiting] is the uploads still running in the composer
  /// when Send was pressed, by file path; whatever they never answer is the
  /// deliverer's to fight for from the file on disk.
  final Future<DirectMessage> Function(
    OutboxSend send,
    Map<String, Future<PendingMedia?>> waiting,
  )? onDeliverMessage;

  /// Told when a queued send became a message, so the thread it was written
  /// in can swap the bubble it drew for the one that exists.
  final void Function(OutboxSend send, DirectMessage message)? onMessagePosted;

  /// Told when a send will not land, with its reason.
  final Future<void> Function(OutboxSend send, String error)? onGiveUp;

  /// How long to wait between tries. Two automatic retries: long enough for a
  /// tunnel to come back, short enough that the author has not given up on
  /// the post first.
  final List<Duration> retryDelays;

  final Future<bool> Function(String path)? _fileExists;

  /// Upload futures still running elsewhere -- in the composer, when Post was
  /// pressed while an attachment was mid-flight -- by send id and file path.
  final Map<String, Map<String, Future<PendingMedia?>>> _uploads = {};

  final Set<String> _inFlight = {};

  /// Sends waiting out their backoff, each with its own timer -- without
  /// this, the pump would pick a failed send straight back up and retry it in
  /// a tight loop.
  final Map<String, Timer> _retryTimers = {};
  bool _pumping = false;
  bool _disposed = false;

  SendOutbox({
    required FeedRepository repository,
    OutboxStore? store,
    this.onPosted,
    this.onCommentPosted,
    this.onDeliverMessage,
    this.onMessagePosted,
    this.onGiveUp,
    this.retryDelays = const [Duration(seconds: 5), Duration(seconds: 30)],
    Future<bool> Function(String path)? fileExists,
  })  : _repository = repository,
        _store = store ?? defaultStore(),
        _fileExists = fileExists;

  static OutboxStore defaultStore() => PlatformSupport.current.localDatabase
      ? SqfliteOutboxStore()
      : MemoryOutboxStore();

  /// Takes the send into the queue and gets on with it.
  ///
  /// The upload futures still running in the composer come with it: the send
  /// waits for them rather than starting a second upload of the same bytes,
  /// and anything that never finishes is retried from the file on disk. The
  /// queue is written before the first attempt, so a process killed mid-send
  /// finds the send again on the next launch.
  Future<void> enqueue(
    OutboxSend send, {
    Map<String, Future<PendingMedia?>> uploads = const {},
  }) async {
    if (uploads.isNotEmpty) _uploads[send.id] = Map.of(uploads);
    try {
      await _store.write(PersistedSend(send: send));
    } on Object catch (error) {
      // A queue that cannot be written is still a queue: the send proceeds in
      // memory, which is every behaviour except surviving a kill.
      AppLog.instance.error('outbox', 'The send queue would not write: $error');
    }
    _pump();
  }

  /// Puts anything the last process left behind back in flight. Called once,
  /// at launch, before anybody is watching for the post.
  Future<void> resume() async => _pump();

  /// Takes a queued send back out, at its writer's word: the bubble it drew
  /// was taken away, and a message delivered to nobody the writer meant to
  /// spare is worse than one never sent. An attempt already in flight
  /// finishes; nothing starts after this.
  Future<void> forget(String id) => _store.delete(id);

  /// Waits until nothing is queued, sending or scheduled to be retried.
  /// A convenience for tests, which would otherwise have to guess when the
  /// backoff timer has gone off.
  Future<void> idle() async {
    while (_pumping || _retryTimers.isNotEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  }

  void _pump() {
    if (_disposed || _pumping) return;
    _pumping = true;
    () async {
      try {
        while (!_disposed) {
          final rows = await _loadAll();
          // Oldest first: a post made before the one after it should not end
          // up beneath it because its upload finished later.
          final next = rows
              .where((row) =>
                  !_inFlight.contains(row.send.id) &&
                  !_retryTimers.containsKey(row.send.id))
              .toList(growable: false);
          if (next.isEmpty) return;
          for (final row in next) {
            _inFlight.add(row.send.id);
            try {
              await _attempt(row);
            } finally {
              _inFlight.remove(row.send.id);
            }
          }
        }
      } on Object catch (error) {
        AppLog.instance.error('outbox', 'The send queue stalled: $error');
      } finally {
        _pumping = false;
      }
    }();
  }

  Future<List<PersistedSend>> _loadAll() async {
    try {
      return await _store.loadAll();
    } on Object catch (error) {
      AppLog.instance.error('outbox', 'The send queue would not read: $error');
      return const [];
    }
  }

  Future<void> _attempt(PersistedSend row) async {
    final send = row.send;
    try {
      if (send.isMessage) {
        // The uploads still going up when Send was pressed belong to the
        // send now, and go with it to whoever seals and delivers it.
        final waiting =
            _uploads.remove(send.id) ?? const <String, Future<PendingMedia?>>{};
        final message = await _deliverMessage(send, waiting);
        await _store.delete(send.id);
        AppLog.instance.info(
          'outbox',
          'Message ${message.id} delivered from the queue.',
        );
        onMessagePosted?.call(send, message);
      } else if (send.isComment) {
        final comment = await _deliverComment(send);
        await _store.delete(send.id);
        AppLog.instance.info(
          'outbox',
          'Reply ${comment.id} delivered from the queue.',
        );
        onCommentPosted?.call(send.id, comment);
      } else {
        final post = await _deliver(send);
        await _store.delete(send.id);
        AppLog.instance
            .info('outbox', 'Post ${post.id} delivered from the queue.');
        onPosted?.call(post);
      }
    } on Object catch (error) {
      await _failed(row, error);
    }
  }

  /// Settles the send's attachments: the ones already uploaded, plus the
  /// answers of the uploads still running when the send left its writer, plus
  /// a fight for the rest from the files on disk.
  Future<List<PendingMedia>> _settledAttachments(OutboxSend send) async {
    final settled = <PendingMedia>[];
    final waiting =
        _uploads.remove(send.id) ?? const <String, Future<PendingMedia?>>{};
    for (final item in send.media) {
      if (item.isReady) {
        settled.add(item);
        continue;
      }

      // An attachment still going up when Post was pressed: take its answer
      // rather than fighting it for the same bytes.
      var done = await _settle(waiting[item.path]);
      done ??= await _uploadFromDisk(item);
      if (done != null && done.isReady) {
        settled.add(done);
      } else {
        AppLog.instance.error(
          'outbox',
          'Attachment ${item.path} is gone; the send goes without it.',
        );
      }
    }

    if (send.content.trim().isEmpty &&
        settled.isEmpty &&
        send.note == null &&
        send.music == null) {
      // Said here rather than spent on a request the server has already
      // refused once: the writer only sends when something is there, so this
      // is what is left when every attachment failed on the way.
      throw const OutboxRejection('A post needs text or an attachment.');
    }
    return settled;
  }

  Future<FeedPost> _deliver(OutboxSend send) async {
    final settled = await _settledAttachments(send);

    final post = await _repository.create(
      send.content,
      media: settled,
      quotedPostId: send.quotedPostId,
      replyPolicy: send.replyPolicy,
      music: send.music,
      note: send.note,
      poll: send.poll,
      topics: send.topics,
      // The id minted when Post was pressed, on every attempt: a retry meets
      // the post that already exists rather than writing a second one.
      clientRequestId: send.id,
    );

    // The post is written either way, so this is not a failure to retry --
    // but it is not a success to stay quiet about. A poll that went out and
    // came back missing means the server did not store it.
    if (send.poll != null && post.poll == null) {
      AppLog.instance.error(
        'outbox',
        'Post ${post.id} came back without the poll that was sent '
            '(${send.poll!.filled.length} answers).',
      );
    } else if (settled.isNotEmpty && post.media.length < settled.length) {
      AppLog.instance.error(
        'outbox',
        'Post ${post.id} came back with ${post.media.length} of '
            '${settled.length} attachments.',
      );
    }

    return post;
  }

  /// A message is sealed and delivered by messaging itself -- see
  /// [onDeliverMessage]. The queue holds the words, the retries and the
  /// client id; it does not know a key from a kickstand.
  Future<DirectMessage> _deliverMessage(
    OutboxSend send,
    Map<String, Future<PendingMedia?>> waiting,
  ) async {
    final deliver = onDeliverMessage;
    if (deliver == null) {
      throw StateError('No message deliverer was wired into the send queue.');
    }
    return deliver(send, waiting);
  }

  /// A comment is a post with a parent: the same queue, the same retries, the
  /// same client id on every attempt, a different endpoint.
  Future<PostComment> _deliverComment(OutboxSend send) async {
    final settled = await _settledAttachments(send);
    final comment = await _repository.addComment(
      send.postId!,
      send.content,
      parentId: send.parentId,
      music: send.music,
      media: settled,
      clientRequestId: send.id,
    );

    // As with a post: written either way, so not a failure to retry -- but
    // not a success to stay quiet about either.
    if (settled.isNotEmpty && comment.media.length < settled.length) {
      AppLog.instance.error(
        'outbox',
        'Reply ${comment.id} came back with ${comment.media.length} of '
            '${settled.length} attachments.',
      );
    }

    return comment;
  }

  Future<PendingMedia?> _settle(Future<PendingMedia?>? upload) async {
    if (upload == null) return null;
    try {
      return await upload;
    } on Object {
      return null;
    }
  }

  /// Uploads an attachment from its file, for a send whose upload never
  /// finished -- queued mid-flight and resumed, or picked up by [resume] after
  /// a kill. A file the system wiped from cache fails honestly, as it already
  /// did in the composer's tray.
  Future<PendingMedia?> _uploadFromDisk(PendingMedia item) async {
    final check = _fileExists;
    final exists =
        check != null ? await check(item.path) : File(item.path).existsSync();
    if (!exists) return null;
    try {
      return await _repository.uploadMedia(item);
    } on Object catch (error) {
      AppLog.instance.error('outbox', 'Attachment ${item.path}: $error');
      return null;
    }
  }

  Future<void> _failed(PersistedSend row, Object error) async {
    final send = row.send;
    final attempts = row.attempts + 1;
    final retryable = _isRetryable(error);
    AppLog.instance.error(
      'outbox',
      'Send ${send.id} failed (attempt $attempts): $error',
    );

    if (!retryable || attempts > retryDelays.length) {
      final message = error is OutboxRejection
          ? error.message
          : describeApiError(error, sessionIsLive: true);
      await _store.delete(send.id);
      AppLog.instance.error('outbox', 'Send ${send.id} given up: $message');
      await onGiveUp?.call(send, message);
      return;
    }

    try {
      await _store.write(
        PersistedSend(send: send, attempts: attempts, lastError: '$error'),
      );
    } on Object catch (writeError) {
      AppLog.instance
          .error('outbox', 'The send queue would not write: $writeError');
    }
    _scheduleRetry(send.id, retryDelays[attempts - 1]);
  }

  /// The server saying no is an answer; the network saying nothing is a delay.
  /// A 4xx will fail again identically, so it is not retried -- with 408 and
  /// 429 excepted, which are the clock and the queue, not the post.
  bool _isRetryable(Object error) {
    if (error is OutboxRejection) return false;
    if (error is DioException) {
      final status = error.response?.statusCode;
      if (status != null &&
          status >= 400 &&
          status < 500 &&
          status != 408 &&
          status != 429) {
        return false;
      }
    }
    return true;
  }

  void _scheduleRetry(String id, Duration delay) {
    if (_disposed) return;
    _retryTimers[id]?.cancel();
    _retryTimers[id] = Timer(delay, () {
      _retryTimers.remove(id);
      _pump();
    });
  }

  void dispose() {
    _disposed = true;
    for (final timer in _retryTimers.values) {
      timer.cancel();
    }
    _retryTimers.clear();
  }
}

/// A refusal that does not need the network to say it twice.
class OutboxRejection implements Exception {
  final String message;

  const OutboxRejection(this.message);

  @override
  String toString() => message;
}
