import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import '../models/post_note.dart';
import 'kyron_app_bar.dart';
import 'action_button.dart';
import 'note_text.dart';
import 'note_marker.dart';

String noteLabel(BuildContext context) =>
    AppLocalizations.of(context).ui('ui_post_note', 'Note');

class _Paper extends StatelessWidget {
  final String paper;
  final Widget child;
  const _Paper(this.paper, this.child);

  @override
  Widget build(BuildContext context) {
    final key = solidPaper(paper);
    final ink = noteInk(key, 0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(
          color: paperColor(key),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: ink, height: 1.45),
            child: IconTheme.merge(
              data: IconThemeData(
                  color: darkPaper(key) ? Colors.white : Colors.black),
              child: child,
            ),
          )),
    );
  }
}

Widget _markedText(PostNote note, TextSpan span,
    {bool title = false, int? maxLines, TextStyle? style}) {
  final length = title ? note.title.length : note.body.length;
  return NoteMarker.wrap(
    Text.rich(span,
        style: style,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis),
    decodeRuns(note.format, title ? 0 : bodyBase, length),
    note.format.firstOrNull ?? 0,
    maxLines == null ? length : span.toPlainText().length,
  );
}

Widget _markedField(NoteTextController controller, TextField field) =>
    NoteMarker.wrap(
        field, controller.runs, controller.defaults, controller.text.length,
        editing: true);

class PostNoteCard extends StatelessWidget {
  final PostNote note;
  final VoidCallback? edit;
  final VoidCallback? remove;
  const PostNoteCard(this.note, {super.key, this.edit, this.remove});

  @override
  Widget build(BuildContext context) {
    final label = noteLabel(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: edit ??
              () => Navigator.push<void>(
                  context, MaterialPageRoute(builder: (_) => _Reader(note))),
          child: _Paper(
              note.paper,
              Padding(
                padding: const EdgeInsets.all(18),
                child: LayoutBuilder(builder: (context, box) {
                  final title = displayNote(note, title: true);
                  final body = displayNote(note, preview: true);
                  bool overflow(TextSpan span, int lines, double width) {
                    final painter = TextPainter(
                      text: TextSpan(
                          style: DefaultTextStyle.of(context).style,
                          children: [span]),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: lines,
                      ellipsis: '…',
                    )..layout(maxWidth: width);
                    final clipped = painter.didExceedMaxLines;
                    painter.dispose();
                    return clipped;
                  }

                  final hasTitle = note.title.isNotEmpty;
                  final showMore = edit == null &&
                      (body.toPlainText().length < note.body.length ||
                          overflow(body, 4, box.maxWidth) ||
                          (hasTitle && overflow(title, 2, box.maxWidth)));
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasTitle || remove != null)
                        Row(children: [
                          Expanded(
                              child: _markedText(note, hasTitle ? title : body,
                                  title: hasTitle, maxLines: hasTitle ? 2 : 4)),
                          if (remove != null)
                            IconButton(
                              tooltip: AppLocalizations.of(context).remove,
                              onPressed: remove,
                              icon: const Icon(Iconsax.close_circle_copy),
                            ),
                        ]),
                      if (hasTitle && note.body.isNotEmpty)
                        const SizedBox(height: 8),
                      if ((hasTitle || remove == null) && note.body.isNotEmpty)
                        _markedText(note, body, maxLines: 4),
                      if (showMore) ...[
                        const SizedBox(height: 8),
                        Text(
                            AppLocalizations.of(context)
                                .ui('ui_note_read_more', 'Read more'),
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: darkPaper(note.paper)
                                    ? const Color(0xffb6dcff)
                                    : const Color(0xff004fc4))),
                      ],
                    ],
                  );
                }),
              )),
        ),
      ),
    );
  }
}

class _Reader extends StatelessWidget {
  final PostNote note;
  const _Reader(this.note);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KyronAppBar(title: Text(noteLabel(context))),
      body: SafeArea(
          child: Padding(
        padding: const EdgeInsets.all(SpacingTokens.space16),
        child: _Paper(
            note.paper,
            SelectionArea(
                child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(22),
              children: [
                if (note.title.isNotEmpty)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: _markedText(note, displayNote(note, title: true),
                          title: true,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: TypographyTokens.fontSize5))),
                if (note.body.isNotEmpty)
                  _markedText(note, displayNote(note),
                      style: const TextStyle(
                          fontSize: TypographyTokens.fontSize3)),
              ],
            ))),
      )),
    );
  }
}

