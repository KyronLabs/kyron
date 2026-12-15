import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/post_note.dart';
import 'package:kyron_app/models/conversation.dart';
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/screens/thread_screen.dart' show OnceLabel;
import 'package:kyron_app/widgets/post_note_card.dart';
import 'package:kyron_app/widgets/view_once.dart';
import 'package:kyron_app/providers/api_client_provider.dart';
import 'package:kyron_app/providers/composer_provider.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/screens/composer_screen.dart';
import 'package:kyron_design_system/kyron_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_drafts.dart';

/// Not a test -- a tool, like render_community.dart:
///
///     flutter test test/render_composer.dart --dart-define=shots=/tmp/shots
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
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);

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

    await tester.pumpWidget(RepaintBoundary(
        key: root,
        child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: KyronTheme.lightTheme,
            home: const Scaffold(
                body: Center(
                    child: SizedBox(
                        width: 258,
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              OnceGhostTile(
                                  seed: 'm1',
                                  label: OnceLabel(
                                      once: ViewOnce(kind: MediaKind.image),
                                      mine: false,
                                      group: false,
                                      ink: Colors.white)),
                              SizedBox(height: 16),
                              ClipRRect(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(20)),
                                  child: OpenedOnceBlur(
                                      seed: 'm1',
                                      tones: [
                                        Color(0xff5090b0),
                                        Color(0xffd0b090),
                                        Color(0xff90b0d0),
                                        Color(0xff103050),
                                        Color(0xffb07050),
                                        Color(0xff305030)
                                      ],
                                      child: OnceLabel(
                                          once: ViewOnce(
                                              kind: MediaKind.image,
                                              opened: true),
                                          mine: false,
                                          group: false,
                                          ink: Colors.white))),
                            ])))))));
    await shoot('blur');
    await tester.pumpWidget(const SizedBox.shrink());

    for (final paper in PostNote.papers) {
      final note = PostNote(
        title: 'The day we went live',
        body:
            'I borrowed a second phone, opened the Play Store and searched for Kyron.\n\nThere it was. For a minute I just sat there looking at that little icon.\n\nFour years of work, right there on the screen.',
        paper: paper,
        format: [
          0,
          if (paper == 'cream') ...[0, 20, 128],
          if (paper == 'lemon') ...[0, 20, 96],
          174,
          186,
          1,
          199,
          209,
          4,
          235,
          248,
          16,
          309,
          327,
          2,
        ],
      );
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
              theme: paper == 'pine'
                  ? KyronTheme.darkTheme
                  : KyronTheme.lightTheme,
              home: const ComposerScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final scope = ProviderScope.containerOf(
          tester.element(find.byType(ComposerScreen)),
          listen: false);
      scope.read(composerProvider.notifier).setNote(note);
      await tester.pumpAndSettle();
      await shoot('note-$paper-card');
      await tester.tap(find.byType(PostNoteCard));
      await tester.pumpAndSettle();
      await shoot('note-$paper-editor');
      if (paper == 'cream' || paper == 'pine' || paper == 'classic') {
        await tester
            .tap(find.byTooltip(paper == 'cream' ? 'Typeface' : 'Colours'));
        await tester.pumpAndSettle();
        await shoot('note-$paper-tools');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      if (paper == 'classic') {
        await tester.pumpWidget(RepaintBoundary(
            key: root,
            child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: KyronTheme.lightTheme,
                home: Scaffold(
                    body: SafeArea(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(children: [
                              const PostNoteCard(PostNote(
                                  body: 'Some moments stay with you.')),
                              PostNoteCard(note),
                            ])))))));
        await tester.pumpAndSettle();
        await shoot('published');
        await tester.tap(find.text('Read more'));
        await tester.pumpAndSettle();
        await shoot('reader');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
      await tester.pumpAndSettle();
    }
  });
}
