import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/repositories/feed_repository.dart';
import 'package:kyron_app/services/api_client.dart';

/// What one scripted request answers: a status code with an empty body, or a
/// JSON body with an optional `_status` to answer something other than 200.
class _Answer {
  _Answer.status(this.status) : body = const {};
  _Answer.json(this.body) : status = 200;

  factory _Answer.withStatus(int status, Map<String, Object?> body) {
    final clean = Map<String, Object?>.from(body)..remove('_status');
    return _Answer._(status, clean);
  }

  const _Answer._(this.status, this.body);

  final int status;
  final Map<String, Object?> body;
}

/// Answers the chunk endpoints out of a scripted list, and records every
/// request the upload made. No network.
class _CannedChunks implements HttpClientAdapter {
  _CannedChunks();

  /// The requests this was asked, as `METHOD path` plus the envelope a chunk
  /// carries.
  final List<String> seen = [];

  /// The bytes each request carried, in order.
  final List<Uint8List> bodies = [];

  /// What to answer, one entry per request this is expected to get.
  final List<_Answer> script = [];

  int _next = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final chunks = await requestStream?.fold<List<int>>(
      <int>[],
      (all, chunk) => all..addAll(chunk),
    );
    bodies.add(chunks == null ? Uint8List(0) : Uint8List.fromList(chunks));
    final envelope = options.headers.containsKey('x-offset')
        ? ' @${options.headers['x-offset']}/${options.headers['x-total']}'
        : '';
    seen.add('${options.method} ${options.path}$envelope');
    if (_next >= script.length) {
      fail('the upload made a request the test did not script: ${seen.last}');
    }
    final answer = script[_next++];
    return ResponseBody.fromString(
      jsonEncode(answer.body),
      answer.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A clip of [kb] kilobytes on disk, deleted when the test is done.
Future<File> _clip(int kb) async {
  final dir = await Directory.systemTemp.createTemp('kyron-clip-test');
  final file = File('${dir.path}/clip.mp4');
  final bytes = Uint8List(kb * 1024);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = 7;
  }
  await file.writeAsBytes(bytes);
  return file;
}

/// The request line without the envelope, so ids can be compared across
/// requests that carried different offsets.
String _pathOf(String seen) => seen.split(' ')[1];

FeedRepository _repo(_CannedChunks adapter) {
  final api = ApiClient();
  // The real ones read a Supabase session that no test has.
  api.dio.interceptors.clear();
  api.dio.httpClientAdapter = adapter;
  return FeedRepository(api);
}

void main() {
  test('a clip small enough to be one chunk finishes in one request', () async {
    final file = await _clip(8);
    addTearDown(() => file.parent.delete(recursive: true));
    final adapter = _CannedChunks()
      ..script.addAll([
        _Answer.json({'received': 0}),
        _Answer.json({
          'received': 8192,
          'media': {
            'url': 'https://cdn.invalid/post-media/clip.mp4',
            'kind': 'VIDEO',
            'thumbnailUrl':
                'https://cdn.invalid/post-media/clip.mp4.poster.jpg',
            'durationMs': 8000,
          },
        }),
      ]);

    final done = await _repo(adapter).uploadMedia(PendingMedia(
      path: file.path,
      kind: MediaKind.video,
    ));

    expect(done.url, 'https://cdn.invalid/post-media/clip.mp4');
    expect(done.thumbnailUrl,
        'https://cdn.invalid/post-media/clip.mp4.poster.jpg');
    expect(done.error, isNull);
    // The whole clip went up as one acknowledged piece.
    expect(adapter.bodies.last, hasLength(8192));
    // The same id names the upload in both requests: this is what a retry
    // must ask for by.
    expect(_pathOf(adapter.seen[1]), _pathOf(adapter.seen[0]));
  });

  test('the still the composer made is held before any piece goes up',
      () async {
    final file = await _clip(8);
    addTearDown(() => file.parent.delete(recursive: true));
    final still = File('${file.parent.path}/still.jpg');
    await still.writeAsBytes([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]);
    final adapter = _CannedChunks()
      ..script.addAll([
        _Answer.json({'received': 0}),
        _Answer.json({}),
        _Answer.json({
          'received': 8192,
          'media': {
            'url': 'https://cdn.invalid/post-media/clip.mp4',
            'kind': 'VIDEO',
          },
        }),
      ]);

    await _repo(adapter).uploadMedia(PendingMedia(
      path: file.path,
      kind: MediaKind.video,
      thumbnailPath: still.path,
    ));

    expect(adapter.seen[1], contains('POST /media/chunks/'));
  });

  test('a clip past 4 MB rides in pieces, each acknowledged on its own',
      () async {
    final file = await _clip(5 * 1024);
    addTearDown(() => file.parent.delete(recursive: true));
    const total = 5 * 1024 * 1024;
    const piece = 4 * 1024 * 1024;
    final adapter = _CannedChunks()
      ..script.addAll([
        _Answer.json({'received': 0}),
        _Answer.json({'received': piece}),
        _Answer.json({
          'received': total,
          'media': {
            'url': 'https://cdn.invalid/post-media/clip.mp4',
            'kind': 'VIDEO',
          },
        }),
      ]);

    await _repo(adapter).uploadMedia(PendingMedia(
      path: file.path,
      kind: MediaKind.video,
    ));

    expect(adapter.bodies[1], hasLength(piece));
    expect(adapter.bodies[2], hasLength(total - piece));
    expect(adapter.seen[1], contains('@0/$total'));
    expect(adapter.seen[2], contains('@$piece/$total'));
  });

  test('a piece whose answer was lost carries on from where the server got',
      () async {
    final file = await _clip(8);
    addTearDown(() => file.parent.delete(recursive: true));
    final adapter = _CannedChunks()
      ..script.addAll([
        _Answer.json({'received': 0}),
        // The server counted the piece, but its answer never arrived. The
        // retry of the same piece meets a 409 carrying the offset to move
        // to, and carries on from there instead of writing the piece twice.
        _Answer.withStatus(409, {'received': 4096}),
        _Answer.json({
          'received': 8192,
          'media': {
            'url': 'https://cdn.invalid/post-media/clip.mp4',
            'kind': 'VIDEO',
          },
        }),
      ]);

    final done = await _repo(adapter).uploadMedia(PendingMedia(
      path: file.path,
      kind: MediaKind.video,
    ));

    expect(done.url, 'https://cdn.invalid/post-media/clip.mp4');
    final puts = adapter.seen.where((call) => call.startsWith('PUT')).toList();
    expect(puts, hasLength(2));
    expect(puts[0], contains('@0/8192'));
    expect(puts[1], contains('@4096/8192'));
  });

  test('a send the queue retries asks how far the server got and finishes',
      () async {
    final file = await _clip(5 * 1024);
    addTearDown(() => file.parent.delete(recursive: true));
    const total = 5 * 1024 * 1024;
    const piece = 4 * 1024 * 1024;

    // The first attempt got one piece up before the network died under the
    // second.
    final dropped = _CannedChunks()
      ..script.addAll([
        _Answer.json({'received': 0}),
        _Answer.json({'received': piece}),
        _Answer.status(500),
      ]);
    await expectLater(
      _repo(dropped).uploadMedia(PendingMedia(
        path: file.path,
        kind: MediaKind.video,
      )),
      throwsA(anything),
    );

    // The retry asks first, hears where the first attempt stopped, and
    // sends only what is missing.
    final resumed = _CannedChunks()
      ..script.addAll([
        _Answer.json({'received': piece}),
        _Answer.json({
          'received': total,
          'media': {
            'url': 'https://cdn.invalid/post-media/clip.mp4',
            'kind': 'VIDEO',
          },
        }),
      ]);
    final done = await _repo(resumed).uploadMedia(PendingMedia(
      path: file.path,
      kind: MediaKind.video,
    ));

    expect(done.url, 'https://cdn.invalid/post-media/clip.mp4');
    expect(resumed.seen, hasLength(2));
    expect(resumed.seen.last, contains('@$piece/$total'));
    // Both attempts named the upload with the same id, so the resume asked
    // about the same upload the first attempt had been feeding.
    expect(_pathOf(resumed.seen.first), _pathOf(dropped.seen.first));
    expect(resumed.bodies.last, hasLength(total - piece));
  });

  test('a photo still goes up in one request, as it always did', () async {
    final file = await _clip(8);
    addTearDown(() => file.parent.delete(recursive: true));
    final adapter = _CannedChunks()
      ..script.add(_Answer.json({
        'url': 'https://cdn.invalid/post-media/photo.jpg',
        'kind': 'IMAGE',
      }));

    final done = await _repo(adapter).uploadMedia(PendingMedia(
      path: file.path,
      kind: MediaKind.image,
    ));

    expect(done.url, 'https://cdn.invalid/post-media/photo.jpg');
    expect(adapter.seen, hasLength(1));
    expect(adapter.seen.single, 'POST /media');
  });
}
