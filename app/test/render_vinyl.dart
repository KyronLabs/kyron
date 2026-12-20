import 'package:kyron_app/widgets/vinyl_preview.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_design_system/kyron_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:visibility_detector/visibility_detector.dart';

/// Not a test -- a tool, like render_community.dart:
///
///     flutter test test/render_music_picker.dart --dart-define=KYRON_MUSIC_PREVIEW=true --dart-define=shots=/tmp/shots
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

    var ready = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('so.kyron.app/vinyl'), (call) async {
      if (call.method == 'state') return [306000, ready, ready, false];
      return null;
    });
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      SharedPreferences.setMockInitialValues({
        'music.demo': <String>['4', '2', '1']
      });
      await tester.pumpWidget(RepaintBoundary(
          key: root,
          child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? KyronTheme.darkTheme : KyronTheme.lightTheme,
              home: Scaffold(
                  body: Builder(
                      builder: (context) => TextButton(
                          onPressed: () => chooseMusic(context),
                          child: const Text('Open')))))));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await shoot('Kyron-picker-$mode');
      ready = false;
      await tester.tap(find.byTooltip('Preview').first);
      await tester.pump();
      await shoot('Kyron-loading-$mode');
      ready = true;
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await shoot('Kyron-playing-$mode');
      await tester.tap(find.text('Recently used'));
      await tester.pumpAndSettle();
      await shoot('Kyron-recent-$mode');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
