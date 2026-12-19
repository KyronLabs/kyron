import 'package:flutter/widgets.dart';

/// Times are absolute recording milliseconds. Character ranges are UTF-16
/// selections for NoteMarker, never inferred from average word lengths.
enum LyricSync { none, plain, line, phrase, word, syllable, character }

typedef LyricSpan = ({int from, int until, int start, int end});
typedef LyricCue = ({int from, int until, String text, List<LyricSpan> spans});
typedef LyricFrame = ({String text, int start, int end});

@immutable
class LyricTimeline {
  final LyricSync mode;
  final List<LyricCue> cues;
  LyricTimeline._(this.mode, this.cues);

  factory LyricTimeline(LyricSync mode, List<LyricCue> entries) {
    if (mode == LyricSync.none && entries.isNotEmpty)
      throw const FormatException('Unexpected lyrics');
    if (mode == LyricSync.plain && entries.length != 1)
      throw const FormatException('Use one untimed excerpt');
    var last = 0;
    final safe = <LyricCue>[];
    for (final cue in entries) {
      if (cue.from < last || cue.until <= cue.from || cue.text.trim().isEmpty)
        throw const FormatException('Invalid cue');
      last = cue.until;
      var edge = cue.from;
      final boundaries = <int>{0};
      var count = 0;
      for (final char in cue.text.characters) {
        count += char.length;
        boundaries.add(count);
      }
      for (final span in cue.spans) {
        if (mode == LyricSync.line ||
            mode == LyricSync.plain ||
            span.from < edge ||
            span.until <= span.from ||
            span.until > cue.until ||
            span.start >= span.end ||
            !boundaries.contains(span.start) ||
            !boundaries.contains(span.end))
          throw const FormatException('Invalid sync span');
        edge = span.until;
      }
      safe.add((
        from: cue.from,
        until: cue.until,
        text: cue.text,
        spans: List<LyricSpan>.unmodifiable(cue.spans)
      ));
    }
    return LyricTimeline._(mode, List<LyricCue>.unmodifiable(safe));
  }

  /// Resolve independently on each query so a seek or reverse scratch
  /// immediately finds the right line, including silent gaps.
  LyricFrame at(int ms) {
    const empty = (text: '', start: 0, end: 0);
    var low = 0, high = cues.length;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (cues[mid].from <= ms) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    if (low == 0) return empty;
    final line = cues[low - 1];
    if (ms >= line.until) return empty;
    for (final span in line.spans) {
      if (ms < span.from) break;
      if (ms < span.until)
        return (text: line.text, start: span.start, end: span.end);
    }
    return (text: line.text, start: 0, end: 0);
  }

  /// Standard LRC lines, repeated timestamps, global millisecond offsets
  /// and Enhanced LRC inline tags. Untagged lines never get invented timings.
  factory LyricTimeline.lrc(String source, int durationMs,
      {LyricSync precision = LyricSync.word}) {
    if (durationMs <= 0 || source.length > 256000)
      throw const FormatException('Invalid source');
    final offset = int.parse(
        RegExp(r'\[offset:([+-]?\d+)\]', caseSensitive: false)
                .firstMatch(source)
                ?.group(1) ??
            '0');
    final row = RegExp(r'\[(\d+):([0-5]\d)(?:\.(\d{1,3}))?\]');
    final tag = RegExp(r'<(\d+):([0-5]\d)(?:\.(\d{1,3}))?>');
    int ms(RegExpMatch m) =>
        int.parse(m[1]!) * 60000 +
        int.parse(m[2]!) * 1000 +
        int.parse((m[3] ?? '').padRight(3, '0')) +
        offset;
    final rows = <(int, String, int)>[];
    for (final raw in source.split('\n')) {
      final stamps = row.allMatches(raw).toList();
      if (stamps.isEmpty) continue;
      final body = raw.substring(stamps.last.end).trim();
      for (final stamp in stamps) {
        rows.add((ms(stamp), body, ms(stamp) - ms(stamps.first)));
      }
    }
    if (rows.isEmpty) throw const FormatException('Missing LRC timestamps');
    rows.sort((a, b) => a.$1.compareTo(b.$1));
    final entries = <LyricCue>[];
    var fine = false;
    for (var i = 0; i < rows.length; i++) {
      final (start, body, shift) = rows[i];
      final end = i + 1 < rows.length ? rows[i + 1].$1 : durationMs;
      if (start >= durationMs) break;
      if (body.isEmpty || end <= 0) continue;
      final from = start < 0 ? 0 : start;
      final until = end > durationMs ? durationMs : end;
      final spans = <LyricSpan>[];
      final tags = tag.allMatches(body).toList();
      final line = StringBuffer(
          body.substring(0, tags.isEmpty ? body.length : tags.first.start));
      for (var j = 0; j < tags.length; j++) {
        final next = j + 1 < tags.length ? tags[j + 1] : null;
        final part = body.substring(tags[j].end, next?.start);
        final at = ms(tags[j]) + shift;
        final stop = next == null ? until : ms(next) + shift;
        if (part.trim().isNotEmpty && stop > 0 && at < until) {
          spans.add((
            from: at < 0 ? 0 : at,
            until: stop > until ? until : stop,
            start: line.length + part.length - part.trimLeft().length,
            end: line.length + part.trimRight().length
          ));
          fine = true;
        }
        line.write(part);
      }
      if (line.isNotEmpty)
        entries.add(
            (from: from, until: until, text: line.toString(), spans: spans));
    }
    return LyricTimeline(fine ? precision : LyricSync.line, entries);
  }

  factory LyricTimeline.words(
      List<String> lines, List<int> boundaries, List<List<int>> starts,
      {LyricSync mode = LyricSync.word, int? tailMs}) {
    if (lines.length != starts.length || boundaries.length != lines.length + 1)
      throw const FormatException('Mismatched cues');
    final entries = <LyricCue>[];
    for (var i = 0; i < lines.length; i++) {
      final words = RegExp(r'\S+').allMatches(lines[i]).toList();
      final times = starts[i];
      if (times.length != words.length)
        throw const FormatException('Mismatched tokens');
      entries.add((
        from: boundaries[i],
        until: boundaries[i + 1],
        text: lines[i],
        spans: [
          for (var j = 0; j < words.length; j++)
            (
              from: times[j],
              until: j + 1 < times.length
                  ? times[j + 1]
                  : tailMs == null
                      ? boundaries[i + 1]
                      : (times[j] + tailMs)
                          .clamp(times[j], boundaries[i + 1])
                          .toInt(),
              start: words[j].start,
              end: words[j].end
            )
        ]
      ));
    }
    return LyricTimeline(mode, entries);
  }
}
