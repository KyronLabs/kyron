import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/providers/api_client_provider.dart';
import 'package:kyron_app/providers/composer_provider.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/screens/composer_screen.dart';
import 'package:kyron_design_system/kyron_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kyron_app/models/feed_post.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:kyron_app/providers/feed_provider.dart';
import 'package:kyron_app/widgets/post_card.dart';
import 'support/fake_drafts.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Not a test -- a tool, like render_community.dart:
///
///     flutter test test/render_vinyl.dart --dart-define=KYRON_MUSIC_PREVIEW=true --dart-define=shots=/tmp/shots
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
      }
    });
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    var running = false;
    var cursor = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('so.kyron.app/vinyl'),
      (call) async {
        if (call.method == 'play') running = call.arguments == 1;
        if (call.method == 'close') running = false;
        if (call.method == 'state') return [cursor, running, true, false];
        return null;
      },
    );
    final api = ApiClient()..dio.interceptors.clear();
    const root = ValueKey('composer-preview');
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);

    Future<void> shoot(String name, {int ms = 400}) async {
      await tester.pump(Duration(milliseconds: ms));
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

    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      {
        await tester.pumpWidget(
          RepaintBoundary(
            key: root,
            child: ProviderScope(
              overrides: [
                draftServiceProvider.overrideWithValue(FakeDrafts()),
                apiClientProvider.overrideWithValue(api),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark ? KyronTheme.darkTheme : KyronTheme.lightTheme,
                home: const ComposerScreen(),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.enterText(
            find.byType(TextField).first, 'This one feels like home.');
        await tester.tap(find.byTooltip('Add music'));
        await tester.pumpAndSettle();
        await shoot('picker-$mode');
        await tester.tap(find.text('Last bus to Osu'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Show lyrics'));
        await tester.pump();
        await tester.tap(find.byTooltip('Play'));
        await tester.pump(const Duration(milliseconds: 120));
        await tester.pump(const Duration(milliseconds: 320));
        await shoot('vinyl-$mode');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        final post = FeedPost(
          id: 'sample',
          content: 'This one feels like home.',
          author: const FeedAuthor(id: 'demo', name: 'Ama', username: 'ama'),
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          music: const MusicClip(0, lyrics: true),
        );
        await tester.pumpWidget(
          RepaintBoundary(
            key: root,
            child: ProviderScope(
              overrides: [
                apiClientProvider.overrideWithValue(api),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark ? KyronTheme.darkTheme : KyronTheme.lightTheme,
                home: Scaffold(
                  body: SafeArea(
                    child: ListView(
                      children: [
                        PostCard(post: post, source: PostListSource.recent),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        cursor = 110400;
        if (!dark && const bool.fromEnvironment('motion')) {
          final travel = <double>[];
          for (var i = 0; i < 130; i++) {
            if (i == 6 || i == 78) await tester.tap(find.byTooltip('Play'));
            if (i == 54 || i == 108) await tester.tap(find.byTooltip('Pause'));
            if (running) cursor += 960;
            await shoot('frame-${i.toString().padLeft(3, '0')}', ms: 40);
            final slide = tester.widget<Transform>(
              find.byKey(const ValueKey('vinyl-travel')),
            );
            travel.add(slide.transform.getTranslation().x);
          }
          expect(travel[11] - travel[4], greaterThan(53));
          expect(travel[11] - travel[13], greaterThan(5));
          expect(travel[18], closeTo(travel[11], .1));
          expect(travel[70], closeTo(travel[4], .1));
          expect(travel[95], closeTo(travel[18], .1));
        }
        await tester.tap(find.byTooltip('Play').first);
        await tester.pump(const Duration(milliseconds: 120));
        await tester.pump(const Duration(milliseconds: 320));
        await shoot('feed-$mode');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    }
  });
}
