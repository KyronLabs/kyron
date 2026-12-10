import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/repositories/feed_repository.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/utils/media_basket.dart';

/// An upload that finishes when the test says so, and remembers what it was
/// handed.
class StubRepository extends FeedRepository {
  StubRepository() : super(ApiClient());

  final Completer<PendingMedia> gate = Completer<PendingMedia>();

  @override
  Future<PendingMedia> uploadMedia(PendingMedia pending) => gate.future;
}

void main() {
  test('the send waits for the uploads it names, at the send', () async {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.jpg')..writeAsStringSync('not a jpeg');

    final repo = StubRepository();
    final basket = MediaBasket(repo);

    final attaching = basket.attachFile(file.path, MediaKind.image);
    while (!basket.isUploading) {
      await Future<void>.delayed(Duration.zero);
    }

    var settled = false;
    final waiting = basket.waitUntilSettled().then((_) => settled = true);
    await Future<void>.delayed(Duration.zero);
    expect(settled, isFalse);

    repo.gate.complete(
      const PendingMedia(
        path: '/a.jpg',
        kind: MediaKind.image,
        url: 'https://example.invalid/a.jpg',
      ),
    );
    await attaching;
    await waiting;

    expect(settled, isTrue);
    expect(basket.isUploading, isFalse);
    expect(basket.ready.single.url, 'https://example.invalid/a.jpg');
  });

  test('an attachment that failed still lets the send move on', () async {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.jpg')..writeAsStringSync('not a jpeg');

    final repo = StubRepository();
    final basket = MediaBasket(repo);

    final attaching = basket.attachFile(file.path, MediaKind.image);
    while (!basket.isUploading) {
      await Future<void>.delayed(Duration.zero);
    }

    repo.gate.completeError(Exception('the network went away'));
    await attaching;
    await basket.waitUntilSettled();

    expect(basket.isUploading, isFalse);
    expect(basket.ready, isEmpty);
    expect(basket.items.single.error, isNotNull);
  });
}
