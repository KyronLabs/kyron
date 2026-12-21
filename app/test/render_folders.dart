import 'support/signed_in_as.dart';
import 'package:dio/dio.dart';
import 'package:kyron_app/screens/post_collection_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/providers/api_client_provider.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_design_system/kyron_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

const out = String.fromEnvironment('shots', defaultValue: '/tmp/kyron-shots');

void main() {
  testWidgets('render', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Directory(out).createSync(recursive: true);
    await tester.runAsync(() async {
      final manifest = await rootBundle.loadString('FontManifest.json');
      for (final entry in jsonDecode(manifest) as List) {
        final loader = FontLoader(entry['family'] as String);
        for (final font in entry['fonts']) {
          loader.addFont(rootBundle.load(font['asset'] as String));
        }
        await loader.load();
        // Flutter tests replace unknown platform faces with square glyphs.
        // Preview the bundled fallback on runners without Times New Roman.
        if (entry['family'] == 'LiberationSerif') {
          final fallback = FontLoader('Times New Roman');
          for (final font in entry['fonts']) {
            fallback.addFont(rootBundle.load(font['asset'] as String));
          }
          await fallback.load();
        }
      }
    });
    final api = ApiClient()..dio.interceptors.clear();
    const root = ValueKey('composer-preview');
    debugDisableShadows = false;
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.padding = const FakeViewPadding(top: 94, bottom: 68);

    Future<void> shoot(String name) async {
      await tester.pump(const Duration(milliseconds: 400));
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(root),
      );
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        return data!.buffer.asUint8List();
      });
      File('$out/$name.png').writeAsBytesSync(bytes!);
    }

    final folders = [
      {
        'id': 'one',
        'name': 'random',
        '_count': {'saves': 12}
      },
      {
        'id': 'two',
        'name': 'Fang Yuan',
        '_count': {'saves': 7}
      },
    ];
    String? current;
    final requests = <String>[];
    api.dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
      requests.add('${o.method} ${o.path}');
      if (o.method == 'PUT') current = o.path.split('/').last;
      final data = switch (o.path) {
        '/feed/folders' => folders,
        '/feed/saved' => {
            'items': [
              {
                'id': 'post',
                'author': {'id': 'a', 'name': 'Nana Ama', 'username': 'nana'},
                'content':
                    'What’s a book you wish you could read again for the first time?',
                'savedByViewer': true,
                'likes': 32,
                'comments': 8
              },
              {
                'id': 'book',
                'author': {'id': 'b', 'name': 'Israel', 'username': 'weaver'},
                'content':
                    'Just finished the last chapter. I finally understand why everyone kept telling me to stick with it.',
                'savedByViewer': true,
                'likes': 14,
                'comments': 3
              }
            ]
          },
        '/feed/posts/post/folder' => {'folderId': current},
        _ => {'items': []},
      };
      h.resolve(
          Response<dynamic>(data: data, requestOptions: o, statusCode: 200));
    }));
    await tester.pumpWidget(RepaintBoundary(
        key: root,
        child: ProviderScope(
            overrides: [signedInAs(), apiClientProvider.overrideWithValue(api)],
            child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: const bool.fromEnvironment('dark')
                    ? KyronTheme.darkTheme
                    : KyronTheme.lightTheme,
                home: const PostCollectionScreen.saved()))));
    await tester.pumpAndSettle();
    await shoot('posts');
    await tester.longPress(find.byIcon(Iconsax.archive_tick).first);
    await tester.pumpAndSettle();
    await shoot('picker');
    await tester.tap(find.text('Fang Yuan'));
    await tester.pumpAndSettle();
    expect(current, 'two');
    expect(requests.where((r) => r.startsWith('DELETE')), isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('Folders'));
    await tester.pumpAndSettle();
    await shoot('folders');
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Reading list');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Create'))
            .onPressed,
        isNotNull);
    await shoot('create');
    debugDisableShadows = true;
  });
}
