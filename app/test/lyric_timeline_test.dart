import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/lyric_timeline.dart';
import 'package:kyron_app/widgets/vinyl_preview.dart';

void main() {
  test('vinyl verse follows the trimmed start and reverse scratches', () {
    final t = LyricTimeline.lrc(
      '[00:28.00]<00:28.00>As <00:29.00>we <00:30.00>roll <00:31.00>past\n'
      '[00:32.00]<00:32.00>One <00:33.00>more <00:34.00>stop',
      60000,
    );
    String word(int samples) {
      final frame = t.at(30000 + samples ~/ 24);
      return frame.text.substring(frame.start, frame.end);
    }

    expect(word(0), 'roll');
    expect(word(24000), 'past');
    expect(word(48000), 'One');
    expect(word(23999), 'roll');
  });

  test(
      'actual vocal track handles silent sections, clip offsets and reverse travel',
      () {
    final t = PreviewSong.songs[4].timing!;
    expect(t.at(900).text, isEmpty);
    final frame = t.at(12000 + 400);
    expect(frame.text.substring(frame.start, frame.end), 'acquaintance');
    expect(t.at(1560).start, 7);
    expect(t.at(39700).text, isEmpty);
    expect(t.at(41999).text, isEmpty);
  });
  test('repeated LRC lines and silent break', () {
    final t = LyricTimeline.lrc(
        '[offset:+100]\n[00:01.00][00:03.0]Go\n[00:02.0]', 4000);
    expect(t.mode, LyricSync.line);
    expect(t.at(1099).text, isEmpty);
    expect(t.at(1100).text, 'Go');
    expect(t.at(2100).text, isEmpty);
    expect(t.at(3100).text, 'Go');
  });
  test('timed spans work with phrases, words, syllables and characters', () {
    for (final mode in [
      LyricSync.phrase,
      LyricSync.word,
      LyricSync.syllable,
      LyricSync.character
    ]) {
      final t = LyricTimeline.lrc(
          '[00:00]<00:00.10>星<00:00.400>空<00:01.00>', 1500,
          precision: mode);
      expect(t.mode, mode);
      expect(t.at(400).start, 1);
      expect(t.at(399).start, 0);
      expect(t.at(1000).end, 0);
    }
  });
  test('plain lyrics remain static and invalid Unicode cuts fail closed', () {
    final t = LyricTimeline(LyricSync.plain,
        [(from: 0, until: 1000, text: 'Static', spans: <LyricSpan>[])]);
    expect(t.at(800).end, 0);
    expect(() => LyricTimeline.lrc('[00:00]<00:00>e<00:01>\u0301', 2000),
        throwsFormatException);
    expect(
        () => LyricTimeline.lrc('No timestamps', 2000), throwsFormatException);
  });
}
