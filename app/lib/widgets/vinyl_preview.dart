import 'dart:async';
import 'dart:math' as math;

import 'package:visibility_detector/visibility_detector.dart';
import '../models/music_clip.dart';
import 'app_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

const _audio = MethodChannel('so.kyron.app/vinyl');
const _rate = 24000;
const _length = 30 * _rate;

class PreviewSong {
  const PreviewSong(this.id, this.title, this.ink, this.lines);

  final int id;
  final String title;
  final Color ink;
  final List<String> lines;

  static const songs = [
    // Original sample text timed to the instrumental for layout testing.
    PreviewSong(0, 'Last bus to Osu', Color(0xff963022), [
      'I left a light on',
      'Above the corner shop',
      'You waved across the road',
      'The last bus didn’t stop',
      'So we walked home',
      'Through the waking town',
      'And when the sun came up',
      'We took the long way round',
      'The long way round',
    ]),
    PreviewSong(1, 'Sea glass', Color(0xff194440), []),
  ];

  String? lineAt(int seconds) {
    final index = seconds ~/ 5;
    return seconds < 0 || index >= lines.length ? null : lines[index];
  }
}

Future<PreviewSong?> chooseMusic(BuildContext context) {
  var query = '';
  return showModalBottomSheet<PreviewSong>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ListView(
          shrinkWrap: true,
          children: [
            const SheetHandle(),
            const ListTile(
                title: Text('Add music'), subtitle: Text('Kyron originals')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: const InputDecoration(hintText: 'Search songs'),
                onChanged: (s) => update(() => query = s.trim().toLowerCase()),
              ),
            ),
            for (final song in PreviewSong.songs)
              if (song.title.toLowerCase().contains(query))
                ListTile(
                  leading: _Sleeve(song, 44),
                  title: Text(song.title),
                  subtitle: const Text('Kyron'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (song.lines.isNotEmpty)
                        Text('LYRICS',
                            style: Theme.of(context).textTheme.labelSmall),
                      VinylPreview(
                        key: ValueKey(song.id),
                        clip: MusicClip(song.id),
                        listenOnly: true,
                      ),
                    ],
                  ),
                  onTap: () => Navigator.pop(context, song),
                ),
            if (!PreviewSong.songs
                .any((s) => s.title.toLowerCase().contains(query)))
              const ListTile(title: Text('No songs found')),
          ],
        ),
      ),
    ),
  );
}

class _Sleeve extends StatelessWidget {
  const _Sleeve(this.song, this.size);
  final PreviewSong song;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _Artwork(song)),
      );
}

class _Artwork extends CustomPainter {
  const _Artwork(this.song);
  final PreviewSong song;

  @override
  void paint(Canvas c, Size size) {
    final s = size.width;
    final paper = Path.combine(
        PathOperation.difference,
        Path()
          ..addRRect(RRect.fromRectAndRadius(
              Offset.zero & size, Radius.circular(s * .018))),
        Path()
          ..addOval(
              Rect.fromCircle(center: Offset(s, s / 2), radius: s * .045)));
    c.drawShadow(paper, Colors.black54, 3, false);
    c.save();
    c.clipPath(paper);
    c.scale(s / 180);
    final p = Paint();
    final warm = song.id == 0;
    c.drawColor(warm ? const Color(0xfff2ac65) : const Color(0xffa1dbcf),
        BlendMode.srcOver);
    c.drawCircle(const Offset(104, 77), 48, p..color = const Color(0xfffff0c4));
    c.drawCircle(const Offset(104, 77), 39, p..color = song.ink);
    for (int i = 0; i < 7; i++) {
      final y = 91.0 + i * 12;
      final wave = Path()
        ..moveTo(0, y)
        ..cubicTo(54, y - 48, 105, y + 34, 180, y - 19)
        ..lineTo(180, 180)
        ..lineTo(0, 180)
        ..close();
      c.drawPath(
          wave, p..color = i.isEven ? const Color(0xff152226) : song.ink);
    }
    final title = TextPainter(
      text: TextSpan(
          text: song.title.toUpperCase(),
          style: const TextStyle(
              color: Color(0xff152226),
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1)),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 172);
    title.paint(c, const Offset(8, 7));
    title.dispose();
    c.restore();
  }

  @override
  bool shouldRepaint(_Artwork old) => old.song != song;
}

class VinylPreview extends StatefulWidget {
  const VinylPreview({
    super.key,
    required this.clip,
    this.onChanged,
    this.listenOnly = false,
  });
  final bool listenOnly;
  final MusicClip clip;
  PreviewSong get song => PreviewSong.songs[clip.track];
  final ValueChanged<MusicClip?>? onChanged;

  @override
  State<VinylPreview> createState() => _VinylPreviewState();
}

class _VinylPreviewState extends State<VinylPreview> {
  static _VinylPreviewState? owner;
  Timer? timer;
  int position = 0;
  int get offset => widget.clip.offset;
  bool get lyrics => widget.clip.lyrics;
  bool playing = false;
  bool ready = false;
  bool failed = false;
  double? angle;
  bool polling = false;
  final visibilityKey = UniqueKey();

  void send(String action, [int value = 0]) {
    if (owner == this) unawaited(_audio.invokeMethod<void>(action, value));
  }

  void stop() {
    timer?.cancel();
    send('close');
    if (owner == this) owner = null;
    ready = playing = failed = false;
    position = 0;
    angle = null;
  }

  void toggle() {
    if (owner == this && ready) {
      send('play', playing ? 0 : 1);
      return;
    }
    final old = owner;
    if (old != null && old.mounted) old.setState(old.stop);
    owner = this;
    send('load', widget.song.id);
    timer = Timer.periodic(const Duration(milliseconds: 33), (_) => poll());
    setState(() {});
  }

