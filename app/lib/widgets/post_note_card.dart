import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import '../models/post_note.dart';
import 'kyron_app_bar.dart';
import 'action_button.dart';

String noteLabel(BuildContext context) =>
    AppLocalizations.of(context).ui('ui_post_note', 'Note');

class _Paper extends StatelessWidget {
  final String paper;
  final Widget child;
  const _Paper(this.paper, this.child);

  static const palettes = {
    'classic': [0xfff2f3f6],
    'sticky': [0xffdbe3d6],
    'stationery': [0xfff7f4eb],
    'aurora': [0xffedf1f3, 0xffdce5eb, 0xffa5bbcb],
    'sunset': [0xfff6eee5, 0xffeedfd5, 0xffd6afa0],
    'midnight': [0xff17191d, 0xff22262c, 0xff404b57],
  };

  @override
  Widget build(BuildContext context) {
    final dark = paper == 'midnight' ||
        (paper == 'classic' && Theme.of(context).brightness == Brightness.dark);
    final colors =
        (palettes[paper] ?? palettes['classic']!).map((v) => Color(v)).toList();
    final ink = dark ? Colors.white : const Color(0xff202326);
    final gradient = colors.length > 1;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: paper == 'classic' && dark
              ? const Color(0xff26262d)
              : colors.first,
          gradient: gradient
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors,
                )
              : null,
        ),
        child: CustomPaint(
          painter: _Detail(paper, gradient ? colors.first : null),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: ink, height: 1.55),
            child:
                IconTheme.merge(data: IconThemeData(color: ink), child: child),
          ),
        ),
      ),
    );
  }
}

class _Detail extends CustomPainter {
  final String paper;
  final Color? glow;
  const _Detail(this.paper, this.glow);

  @override
  void paint(Canvas canvas, Size size) {
    if (glow != null) {
      final rect = Offset.zero & size;
      final shader = RadialGradient(
        center: Alignment.centerLeft,
        radius: 1.16,
        colors: [glow!.withValues(alpha: .76), glow!.withValues(alpha: 0)],
      ).createShader(rect);
      canvas.drawRect(rect, Paint()..shader = shader);
    } else if (paper == 'stationery') {
      final pen = Paint()..color = const Color(0x126b5d48);
      for (double y = 32; y < size.height; y += 32) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
      }
    } else if (paper == 'sticky') {
      final w = size.width;
      final h = size.height;
      final edge = size.shortestSide < 64 ? 12.0 : 22.0;
      final fold = Path()
        ..moveTo(w - edge, h)
        ..lineTo(w, h - edge)
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(fold, Paint()..color = const Color(0xffa7b6a1));
    }
  }

  @override
  bool shouldRepaint(_Detail old) => old.paper != paper;
}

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
                padding: const EdgeInsets.fromLTRB(18, 12, 12, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(note.title.isEmpty ? label : note.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold))),
                      if (remove != null)
                        IconButton(
                          tooltip: AppLocalizations.of(context).remove,
                          onPressed: remove,
                          icon: const Icon(Iconsax.close_circle_copy),
                        )
                      else
                        const Icon(Iconsax.note_text_copy, size: 18),
                    ]),
                    const SizedBox(height: 8),
                    Text(String.fromCharCodes(note.body.runes.take(480)),
                        maxLines: 4, overflow: TextOverflow.ellipsis),
                  ],
                ),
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
        padding: const EdgeInsets.all(12),
        child: _Paper(
            note.paper,
            SelectionArea(
                child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                if (note.title.isNotEmpty)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Text(note.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: TypographyTokens.fontSize5))),
                Text(note.body,
                    style:
                        const TextStyle(fontSize: TypographyTokens.fontSize3)),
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
  late final title = TextEditingController(text: widget.initial?.title);
  late final body = TextEditingController(text: widget.initial?.body);
  late String paper = widget.initial?.paper ?? 'classic';

  void _publish() {
    final empty = title.text.trim().isEmpty && body.text.trim().isEmpty;
    widget.onChanged(empty
        ? null
        : PostNote(title: title.text, body: body.text, paper: paper));
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final name = noteLabel(context);
    return Scaffold(
      appBar: KyronAppBar(
        title: Text(name),
        actions: [
          ActionButton(
              label: labels.done,
              compact: true,
              onPressed: () => Navigator.pop(context)),
        ],
      ),
      body: SafeArea(
          child: Column(children: [
        Expanded(
            child: Padding(
          padding: const EdgeInsets.all(12),
          child: _Paper(paper, Builder(builder: (context) {
            final ink = DefaultTextStyle.of(context).style.color!;
            InputDecoration decoration(String hint) => InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(color: ink.withValues(alpha: .82)),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                );
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                TextField(
                  controller: title,
                  maxLength: 160,
                  cursorColor: ink,
                  style: TextStyle(
                      color: ink,
                      fontSize: TypographyTokens.fontSize5,
                      fontWeight: FontWeight.bold),
                  decoration: decoration(
                      labels.ui('ui_post_note_title', 'Title (optional)')),
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _publish(),
                ),
                Expanded(
                    child: TextField(
                  controller: body,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  maxLength: 100000,
                  cursorColor: ink,
                  style: TextStyle(color: ink, height: 1.55),
                  decoration: decoration(
                      labels.ui('ui_post_note_body', 'Start writing…')),
                  onChanged: (_) => _publish(),
                )),
              ]),
            );
          })),
        )),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final item in PostNote.papers)
              Tooltip(
                  message: item,
                  child: Semantics(
                    selected: item == paper,
                    button: true,
                    child: GestureDetector(
                      onTap: () {
                        setState(() => paper = item);
                        _publish();
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: _Paper(
                            item,
                            SizedBox.square(
                              dimension: 42,
                              child: item == paper
                                  ? const Icon(Iconsax.tick_circle_copy)
                                  : null,
                            )),
                      ),
                    ),
                  )),
          ]),
        ),
        const SizedBox(height: 8),
      ])),
    );
  }
}
