import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_app/models/feed_post.dart';
import 'package:kyron_app/providers/api_client_provider.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/widgets/post_actions_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('holding Save files a post without firing the tap',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final api = ApiClient()..dio.interceptors.clear();
    var taps = 0;
    final writes = <String>[];
    api.dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      if (options.method != 'GET') writes.add(options.path);
      handler.resolve(Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
        data: options.path == '/feed/folders'
            ? [
                {'id': 'a', 'name': 'Reading'}
              ]
            : <String, dynamic>{'folderId': null},
      ));
    }));
    await tester.pumpWidget(ProviderScope(
      overrides: [apiClientProvider.overrideWithValue(api)],
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: PostActionsRow(
              post: FeedPost.fromJson({'id': 'p'}),
              onReply: () {},
              onLike: () {},
              onRepost: () {},
              onSave: () => taps++,
              onShare: () {},
            ),
          ),
        ),
      ),
    ));
    final save = find.byIcon(Iconsax.archive_add_copy);
    await tester.longPress(save);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Reading'), findsNothing);
    expect(writes, isEmpty);
    await tester.longPress(save);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reading'));
    await tester.pumpAndSettle();
    expect(writes, ['/feed/posts/p/folder/a']);
    expect(taps, 0);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
