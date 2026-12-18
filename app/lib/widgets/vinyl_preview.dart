import 'dart:async';
import 'dart:math' as math;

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
      'I left a light on', 'Above the corner shop', 'You waved across the road',
      'The last bus didn’t stop', 'So we walked home', 'Through the waking town',
      'And when the sun came up', 'We took the long way round', 'The long way round',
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
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Add music'), subtitle: Text('Preview only · Original demos')),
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
                  trailing: song.lines.isEmpty ? null : Text('LYRICS',
                      style: Theme.of(context).textTheme.labelSmall),
                  onTap: () => Navigator.pop(context, song),
                ),
            if (!PreviewSong.songs.any((s) => s.title.toLowerCase().contains(query)))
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
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    color: song.ink,
    alignment: Alignment.center,
    child: Transform.rotate(
      angle: -.45,
      child: Icon(song.id == 0 ? Iconsax.sun_1_copy : Iconsax.moon_copy,
          color: Colors.white, size: size * .55),
    ),
  );
}

class VinylPreview extends StatefulWidget {
  const VinylPreview({super.key, required this.song, required this.remove});
  final PreviewSong song;
  final VoidCallback remove;

  @override
  State<VinylPreview> createState() => _VinylPreviewState();
}

class _VinylPreviewState extends State<VinylPreview> {
  late final Timer timer;
  int position = 0;
  int offset = 0;
  bool lyrics = false;
  bool playing = false;
  bool ready = false;
  bool failed = false;
  bool polling = false;
  double? angle;

  void send(String action, [int value = 0]) {
    unawaited(_audio.invokeMethod<void>(action, value));
  }

  @override
  void initState() {
    super.initState();
    send('load', widget.song.id);
    timer = Timer.periodic(const Duration(milliseconds: 33), (_) => poll());
  }

  Future<void> poll() async {
    if (polling || angle != null || failed) return;
    final requested = widget.song;
    polling = true;
    try {
      final state = await _audio.invokeListMethod<Object>('state');
      if (!mounted || requested != widget.song || state == null || angle != null) return;
      if (position == state[0] && playing == state[1] &&
          ready == state[2] && failed == state[3]) return;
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

  @override
  void didUpdateWidget(VinylPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.song != widget.song) {
      offset = position = 0;
      lyrics = playing = ready = failed = false;
      angle = null;
      send('load', widget.song.id);
    }
  }

  void release() {
    angle = null;
    send('release');
  }

  @override
  void dispose() {
    timer.cancel();
    send('close');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    final line = song.lineAt(offset + position ~/ _rate);
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(song.title),
          subtitle: Text(failed ? 'Audio unavailable' : 'Preview only · Remove before posting'),
          trailing: IconButton(onPressed: widget.remove, tooltip: 'Remove music',
              icon: const Icon(Iconsax.close_circle_copy)),
        ),
        LayoutBuilder(builder: (context, constraints) {
          final size = math.min(168.0, constraints.maxWidth / 1.56);
          double direction(Offset p) => (p - Offset(size / 2, size / 2)).direction;
          return SizedBox(
            width: size * 1.56,
            height: size,
            child: Stack(children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                left: size * (playing || position > 0 || angle != null ? .56 : .23),
                top: 0,
                child: GestureDetector(
                  onPanDown: ready ? (d) {
                    angle = direction(d.localPosition);
                    send('seek', position);
                  } : null,
                  onPanUpdate: (d) {
                    if (angle == null) return;
                    final next = direction(d.localPosition);
                    final delta = (next - angle! + math.pi) % (2 * math.pi) - math.pi;
                    angle = next;
                    setState(() {
                      position = (position + delta * _rate * 1.8 / (2 * math.pi))
                          .round().clamp(0, _length - 1).toInt();
                    });
                    send('seek', position);
                  },
                  onPanEnd: (_) => release(),
                  onPanCancel: release,
                  child: Transform.rotate(
                    angle: position / (_rate * 1.8) * 2 * math.pi,
                    child: CustomPaint(size: Size.square(size), painter: _Record(song.ink)),
                  ),
                ),
              ),
              _Sleeve(song, size),
            ]),
          );
        }),
        if (lyrics && line != null)
          Padding(padding: const EdgeInsets.only(top: 12), child: Text('Sample · $line')),
        Row(children: [
          IconButton(
            tooltip: playing ? 'Pause' : 'Play',
            onPressed: ready ? () => send('play', playing ? 0 : 1) : null,
            icon: Icon(playing ? Iconsax.pause_copy : Iconsax.play_copy),
          ),
          Expanded(child: LinearProgressIndicator(value: position / _length, minHeight: 2)),
          if (song.lines.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => lyrics = !lyrics),
              child: Text(lyrics ? 'Hide lyrics' : 'Show lyrics'),
            ),
        ]),
        Row(children: [
          Text('Clip  0:${offset.toString().padLeft(2, '0')} – 0:${offset + 30}'),
          Expanded(child: Slider(
            value: offset.toDouble(), max: 15, divisions: 15,
            onChanged: !ready ? null : (v) {
              setState(() => offset = v.round());
              send('offset', offset);
            },
          )),
        ]),
      ],
    );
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
      canvas.drawCircle(center, r * i / 33, groove);
    }
    canvas.drawCircle(center, r * .29, Paint()..color = ink);
    canvas.drawCircle(center - Offset(0, r * .18), r * .04, Paint()..color = Colors.white);
    canvas.drawCircle(center, r * .045, Paint()..color = Colors.black);
  }

  @override
  bool shouldRepaint(_Record oldDelegate) => ink != oldDelegate.ink;
}
