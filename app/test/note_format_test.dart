import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_app/models/post_note.dart';
import 'package:kyron_app/widgets/action_button.dart';
import 'package:kyron_app/widgets/note_text.dart';
import 'package:kyron_app/widgets/note_marker.dart';
import 'package:kyron_app/widgets/post_note_card.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

void main() {
  testWidgets('one marker stroke crosses bold and wraps naturally',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: SizedBox(
                width: 210,
                child: PostNoteCard(PostNote(
                    body: 'one two three four five',
                    format: [0, 161, 165, 16, 165, 168, 17, 168, 174, 16]))))));
    final marker = tester.widget<NoteMarker>(find.byType(NoteMarker));
    expect(
        marker.ranges, [const TextSelection(baseOffset: 0, extentOffset: 13)]);
    expect(tester.takeException(), isNull);
  });
  test('legacy papers retain their tones and stay out of the picker', () {
    const saved = {
      'sticky': 0xffdbe3d6,
      'stationery': 0xfff7f4eb,
      'aurora': 0xffdce5eb,
      'sunset': 0xffeedfd5,
      'midnight': 0xff22262c,
    };
    for (final entry in saved.entries) {
      final note = PostNote(body: 'Hello', paper: entry.key);
      final controller = NoteTextController(note);
      addTearDown(controller.dispose);
      expect(controller.paper, entry.key);
      expect(paperColor(controller.paper).toARGB32(), entry.value);
      expect(paperColors.containsKey(entry.key), isFalse);
    }
    expect(noteInk('midnight', 0), Colors.white);
    expect(noteInk('aurora', 0), const Color(0xff202326));
  });

  test('leading whitespace is removed without moving styles across letters',
      () {
    final c = NoteTextController(const PostNote(body: ''));
    addTearDown(c.dispose);
    c.value = const TextEditingValue(
        text: '  \tHi  there', selection: TextSelection.collapsed(offset: 12));
    expect(c.text, 'Hi  there');
    expect(c.selection.start, 9);
    final n = PostNote.read({
      'body': '  🌊abc\n\n',
      'title': '\tX',
      'format': [0, 1, 2, 1, 163, 165, 2]
    })!;
    expect(n.body, '🌊abc');
    expect(n.title, 'X');
    expect(n.format, [0, 0, 1, 1, 161, 163, 2]);
    expect(noteStyle('classic', 0).fontFamily, 'Times New Roman');
    expect(noteStyle('classic', 32).fontFamily, 'Inter');
  });

  testWidgets('short notes fit and only clipped previews offer Read more',
      (tester) async {
    Future<void> show(String text) async {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(body: PostNoteCard(PostNote(body: text)))));
      await tester.pumpAndSettle();
    }

    await show('Hello');
    expect(find.text('Note'), findsNothing);
    expect(find.text('Read more'), findsNothing);
    await tester.tap(find.byType(PostNoteCard));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(ListView)).height, lessThan(150));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await show('1\n2\n3\n4\n5');
    expect(find.text('Read more'), findsOneWidget);
    await tester.tap(find.text('Read more'));
    await tester.pumpAndSettle();
    expect(find.byType(SelectionArea), findsOneWidget);
  });

  test('five solid papers and their default inks', () {
    expect(paperColors.values.map((c) => c.toARGB32()),
        [0xfff2f3f6, 0xff5e6166, 0xff303c3c, 0xfffcdf2c, 0xfffeeedf]);
    expect(PostNote.papers.map((k) => noteStyle(k, 0).color?.toARGB32()),
        [0xff201d32, 0xffee2162, 0xffee2162, 0xff000000, 0xffff0000]);
  });

  testWidgets('Done aligns with the paper in both directions', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(MaterialApp(
        theme: KyronTheme.lightTheme,
        home: Directionality(
          textDirection: direction,
          child: NoteEditor(
            onChanged: (_) {},
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final screen = tester.getRect(find.byType(Scaffold));
      final done = tester.getRect(find.byType(ActionButton));
      final sheet = tester.getRect(find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == const Color(0xfff2f3f6),
      ));
      expect(sheet.left - screen.left, 16);
      expect(screen.right - sheet.right, 16);
      if (direction == TextDirection.ltr) {
        expect(done.right, sheet.right);
      } else {
        expect(done.left, sheet.left);
      }
    }
  });

  test('deleting either repeated letter keeps the surviving style', () {
    for (final backspace in [true, false]) {
      final c = NoteTextController(const PostNote(body: 'hello'));
      addTearDown(c.dispose);
      c.selection = const TextSelection(baseOffset: 2, extentOffset: 3);
      c.apply(1, 1);
      c.selection = const TextSelection(baseOffset: 3, extentOffset: 4);
      c.apply(2, 2);
      c.selection = const TextSelection.collapsed(offset: 3);
      c.value = TextEditingValue(
        text: 'helo',
        selection: TextSelection.collapsed(offset: backspace ? 2 : 3),
      );
      expect(c.encoded, [163, 164, backspace ? 2 : 1]);
    }
  });

  test('reversed selections layer marks and edits shift UTF-16 ranges', () {
    final c = NoteTextController(const PostNote(body: 'a🌊xyz'));
    addTearDown(c.dispose);
    c.selection = const TextSelection(baseOffset: 5, extentOffset: 1);
    c.apply(1, 1);
    c.selection = const TextSelection(baseOffset: 3, extentOffset: 6);
    c.apply(2, 2);
    expect(c.encoded, [162, 164, 1, 164, 166, 3, 166, 167, 2]);
    c.selection = const TextSelection.collapsed(offset: 0);
    c.value = const TextEditingValue(
      text: 'za🌊xyz',
      selection: TextSelection.collapsed(offset: 1),
    );
    expect(c.encoded, [163, 165, 1, 165, 167, 3, 167, 168, 2]);
    c.selection = const TextSelection(baseOffset: 2, extentOffset: 7);
    c.apply(2, 0);
    expect(c.encoded, [163, 167, 1]);
  });

  test('typing at a caret keeps the mark and preserves plain text', () {
    final c = NoteTextController(const PostNote(body: 'hi'));
    addTearDown(c.dispose);
    c.selection = const TextSelection.collapsed(offset: 2);
    c.apply(4, 4);
    c.value = const TextEditingValue(
      text: 'hi!',
      selection: TextSelection.collapsed(offset: 3),
    );
    expect(c.encoded, [163, 164, 4]);
    final note = PostNote(body: c.text, format: [0, ...c.encoded]);
    final restored = PostNote.read(jsonDecode(jsonEncode(note.toJson())))!;
    expect(displayNote(restored).toPlainText(), 'hi!');
    expect(restored.format, note.format);
  });

  testWidgets(
      'the seven Notes tools fit at phone width and scroll on smaller screens',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 760);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: KyronTheme.lightTheme,
      home: NoteEditor(onChanged: (_) {}),
    ));
    const tools = {
      'Typeface': Iconsax.smallcaps_copy,
      'Bold': Iconsax.text_bold_copy,
      'Italic': Iconsax.text_italic_copy,
      'Underline': Iconsax.text_underline_copy,
      'Strikethrough': Iconsax.text_copy,
      'Highlight': Iconsax.brush_4_copy,
      'Colours': Iconsax.bucket_copy,
    };
    for (final tool in tools.entries) {
      final button = find.byTooltip(tool.key);
      expect(find.descendant(of: button, matching: find.byIcon(tool.value)),
          findsOneWidget);
      final rect = tester.getRect(button);
      expect(rect.left, greaterThanOrEqualTo(16));
      expect(rect.right, lessThanOrEqualTo(344));
    }
    tester.view.physicalSize = const Size(300, 640);
    await tester.pumpAndSettle();
    await tester.drag(find.byTooltip('Underline'), const Offset(-180, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Colours'));
    await tester.pumpAndSettle();
    expect(find.text('Paper'), findsOneWidget);
    expect(find.text('Ink'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('format selected text while switching panels', (tester) async {
    PostNote? note;
    await tester.pumpWidget(MaterialApp(
      theme: KyronTheme.lightTheme,
      home: NoteEditor(
        initial: const PostNote(body: 'hello world'),
        onChanged: (n) => note = n,
      ),
    ));
    final field = find.byType(TextField).last;
    await tester.tap(field);
    await tester.pump();
    final c = tester.widget<TextField>(field).controller!;
    c.selection = const TextSelection(baseOffset: 0, extentOffset: 5);
    await tester.pump();
    for (final name in ['Bold', 'Italic', 'Underline', 'Highlight']) {
      await tester.tap(find.byTooltip(name));
      await tester.pump();
    }
    expect(note?.format, [0, 161, 166, 23]);
    await tester.tap(find.byTooltip('Typeface'));
    await tester.pump();
    await tester.tap(find.text('Newsreader'));
    await tester.pump();
    await tester.tap(find.byTooltip('Colours'));
    await tester.pump();
    expect(find.text('Newsreader'), findsNothing);
    await tester.tap(find.byTooltip('cream'));
    await tester.pump();
    expect(note?.paper, 'cream');
    expect(note?.format, [0, 161, 166, 119]);
    expect(c.selection.textInside(c.text), 'hello');
    expect(tester.takeException(), isNull);
  });
}