  @override
  void didUpdateWidget(VinylPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.song != widget.song || offset != oldWidget.clip.offset)
      stop();
  }

  void change(int seconds, bool show) {
    widget.onChanged
        ?.call(MusicClip(widget.song.id, offset: seconds, lyrics: show));
  }

  Future<void> poll() async {
    if (polling || angle != null || failed) return;
    final requested = widget.song;
    polling = true;
    try {
      final state = await _audio.invokeListMethod<Object>('state');
      if (!mounted ||
          owner != this ||
          requested != widget.song ||
          state == null ||
          angle != null) return;
      if (!ready && state[2] == true) {
        ready = true;
        send('offset', offset);
        send('play', 1);
        setState(() {});
        return;
      }
      if (position == state[0] &&
          playing == state[1] &&
          ready == state[2] &&
          failed == state[3]) return;
      setState(() {
        position = state[0] as int;
        playing = state[1] as bool;
        ready = state[2] as bool;
        failed = state[3] as bool;
      });
    } finally {
      polling = false;
    }
  }

  void release() {
    angle = null;
    send('release');
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    if (widget.listenOnly) {
      return IconButton(
        tooltip: playing ? 'Pause' : 'Preview',
        onPressed: MusicClip.enabled ? toggle : null,
        icon: Icon(playing ? Iconsax.pause_copy : Iconsax.play_copy),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final line = song.lineAt(offset + position ~/ _rate);
    return VisibilityDetector(
        key: visibilityKey,
        onVisibilityChanged: (info) {
          if (mounted && info.visibleFraction == 0 && owner == this)
            setState(stop);
        },
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(song.title),
              subtitle: Text(failed ? 'Audio unavailable' : 'Kyron • 0:30'),
              trailing: widget.onChanged == null
                  ? null
                  : IconButton(
                      onPressed: () => widget.onChanged!(null),
                      tooltip: 'Remove music',
                      icon: const Icon(Iconsax.close_circle_copy)),
            ),
            LayoutBuilder(builder: (context, constraints) {
              final size = math.min(168.0, constraints.maxWidth / 1.56);
              double direction(Offset p) =>
                  (p - Offset(size / 2, size / 2)).direction;
              return SizedBox(
                width: size * 1.56,
                height: size,
                child: Stack(children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    left: size *
                        (playing || position > 0 || angle != null ? .56 : .23),
                    top: 0,
                    child: GestureDetector(
                      onPanDown: ready
                          ? (d) {
                              angle = direction(d.localPosition);
                              send('seek', position);
                            }
                          : null,
                      onPanUpdate: (d) {
                        if (angle == null) return;
                        final next = direction(d.localPosition);
                        final delta =
                            (next - angle! + math.pi) % (2 * math.pi) - math.pi;
                        angle = next;
                        setState(() {
                          position =
                              (position + delta * _rate * 1.8 / (2 * math.pi))
                                  .round()
                                  .clamp(0, _length - 1)
                                  .toInt();
                        });
                        send('seek', position);
                      },
                      onPanEnd: (_) => release(),
                      onPanCancel: release,
                      child: Transform.rotate(
                        angle: position / (_rate * 1.8) * 2 * math.pi,
                        child: CustomPaint(
                            size: Size.square(size),
                            painter: _Record(song.ink)),
                      ),
                    ),
                  ),
                  _Sleeve(song, size),
                ]),
              );
            }),
            if (lyrics && line != null)
              Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(line,
                      style: Theme.of(context).textTheme.titleMedium)),
            Row(children: [
              IconButton(
                tooltip: playing ? 'Pause' : 'Play',
                onPressed: MusicClip.enabled ? toggle : null,
                icon: Icon(playing ? Iconsax.pause_copy : Iconsax.play_copy),
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: position / _length,
                  color: scheme.primary,
                  backgroundColor: scheme.onSurface.withValues(alpha: .15),
                  minHeight: 2,
                ),
              ),
              if (widget.onChanged != null && song.lines.isNotEmpty)
                TextButton(
                  onPressed: () => change(offset, !lyrics),
                  child: Text(lyrics ? 'Hide lyrics' : 'Show lyrics'),
                ),
            ]),
            if (widget.onChanged != null)
              Row(children: [
                Text(
                    'Clip  0:${offset.toString().padLeft(2, '0')} – 0:${offset + 30}'),
                Expanded(
                    child: Slider(
                  value: offset.toDouble(),
                  max: 15,
                  divisions: 15,
                  onChanged: (v) => change(v.round(), lyrics),
                )),
              ]),
          ],
        ));
  }
}

class _Record extends CustomPainter {
  const _Record(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    canvas.drawCircle(center, r, Paint()..color = const Color(0xff101010));
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .6
      ..color = const Color(0xff393939);
    for (var i = 10; i < 32; i++) {
      groove.color =
          i % 6 == 0 ? const Color(0xff070707) : const Color(0xff343434);
      canvas.drawCircle(center, r * i / 33, groove);
      final band = Rect.fromCircle(center: center, radius: r * i / 33);
      groove.color = const Color(0xff626262);
      canvas.drawArc(band, -.8, .38, false, groove);
      canvas.drawArc(band, math.pi - .8, .38, false, groove);
    }
    canvas.drawCircle(center, r * .29, Paint()..color = ink);
    canvas.drawCircle(
        center - Offset(0, r * .18), r * .04, Paint()..color = Colors.white);
    canvas.drawCircle(center, r * .045, Paint()..color = Colors.black);
  }

  @override
  bool shouldRepaint(_Record oldDelegate) => ink != oldDelegate.ink;
}
