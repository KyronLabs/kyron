import 'package:flutter/material.dart';
import '../models/post_note.dart';

// UTF-16 coordinates match Flutter selections. Reserve 160 units for titles.
const bodyBase = 161;
const fontMask = 7 << 5;
const sizeMask = 7 << 8;
const inkMask = 7 << 11;
const noteFonts = [
  'Inter',
  'sans-serif',
  'Newsreader',
  'UnifrakturMaguntia',
  'Times New Roman'
];
const noteSizes = [14.0, 16.0, 18.0, 22.0, 28.0];
const inks = [
  Color(0xffee2162),
  Colors.white,
  Colors.black,
  Color(0xffff0000),
  Color(0xfffcdf2c),
  Color(0xfffeeedf),
  Color(0xff303c3c)
];
const paperColors = {
  'classic': Color(0xfff2f3f6),
  'graphite': Color(0xff5e6166),
  'pine': Color(0xff303c3c),
  'lemon': Color(0xfffcdf2c),
  'cream': Color(0xfffeeedf),
};

// Previously saved papers keep their own colours without adding swatches.
const _legacyPapers = {
  'sticky': Color(0xffdbe3d6),
  'stationery': Color(0xfff7f4eb),
  'aurora': Color(0xffdce5eb),
  'sunset': Color(0xffeedfd5),
  'midnight': Color(0xff22262c),
};

String solidPaper(String value) =>
    PostNote.supported.contains(value) ? value : 'classic';

Color paperColor(String key) =>
    _legacyPapers[key] ?? paperColors[key] ?? paperColors['classic']!;

bool darkPaper(String key) =>
    key == 'pine' || key == 'graphite' || key == 'midnight';

int defaultInk(String paper) => switch (solidPaper(paper)) {
      'classic' || 'lemon' => 3,
      'cream' => 4,
      'midnight' => 2,
      'sticky' || 'stationery' || 'aurora' || 'sunset' => 3,
      _ => 1,
    };

Color noteInk(String paper, int ink) {
  if (paper == 'classic' && ink == 0) return const Color(0xff201d32);
  if (ink == 0 && _legacyPapers.containsKey(paper)) {
    return darkPaper(paper) ? Colors.white : const Color(0xff202326);
  }
  return inks[(ink == 0 ? defaultInk(paper) : ink) - 1];
}

int mergeStyle(int base, int extra) {
  var result = base | (extra & 31);
  for (final mask in [fontMask, sizeMask, inkMask]) {
    if (extra & mask != 0) result = (result & ~mask) | (extra & mask);
  }
  return result;
}

TextStyle noteStyle(String paper, int bits, {bool title = false}) {
  final face = (bits & fontMask) >> 5;
  final size = (bits & sizeMask) >> 8;
  final ink = (bits & inkMask) >> 11;
  final highlighted = bits & 16 != 0;
  final color = highlighted ? Colors.black : noteInk(paper, ink);
  return TextStyle(
    fontFamily: noteFonts[face > 0 && face <= noteFonts.length ? face - 1 : 4],
    fontFamilyFallback:
        face == 0 || face == 5 ? const ['LiberationSerif', 'serif'] : null,
    fontSize: noteSizes[size > 0 && size <= 5 ? size - 1 : (title ? 3 : 1)],
    fontWeight: title || bits & 1 != 0 ? FontWeight.bold : FontWeight.normal,
    fontStyle: bits & 2 != 0 ? FontStyle.italic : FontStyle.normal,
    decoration: TextDecoration.combine([
      if (bits & 4 != 0) TextDecoration.underline,
      if (bits & 8 != 0) TextDecoration.lineThrough,
    ]),
    decorationColor: color,
    backgroundColor: highlighted ? const Color(0xffffea80) : null,
    color: color,
    height: 1.45,
  );
}

typedef NoteRun = ({int start, int end, int bits});
List<NoteRun> decodeRuns(List<int> data, int base, int length) {
  final runs = <NoteRun>[];
  for (int i = 1; i + 2 < data.length; i += 3) {
    final start = data[i] - base;
    final end = data[i + 1] - base;
    if (start < 0 ||
        end <= start ||
        end > length ||
        (runs.isNotEmpty && start < runs.last.end)) continue;
    runs.add((start: start, end: end, bits: data[i + 2]));
  }
  return runs;
}

TextSpan styledNote(String text, String paper, int defaults, List<NoteRun> runs,
    {bool title = false, TextRange? composing}) {
  final parts = <InlineSpan>[];
  void emit(int a, int b, int bits) {
    if (b <= a) return;
    final style = noteStyle(paper, mergeStyle(defaults, bits), title: title);
    final c = composing;
    if (c != null && c.start < b && c.end > a && c.isValid && !c.isCollapsed) {
      final left = c.start.clamp(a, b);
      final right = c.end.clamp(a, b);
      if (left > a)
        parts.add(TextSpan(text: text.substring(a, left), style: style));
      parts.add(TextSpan(
          text: text.substring(left, right),
          style: style.copyWith(decoration: TextDecoration.underline)));
      if (right < b)
        parts.add(TextSpan(text: text.substring(right, b), style: style));
    } else {
      parts.add(TextSpan(text: text.substring(a, b), style: style));
    }
  }

  int pos = 0;
  for (final r in runs) {
    if (r.start >= text.length) break;
    emit(pos, r.start, 0);
    pos = r.end.clamp(0, text.length);
    emit(r.start, pos, r.bits);
  }
  emit(pos, text.length, 0);
  return TextSpan(children: parts);
}

