import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'note_text.dart';

/// Paint behind the real glyph layout, preserving native selection, wrapping,
/// composing text and accessibility. A style boundary need not end a stroke.
class NoteMarker extends SingleChildRenderObjectWidget {
  final List<TextSelection> ranges;
  final bool editing;

  const NoteMarker._(this.ranges, this.editing, Widget child)
      : super(child: child);

  static Widget wrap(Widget child, List<NoteRun> runs, int defaults, int length,
      {bool editing = false}) {
    final ranges = <TextSelection>[];
    if (defaults & 16 != 0) {
      ranges.add(TextSelection(baseOffset: 0, extentOffset: length));
    } else {
      for (final run in runs) {
        if (run.start >= length) break;
        if (run.bits & 16 == 0) continue;
        final start = ranges.isNotEmpty && ranges.last.end == run.start
            ? ranges.removeLast().start
            : run.start;
        ranges.add(TextSelection(
            baseOffset: start, extentOffset: math.min(length, run.end)));
      }
    }
    if (ranges.isEmpty && !editing) return child;
    return NoteMarker._(ranges, editing, child);
  }

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _MarkerBox(ranges, editing);

  @override
  void updateRenderObject(
      BuildContext context, covariant _MarkerBox renderObject) {
    renderObject
      ..ranges = ranges
      ..editing = editing
      ..markNeedsPaint();
  }
}

class _MarkerBox extends RenderProxyBox {
  _MarkerBox(this.ranges, this.editing);
  List<TextSelection> ranges;
  bool editing;
  ViewportOffset? _scroll;

  RenderBox? _layout(RenderObject node) {
    if (editing && node is RenderEditable) return node;
    if (!editing && node is RenderParagraph) return node;
    RenderBox? result;
    node.visitChildren((c) {
      result ??= _layout(c);
    });
    return result;
  }

  void _listen(ViewportOffset? offset) {
    if (_scroll == offset) return;
    _scroll?.removeListener(markNeedsPaint);
    _scroll = offset;
    _scroll?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _listen(null);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final layout = ranges.isEmpty ? null : _layout(child!);
    _listen(layout is RenderEditable ? layout.offset : null);
    if (layout != null) {
      final origin = offset + layout.localToGlobal(Offset.zero, ancestor: this);
      final canvas = context.canvas;
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.clipRect((Offset.zero & layout.size).inflate(3));
      final ink = Paint()..color = const Color(0xfffbdc21);
      for (final range in ranges) {
        final boxes = layout is RenderEditable
            ? layout.getBoxesForSelection(range)
            : (layout as RenderParagraph).getBoxesForSelection(range);
        Rect? line;
        for (final box in boxes) {
          final rect = box.toRect();
          if (rect.isEmpty) continue;
          if (line != null &&
              (!line.overlaps(rect.inflate(.5)) ||
                  (rect.center.dy - line.center.dy).abs() >
                      line.height * .45)) {
            _stroke(canvas, line, ink);
            line = null;
          }
          line = line?.expandToInclude(rect) ?? rect;
        }
        if (line != null) _stroke(canvas, line, ink);
      }
      canvas.restore();
    }
    super.paint(context, offset);
  }

  void _stroke(Canvas canvas, Rect rect, Paint ink) {
    if (!rect.overlaps((Offset.zero & size).inflate(4))) return;
    final h = rect.height;
    final slant = math.min(h * .23, rect.width * .45);
    final radius = Radius.circular(math.min(4.0, h * .19));
    canvas.save();
    canvas.translate(rect.left - 2 + slant / 2, rect.top);
    canvas.skew(-slant / h, 0);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, rect.width + 4, h), radius),
        ink);
    canvas.restore();
  }
}