class NoteEditor extends StatefulWidget {
  final PostNote? initial;
  final ValueChanged<PostNote?> onChanged;
  const NoteEditor({super.key, this.initial, required this.onChanged});

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final seed = widget.initial ?? const PostNote(body: '');
  late final title = NoteTextController(seed, heading: true);
  late final body = NoteTextController(seed);
  final titleFocus = FocusNode();
  final bodyFocus = FocusNode();
  NoteTextController get active => titleFocus.hasFocus ? title : body;
  String get paper => body.paper;
  int panel = 0;
  int get bits => mergeStyle(body.defaults, active.current);
  bool get selected =>
      active.selection.isValid && !active.selection.isCollapsed;

  @override
  void initState() {
    super.initState();
    for (final controller in [title, body]) {
      controller.addListener(_refresh);
    }
    titleFocus.addListener(_refresh);
    bodyFocus.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _publish() {
    final blank = title.text.trim().isEmpty && body.text.trim().isEmpty;
    final format = [body.defaults, ...title.encoded, ...body.encoded];
    widget.onChanged(blank
        ? null
        : PostNote(
            title: title.text,
            body: body.text,
            paper: paper,
            format: format.length == 1 && format.first == 0 ? const [] : format,
          ).trimmed());
  }

  void _apply(int mask, int value) {
    if (!selected && mask > 16) {
      final next = (body.defaults & ~mask) | value;
      for (final controller in [body, title]) {
        controller.defaults = next;
        controller.pending = null;
      }
    } else {
      active.apply(mask, value);
    }
    _refresh();
    _publish();
  }

  void _paper(String key) {
    for (final controller in [body, title]) {
      controller.paper = key;
      controller.defaults &= ~inkMask;
      controller.pending = null;
    }
    _refresh();
    _publish();
  }

  @override
  void dispose() {
    titleFocus.dispose();
    bodyFocus.dispose();
    title.dispose();
    body.dispose();
    super.dispose();
  }

  Widget _button(String label, Widget child, bool on, VoidCallback tap,
      {bool swatch = false}) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
        selected: on,
        button: true,
        child: Tooltip(
            message: label,
            child: InkWell(
                onTap: tap,
                canRequestFocus: false,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                    alignment: Alignment.center,
                    width: 44,
                    height: 48,
                    child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: on && !swatch
                                ? scheme.primary.withValues(alpha: .11)
                                : null,
                            borderRadius: BorderRadius.circular(10)),
                        child: IconTheme.merge(
                            data: IconThemeData(
                                color: on ? scheme.primary : scheme.onSurface,
                                size: 21),
                            child: child))))));
  }

  Widget _mark(int flag, String label, Widget child) {
    final on = bits & flag != 0;
    return _button(label, child, on, () => _apply(flag, on ? 0 : flag));
  }

  Widget _circle(Color color, bool on) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: on ? Border.all(color: scheme.primary, width: 1.6) : null),
      child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: scheme.outline.withValues(alpha: .32))),
          child: on
              ? Icon(Iconsax.tick_circle_copy,
                  size: 18,
                  color: color.computeLuminance() > .38
                      ? Colors.black
                      : Colors.white)
              : null),
    );
  }

  Widget _strip(List<Widget> items, {bool spread = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.space16),
      child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                    constraints: BoxConstraints(
                        minHeight: 48, minWidth: constraints.maxWidth),
                    child: Row(
                        mainAxisAlignment: spread
                            ? MainAxisAlignment.spaceBetween
                            : MainAxisAlignment.start,
                        children: items)),
              )),
    );
  }

  Widget _type() {
    final family = (bits & fontMask) >> 5;
    final size = (bits & sizeMask) >> 8;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      _strip([
        for (final i in const [4, 0, 1, 2, 3])
          InkWell(
              canRequestFocus: false,
              onTap: () => _apply(fontMask, (i + 1) << 5),
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: (family == 0 ? 5 : family) == i + 1
                          ? Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: .12)
                          : null),
                  child: Text(
                      [
                        'Inter',
                        'Sans Serif',
                        'Newsreader',
                        'Fraktur',
                        'Times New Roman'
                      ][i],
                      style: TextStyle(
                          fontFamilyFallback: i == 4
                              ? const ['LiberationSerif', 'serif']
                              : null,
                          fontFamily: i == 1 ? 'Inter' : noteFonts[i],
                          fontSize: TypographyTokens.fontSize3)))),
      ]),
      _strip([
        Text(Localizations.localeOf(context).languageCode == 'en'
            ? 'Size'
            : AppLocalizations.of(context).literalfontSize),
        for (int i = 0; i < noteSizes.length; i++)
          _button(
              '${noteSizes[i].toInt()}',
              Text('${noteSizes[i].toInt()}'),
              (size == 0 ? (active == title ? 4 : 2) : size) == i + 1,
              () => _apply(sizeMask, (i + 1) << 8)),
      ], spread: true),
    ]);
  }

  Widget _colours() {
    final ink = (bits & inkMask) >> 11;
    final english = Localizations.localeOf(context).languageCode == 'en';
    Widget label(String name, IconData icon) => SizedBox(
        width: 50,
        child: english
            ? Text(name, style: Theme.of(context).textTheme.labelMedium)
            : Icon(icon, size: 19));
    return Column(mainAxisSize: MainAxisSize.min, children: [
      _strip([
        label('Paper', Iconsax.note_text_copy),
        for (final entry in paperColors.entries)
          _button(entry.key, _circle(entry.value, paper == entry.key),
              paper == entry.key, () => _paper(entry.key),
              swatch: true),
      ]),
      _strip([
        label('Ink', Iconsax.text_copy),
        for (int i = 0; i < inks.length; i++)
          _button(
              ['Rose', 'White', 'Black', 'Red', 'Yellow', 'Cream', 'Pine'][i],
              _circle(
                  ink == 0 && defaultInk(paper) == i + 1
                      ? noteInk(paper, 0)
                      : inks[i],
                  (ink == 0 ? defaultInk(paper) : ink) == i + 1),
              (ink == 0 ? defaultInk(paper) : ink) == i + 1,
              () => _apply(inkMask, (i + 1) << 11),
              swatch: true),
      ]),
    ]);
  }

  Widget _toolbar() {
    final theme = Theme.of(context);
    const rule =
        SizedBox(height: 22, child: VerticalDivider(width: 1, thickness: 1));
    return TextFieldTapRegion(
      child: Material(
        color: theme.scaffoldBackgroundColor,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Divider(height: 1),
          if (panel == 1) _type(),
          if (panel == 2) _colours(),
          if (panel != 0) const Divider(height: 1),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _strip([
                _button(
                    'Typeface',
                    const Icon(Iconsax.smallcaps_copy, size: 23),
                    panel == 1,
                    () => setState(() => panel = panel == 1 ? 0 : 1)),
                rule,
                _mark(1, 'Bold', const Icon(Iconsax.text_bold_copy)),
                _mark(2, 'Italic', const Icon(Iconsax.text_italic_copy)),
                _mark(4, 'Underline', const Icon(Iconsax.text_underline_copy)),
                _mark(
                    8,
                    'Strikethrough',
                    Stack(alignment: Alignment.center, children: [
                      const Icon(Iconsax.text_copy),
                      Container(
                          width: 19,
                          height: 1.6,
                          color: bits & 8 != 0
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface),
                    ])),
                _mark(
                    16,
                    'Highlight',
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Iconsax.brush_4_copy),
                      Container(
                          width: 20,
                          height: 3.5,
                          decoration: BoxDecoration(
                              color: const Color(0xfffbdc21),
                              borderRadius: BorderRadius.circular(2))),
                    ])),
                rule,
                _button(
                    'Colours',
                    const Icon(Iconsax.bucket_copy, size: 23),
                    panel == 2,
                    () => setState(() => panel = panel == 2 ? 0 : 2)),
              ], spread: true)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final ink = darkPaper(paper) ? Colors.white : Colors.black;
    InputDecoration decoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: ink.withValues(alpha: .7)),
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        counterText: '',
        contentPadding: EdgeInsets.zero);
    return Scaffold(
      appBar: KyronAppBar(title: Text(noteLabel(context)), actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: SpacingTokens.space16),
          child: ActionButton(
            label: labels.done,
            compact: true,
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ]),
      body: SafeArea(
          child: Column(children: [
        Expanded(
            child: Padding(
          padding: const EdgeInsets.all(SpacingTokens.space16),
          child: _Paper(
              paper,
              Padding(
                padding: const EdgeInsets.all(20),
                child: LayoutBuilder(builder: (context, space) {
                  return Column(children: [
                    if (space.maxHeight >= 120 || titleFocus.hasFocus)
                      ConstrainedBox(
                          constraints:
                              BoxConstraints(maxHeight: space.maxHeight * .55),
                          child: _markedField(
                              title,
                              TextField(
                                  controller: title,
                                  focusNode: titleFocus,
                                  maxLength: 160,
                                  cursorColor: ink,
                                  style: noteStyle(paper, title.defaults,
                                      title: true),
                                  decoration: decoration(labels.ui(
                                      'ui_post_note_title',
                                      'Title (optional)')),
                                  textInputAction: TextInputAction.next,
                                  onChanged: (_) => _publish()))),
                    Expanded(
                        child: _markedField(
                            body,
                            TextField(
                                controller: body,
                                focusNode: bodyFocus,
                                maxLines: null,
                                expands: true,
                                textAlignVertical: TextAlignVertical.top,
                                maxLength: 100000,
                                cursorColor: ink,
                                style: noteStyle(paper, body.defaults),
                                decoration: decoration(labels.ui(
                                    'ui_post_note_body', 'Start writing…')),
                                onChanged: (_) => _publish()))),
                  ]);
                }),
              )),
        )),
        _toolbar(),
      ])),
    );
  }
}