TextSpan displayNote(PostNote note,
    {bool title = false, bool preview = false}) {
  final source = title ? note.title : note.body;
  final text = preview ? String.fromCharCodes(source.runes.take(480)) : source;
  return styledNote(text, note.paper, note.format.firstOrNull ?? 0,
      decodeRuns(note.format, title ? 0 : bodyBase, source.length),
      title: title);
}

class NoteTextController extends TextEditingController {
  final bool heading;
  String paper;
  int defaults;
  List<NoteRun> runs;
  int? pending;
  NoteTextController(PostNote note, {this.heading = false})
      : paper = solidPaper(note.paper),
        defaults = note.format.firstOrNull ?? 0,
        runs = decodeRuns(note.format, heading ? 0 : bodyBase,
            heading ? note.title.length : note.body.length),
        super(text: heading ? note.title : note.body);

  Iterable<int> get encoded sync* {
    final offset = heading ? 0 : bodyBase;
    for (final r in runs) {
      yield r.start + offset;
      yield r.end + offset;
      yield r.bits;
    }
  }

  int at(int i) {
    for (final r in runs) {
      if (i < r.start) break;
      if (i < r.end) return r.bits;
    }
    return 0;
  }

  int get current =>
      pending ??
      at(!selection.isValid
          ? text.length - 1
          : selection.isCollapsed
              ? selection.start - 1
              : selection.start);

  // Rebuild only formatting boundaries, never one style per character.
  void _replace(int start, int end, int length, int bits) {
    final shift = length - (end - start);
    final result = <NoteRun>[];
    void add(int a, int b, int style) {
      if (b <= a || style == 0) return;
      if (result.isNotEmpty &&
          result.last.end == a &&
          result.last.bits == style) {
        a = result.removeLast().start;
      }
      result.add((start: a, end: b, bits: style));
    }

    for (final r in runs) {
      if (r.start >= start) break;
      add(r.start, r.end.clamp(0, start), r.bits);
    }
    add(start, start + length, bits);
    for (final r in runs) {
      if (r.end <= end) continue;
      add((r.start < end ? end : r.start) + shift, r.end + shift, r.bits);
    }
    runs = result;
  }

  void apply(int mask, int bits) {
    final s = selection;
    int update(int value) => (value & ~mask) | bits;
    if (!s.isValid || s.isCollapsed) {
      pending = update(current);
    } else {
      final points = <int>[
        s.start,
        for (final r in runs) ...[
          if (r.start > s.start && r.start < s.end) r.start,
          if (r.end > s.start && r.end < s.end) r.end,
        ],
        s.end
      ];
      final next = <NoteRun>[];
      void add(int start, int end, int value) {
        if (start >= end || value == 0) return;
        if (next.isNotEmpty &&
            next.last.end == start &&
            next.last.bits == value) {
          start = next.removeLast().start;
        }
        next.add((start: start, end: end, bits: value));
      }

      for (final r in runs) {
        if (r.start < s.start) add(r.start, r.end.clamp(0, s.start), r.bits);
      }
      int index = 0;
      for (int i = 0; i + 1 < points.length; i++) {
        final a = points[i];
        while (index < runs.length && runs[index].end <= a) {
          index++;
        }
        add(
            a,
            points[i + 1],
            update(index < runs.length && runs[index].start <= a
                ? runs[index].bits
                : 0));
      }
      for (final r in runs) {
        if (r.end > s.end)
          add(r.start < s.end ? s.end : r.start, r.end, r.bits);
      }
      runs = next;
    }
    notifyListeners();
  }

  @override
  set value(TextEditingValue next) {
    final old = super.value;
    if ((next.text != old.text || !old.composing.isCollapsed) &&
        next.composing.isCollapsed) {
      final trimmed = next.text.trimLeft();
      final removed = next.text.length - trimmed.length;
      if (removed > 0) {
        final selection = next.selection;
        next = next.copyWith(
          text: trimmed,
          selection: selection.isValid
              ? selection.copyWith(
                  baseOffset:
                      (selection.baseOffset - removed).clamp(0, trimmed.length),
                  extentOffset: (selection.extentOffset - removed)
                      .clamp(0, trimmed.length),
                )
              : selection,
          composing: TextRange.empty,
        );
      }
    }
    // The API and Flutter offsets both use UTF-16 code units.
    if (next.text.length > (heading ? 160 : 100000)) return;
    if (old.text != next.text) {
      final before = old.text;
      final after = next.text;
      var a = 0;
      var b = before.length;
      var c = after.length;
      var limit = old.selection.isValid ? old.selection.start : b;
      // Backspace can remove the first of two identically spelled runs.
      final caret = next.selection;
      if (c < b && caret.isValid && caret.isCollapsed && caret.start < limit) {
        limit = caret.start;
      }
      while (
          a < limit && a < c && before.codeUnitAt(a) == after.codeUnitAt(a)) {
        a++;
      }
      while (b > a &&
          c > a &&
          before.codeUnitAt(b - 1) == after.codeUnitAt(c - 1)) {
        b--;
        c--;
      }
      while (a < b && a < c && before.codeUnitAt(a) == after.codeUnitAt(a)) {
        a++;
      }
      bool low(String x, int i) =>
          i < x.length && (x.codeUnitAt(i) & 0xfc00) == 0xdc00;
      if (a > 0 && low(after, a)) a--;
      if (low(after, c) && b < before.length) {
        b++;
        c++;
      }
      final bits = pending ?? at(b > a ? a : a - 1);
      _replace(a, b, c - a, bits);
    } else if (next.selection != old.selection) {
      pending = null;
    }
    super.value = next;
  }

  @override
  TextSpan buildTextSpan(
          {required BuildContext context,
          TextStyle? style,
          required bool withComposing}) =>
      styledNote(text, paper, defaults, runs,
          title: heading, composing: withComposing ? value.composing : null);
}
