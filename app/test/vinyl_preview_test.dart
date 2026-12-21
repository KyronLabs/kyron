import 'package:shared_preferences/shared_preferences.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/widgets/vinyl_preview.dart';

void main() {
  test('single bundled clip round trip and bounds', () {
    expect(MusicClip.read('v2:4:12:1')?.toJson(), 'v2:4:12:1');
    expect(MusicClip.read('v2:4:13:0'), isNull);
    for (final value in ['v1:0:15:1', 'v1:1:0:0', 'v2:2:175:0', 'v2:3:95:0']) {
      expect(MusicClip.read(value)?.toJson(), value);
    }
    for (final value in [
      'v1:1:0:1',
      'v1:0:16:0',
      'x',
      'v2:3:96:0',
      'v2:2:176:0',
      'v2:3:0:1',
      'v1:2:0:0'
    ]) {
      expect(MusicClip.read(value), isNull);
    }
  });
  test('Commons clips round trip without lyrics', () {
    const clip =
        MusicClip(91000001, offset: 15, provider: MusicProvider.commons);
    expect(clip.toJson(), 'v4:91000001:15');
    expect(clip.remote, isTrue);
    expect(MusicClip.read('v4:91000001:15')?.toJson(), clip.toJson());
    expect(MusicClip.read('v4:91000001:15')?.lyrics, isFalse);
    for (final value in [
      'v4:91000001:31',
      'v4:91000001:0:0',
      'v4:0:0',
      'v4:91000001',
    ]) {
      expect(MusicClip.read(value), isNull);
    }
  });
  test('timing follows absolute recording time and handles missing lyrics', () {
    final song = PreviewSong.songs.first;
    expect(song.lineAt(-1), isNull);
    expect(song.lineAt(4), song.lines.first);
    expect(song.lineAt(5), song.lines[1]);
    expect(song.lineAt(44), song.lines.last);
    expect(song.lineAt(45), isNull);
    expect(PreviewSong.songs.last.lineAt(0), isNull);
  });

  testWidgets('only timed tracks have a badge and search filters results',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    PreviewSong? picked;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          picked = await chooseMusic(context);
        },
        child: const Text('Open'),
      ),
    ))));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('LYRICS'), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'SEA');
    await tester.pumpAndSettle();
    expect(find.text('LYRICS'), findsNothing);
    await tester.tap(find.text('Sea glass'));
    await tester.pumpAndSettle();
    expect(picked, PreviewSong.songs[1]);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    await tester.tap(find.text('Recently used'));
    await tester.pumpAndSettle();
    expect(find.text('Sea glass'), findsOneWidget);
    expect(find.text('Last bus to Osu'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(picked, isNull);
  });
}
