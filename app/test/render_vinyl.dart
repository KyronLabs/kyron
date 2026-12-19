import 'package:kyron_app/widgets/kyron_progress_bar.dart';
import 'package:kyron_app/widgets/vinyl_preview.dart';
import 'dart:math' as math;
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

import 'package:kyron_app/models/feed_post.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:kyron_app/providers/feed_provider.dart';
import 'package:kyron_app/widgets/post_card.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Not a test -- a tool, like render_community.dart:
///
///     flutter test test/render_vinyl.dart --dart-define=KYRON_MUSIC_PREVIEW=true --dart-define=shots=/tmp/shots
const out = String.fromEnvironment('shots', defaultValue: '/tmp/kyron-shots');

class _LongSong extends PreviewSong {
  const _LongSong()
      : super(3, 'Monkeys Spinning Monkeys (Extended Instrumental Edition)',
            const Color(0xff51396b), const []);
  @override
  String get artist => 'Kevin MacLeod and the Midnight Orchestra';
}

class _LongPreview extends VinylPreview {
  const _LongPreview() : super(clip: const MusicClip(3));
  @override
  PreviewSong get song => const _LongSong();
}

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
    var impacts = 0;
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate' &&
          call.arguments == 'HapticFeedbackType.mediumImpact') impacts++;
      return null;
    });
    var running = false;
    var cursor = 0;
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

    final trace = <String>[];
    var frame = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('so.kyron.app/vinyl'), (call) async {
      if (call.method == 'jump') cursor = call.arguments as int;
      if (call.method == 'play') running = call.arguments == 1;
      if (call.method == 'close') running = false;
      if (call.method == 'scratch') {
        cursor = (call.arguments as List).first as int;
      }
      if (call.method == 'state') return [cursor, running, true, false];
      trace.add('$frame ${call.method} ${call.arguments}');
      return null;
    });
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      tester.view.physicalSize = const Size(390, 620);
      Widget feed() => RepaintBoundary(
          key: root,
          child: ProviderScope(
              overrides: [apiClientProvider.overrideWithValue(api)],
              child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: dark ? KyronTheme.darkTheme : KyronTheme.lightTheme,
                  home: Scaffold(
                      body: SafeArea(
                          child: ListView(children: [
                    for (var i = 0; i < 9; i++)
                      PostCard(
                          post: FeedPost(
                              id: 'post-$i',
                              content: [
                                'This one feels like home.',
                                'For the walk back.',
                                'Still on repeat.'
                              ][i % 3],
                              author: FeedAuthor(
                                  id: 'user-$i',
                                  name: ['Ama', 'Kofi', 'Esi'][i % 3],
                                  username: ['ama', 'kofi', 'esi'][i % 3]),
                              createdAt: DateTime.now()
                                  .subtract(Duration(minutes: 5 + i)),
                              music: MusicClip([4, 3, 1][i % 3],
                                  lyrics: i % 3 == 0)),
                          source: PostListSource.recent)
                  ]))))));
      final before = impacts;
      await tester.pumpWidget(feed());
      await tester.pump(const Duration(milliseconds: 350));
      await shoot('paused-$mode');
      final cover = find.byKey(const ValueKey('music-cover')).first;
      if (!dark && const bool.fromEnvironment('singing')) {
        cursor = 0;
        await tester.tap(cover);
        for (var i = 0; i < 300; i++) {
          cursor = i * 1200;
          await shoot('voice-${i.toString().padLeft(3, "0")}', ms: 50);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        return;
      }
      if (!dark) {
        TestGesture? gesture;
        TestGesture? scroll;
        var dragging = false;
        Offset center = Offset.zero;
        for (frame = 0; frame < 195; frame++) {
          final time = Duration(milliseconds: frame * 40);
          if (frame == 5 || frame == 85 || frame == 105)
            await tester.tap(cover);
          if (frame == 38) {
            final bar = tester.getRect(find.byType(KyronProgressBar).first);
            await tester.tapAt(bar.centerLeft + Offset(bar.width * .32, 0));
          }
          if (frame == 41) {
            final disc = find.byKey(const ValueKey('music-disc')).first;
            center = tester.getCenter(disc);
            gesture = await tester.startGesture(center + const Offset(36, -35));
            dragging = true;
          }
          if (frame >= 42 && frame < 73) {
            final t = (frame <= 57 ? frame - 42 : 72 - frame) * .32;
            await gesture!.moveTo(
                center +
                    Offset(
                        14 + 52 * math.cos(t + 1.6), -48 * math.sin(t + 1.6)),
                timeStamp: time);
          }
          if (frame == 73) {
            await gesture!.up(timeStamp: time);
            dragging = false;
          }
          if (frame == 134)
            scroll = await tester.startGesture(const Offset(280, 520));
          if (frame > 134 && frame <= 179)
            await scroll!.moveBy(const Offset(0, -9), timeStamp: time);
          if (frame == 180) await scroll!.up(timeStamp: time);
          if (running && !dragging) cursor += 960;
          await shoot('frame-${frame.toString().padLeft(3, "0")}', ms: 40);
          if (frame == 34) await shoot('lyrics-light', ms: 0);
          if (frame == 37) await shoot('extended-light', ms: 0);
          if (frame == 102) await shoot('retracted-light', ms: 0);
        }
        expect(impacts - before, 3);
        File('$out/trace.txt').writeAsStringSync(trace.join('\n'));
        expect(
            trace.where((e) => e.contains('scratch')).length, greaterThan(20));
      } else {
        cursor = 0;
        await tester.tap(cover);
        for (int i = 0; i < 17; i++) {
          cursor += 960;
          await tester.pump(const Duration(milliseconds: 40));
        }
        await shoot('lyrics-dark', ms: 0);
        tester.view.physicalSize = const Size(320, 620);
        await shoot('narrow', ms: 80);
        final second = find.byKey(const ValueKey('music-cover')).at(1);
        await tester.tap(second);
        for (int i = 0; i < 14; i++) {
          await tester.pump(const Duration(milliseconds: 40));
        }
        expect(find.byTooltip('Pause'), findsOneWidget);
        await shoot('instrumental', ms: 0);
      }
      await tester.pumpWidget(RepaintBoundary(
          key: root,
          child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? KyronTheme.darkTheme : KyronTheme.lightTheme,
              home: const Scaffold(
                  body: SafeArea(
                      child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: _LongPreview()))))));
      await shoot('long-$mode');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
    SharedPreferences.setMockInitialValues({'pref_video_muted': false});
    final count = impacts;
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: Scaffold(
                body: ListView(children: const [
      VinylPreview(clip: MusicClip(0), autoplay: true),
      SizedBox(height: 700),
    ])))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(running, isFalse);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 80));
    expect(running, isTrue);
    expect(impacts, count);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(running, isFalse);
    expect(impacts, count + 1);
    await tester.drag(find.byType(ListView), const Offset(0, -40));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    expect(running, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
