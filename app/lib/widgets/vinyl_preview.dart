import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/api_client_provider.dart';
import 'dart:async';
import 'package:flutter/scheduler.dart';
import 'dart:math' as math;

import 'package:visibility_detector/visibility_detector.dart';
import '../models/music_clip.dart';
import 'app_sheet.dart';
import 'package:flutter/material.dart';
import 'package:kyron_app/widgets/kyron_progress_bar.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

const _audio = MethodChannel('so.kyron.app/vinyl');
const _rate = 24000;
const _length = 30 * _rate;

const _titleStyle = TextStyle(
  fontSize: TypographyTokens.fontSize3,
  fontWeight: FontWeight.w700,
);

TextStyle _artistStyle(BuildContext context) => TextStyle(
      fontSize: TypographyTokens.fontSize2,
      fontWeight: FontWeight.w400,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .55),
    );

class PreviewSong {
  const PreviewSong(this.id, this.title, this.ink, this.lines);

  final int id;
  final String title;
  final Color ink;
  final List<String> lines;

  String get artist => id < 2 ? 'Kyron' : 'Kevin MacLeod';
  bool matches(String q) => '$title $artist'.toLowerCase().contains(q);
  int get limit => MusicClip.limits[id];
  static const songs = [
    // Spoken lines start every five seconds.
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
    PreviewSong(2, 'Carefree', Color(0xff885019), []),
    PreviewSong(3, 'Monkeys Spinning Monkeys', Color(0xff51396b), []),
  ];

  String? lineAt(int seconds) {
    final index = seconds ~/ 5;
    return seconds < 0 || index >= lines.length ? null : lines[index];
  }
}

Future<PreviewSong?> chooseMusic(BuildContext context) {
  var query = '';
  Future<List<PreviewSong>> fetch() async {
    if (!MusicClip.enabled || const String.fromEnvironment('shots').isNotEmpty)
      return PreviewSong.songs;
    final api = ProviderScope.containerOf(context, listen: false)
        .read(apiClientProvider);
    final res = await api.dio.get<List<dynamic>>('/feed/music');
    final ids =
        res.data?.whereType<Map>().map((row) => row['id']).toSet() ?? {};
    return PreviewSong.songs.where((song) => ids.contains(song.id)).toList();
  }

  final available = fetch();
  return showModalBottomSheet<PreviewSong>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => FutureBuilder<List<PreviewSong>>(
        future: available,
        builder: (context, snapshot) {
          final songs = snapshot.data ?? PreviewSong.songs;
          return StatefulBuilder(
            builder: (context, update) => Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom),
              child: ListView(
                shrinkWrap: true,
                children: [
                  const SheetHandle(),
                  const ListTile(
                      title: Text('Add music'),
                      subtitle: Text('Choose a 30-second clip')),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      decoration:
                          const InputDecoration(hintText: 'Search songs'),
                      onChanged: (s) =>
                          update(() => query = s.trim().toLowerCase()),
                    ),
                  ),
                  if (snapshot.hasError)
                    const Text("Offline · Showing downloaded songs"),
                  for (final song in songs)
                    if (song.matches(query))
                      ListTile(
                        leading: _Sleeve(song, 44),
                        title: Text(song.title, style: _titleStyle),
                        subtitle:
                            Text(song.artist, style: _artistStyle(context)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (song.lines.isNotEmpty)
                              Text('LYRICS',
                                  style:
                                      Theme.of(context).textTheme.labelSmall),
                            VinylPreview(
                              key: ValueKey(song.id),
                              clip: MusicClip(song.id),
                              listenOnly: true,
                            ),
                          ],
                        ),
                        onTap: () => Navigator.pop(context, song),
                      ),
                  if (!songs.any((s) => s.matches(query)))
                    const ListTile(title: Text('No songs found')),
                ],
              ),
            ),
          );
        }),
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
              Offset.zero & size, Radius.circular(s * .058))),
        Path()
          ..addOval(
              Rect.fromCircle(center: Offset(s, s / 2), radius: s * .045)));
    c.drawShadow(paper, Colors.black54, 3, false);
    c.save();
    c.clipPath(paper);
    c.scale(s / 180);
    final p = Paint();
    final stock = song.id == 0 ? 0xff272525 : 0xff183536;
    c.drawColor(Color(stock), BlendMode.srcOver);
    final random = math.Random(song.id);
    for (final color in [0x26ffffff, 0x55000000]) {
      p.color = Color(color);
      p.strokeWidth = .65;
      for (var i = 0; i < 2200; i++) {
        final at = Offset(random.nextDouble() * 180, random.nextDouble() * 180);
        c.drawLine(at, at + const Offset(.6, 0), p);
      }
    }
    // Fold and paper seam along the spine.
    p.color = Colors.black38;
    c.drawLine(const Offset(5, 0), const Offset(5, 180), p);
    p.color = Colors.white12;
    c.drawLine(const Offset(6, 0), const Offset(6, 180), p);
    c.drawLine(const Offset(0, 2), const Offset(180, 2), p);
    const foil = Color(0xffe0d1b9);
    final title = TextPainter(
      text: TextSpan(
        text: const [
          'Last bus\nto Osu',
          'Sea\nglass',
          'Carefree',
          'Monkeys\nSpinning\nMonkeys'
        ][song.id],
        style: const TextStyle(
          color: foil,
          fontFamily: 'Newsreader',
          fontWeight: FontWeight.w500,
          height: .98,
        ),
      ),
      textScaler: TextScaler.linear(song.id < 2 ? 2.5 : 2),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 160);
    title.paint(c, const Offset(16, 24));
    title.dispose();
    p.color = foil;
    c.drawLine(const Offset(16, 145), const Offset(164, 145), p);
    final imprint = TextPainter(
      text: const TextSpan(
        text: 'KYRON     /     STEREO          33 RPM',
        style: TextStyle(
          color: foil,
          fontFamily: 'Inter',
          letterSpacing: .8,
        ),
      ),
      textScaler: const TextScaler.linear(.5),
      textDirection: TextDirection.ltr,
    )..layout();
    imprint.paint(c, const Offset(16, 153));
    imprint.dispose();
    c.restore();
    c.drawPath(
      paper,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .6
        ..color = Colors.white24,
    );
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

class _VinylPreviewState extends State<VinylPreview>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<int>(0);
  Duration _last = Duration.zero;
  double _extension = 0;
  bool _loading = false;
  bool _opening = false;
  double _start = 0;
  double _travel = 0;
  double _speed = 0;
  double _rotation = 0;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    _syncMotion();
  }

  void _syncMotion() {
    if (widget.listenOnly) return;
    final open = playing || _loading;
    if (_opening != open) {
      _opening = open;
      _start = _extension;
      _travel = 0;
    }
    if (_still) {
      _ticker.stop();
      _extension = _start = open ? 1 : 0;
      _travel = 1;
      _speed = 0;
    } else if (!_ticker.isActive && (open || _extension > 0 || _speed > 0)) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1000000;
    _last = elapsed;
    if (angle == null) {
      _travel += dt;
      if (!_opening) {
        final t = (_travel / .26).clamp(0.0, 1.0).toDouble();
        _extension = _start * (1 - Curves.easeInOut.transform(t));
      } else if (_travel < .20) {
        final t = Curves.easeOutQuad.transform(_travel / .20);
        _extension = _start + (1 - _start) * t;
      } else if (_travel < .38) {
        // One inward recoil of roughly eight logical pixels, then settle.
        final phase = (_travel - .20) / .18;
        _extension = 1.0 - .14 * math.pow(math.sin(math.pi * phase), 2);
      } else {
        _extension = 1;
      }
      final target = playing ? 1.0 : 0.0;
      _speed += (target - _speed).clamp(-dt * 5, dt * 6);
      _rotation = (_rotation + dt * _speed * 2 * math.pi / 1.8) % (2 * math.pi);
    }
    _frame.value++;
    if (!_opening && _extension == 0 && _speed == 0) _ticker.stop();
  }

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
    _loading = _opening = false;
    _extension = _speed = _rotation = 0;
    if (!widget.listenOnly) _ticker.stop();
  }

  void _watch() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 33), (_) => poll());
  }

  void toggle() {
    if (owner == this && _loading) {
      setState(stop);
      return;
    }
    if (owner == this && ready) {
      setState(() {
        playing = !playing;
        _syncMotion();
      });
      send('play', playing ? 1 : 0);
      if (playing) {
        _watch();
      } else {
        timer?.cancel();
        timer = null;
      }
      return;
    }
    final old = owner;
    if (old != null && old.mounted) old.setState(old.stop);
    owner = this;
    _loading = true;
    _syncMotion();
    send('load', widget.song.id);
    _watch();
    setState(() {});
  }

  @override
  void didUpdateWidget(VinylPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.song != widget.song) {
      stop();
    } else if (offset != oldWidget.clip.offset && owner == this && ready) {
      position = 0;
      send('offset', offset);
      if (playing) send('play', 1);
    }
  }

  void change(int seconds, bool show) {
    widget.onChanged
        ?.call(MusicClip(widget.song.id, offset: seconds, lyrics: show));
  }

  Future<void> poll() async {
    if (polling || angle != null || failed) return;
    final requested = widget.song;
    final session = timer;
    polling = true;
    try {
      final state = await _audio.invokeListMethod<Object>('state');
      if (!mounted ||
          owner != this ||
          requested != widget.song ||
          session != timer ||
          state == null ||
          angle != null) return;
      if (!ready && state[2] == true) {
        _loading = false;
        ready = playing = true;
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
        if (failed) _loading = false;
        if (failed || (ready && !playing)) timer?.cancel();
        _syncMotion();
      });
    } finally {
      polling = false;
    }
  }

  void release() {
    angle = null;
    send('release');
    if (owner == this && !playing) unawaited(poll());
  }

  @override
  void dispose() {
    stop();
    if (!widget.listenOnly) _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    if (widget.listenOnly) {
      return IconButton(
        tooltip: failed
            ? 'Audio unavailable'
            : playing
                ? 'Pause'
                : 'Preview',
        onPressed: MusicClip.enabled ? toggle : null,
        icon: Icon(failed
            ? Iconsax.info_circle_copy
            : playing
                ? Iconsax.pause_copy
                : Iconsax.play_copy),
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
              title: Text(song.title, style: _titleStyle),
              subtitle: Text(
                failed ? 'Audio unavailable' : '${song.artist} • 0:30',
                style: _artistStyle(context),
              ),
              trailing: widget.onChanged == null
                  ? null
                  : IconButton(
                      onPressed: () => widget.onChanged!(null),
                      tooltip: 'Remove music',
                      icon: const Icon(Iconsax.close_circle_copy)),
            ),
            LayoutBuilder(builder: (context, constraints) {
              final size = math.min(116.0, constraints.maxWidth / 1.56);
              double direction(Offset p) =>
                  (p - Offset(size / 2, size / 2)).direction;
              final disc = GestureDetector(
                onPanDown: ready && playing
                    ? (d) {
                        angle = direction(d.localPosition);
                        _speed = 0;
                        HapticFeedback.selectionClick();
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
                    final before = position;
                    position = (position + delta * _rate * 1.8 / (2 * math.pi))
                        .round()
                        .clamp(0, _length - 1)
                        .toInt();
                    final movement = (position - before) / (_rate * 1.8);
                    _rotation += movement * 2 * math.pi;
                    if (before != position &&
                        (position == 0 || position == _length - 1)) {
                      HapticFeedback.lightImpact();
                    }
                  });
                  send('seek', position);
                },
                onPanEnd: (_) => release(),
                onPanCancel: release,
                child: AnimatedBuilder(
                  animation: _frame,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: const _Pressing(),
                      foregroundPainter: _Record(song.ink),
                      size: Size.square(size),
                    ),
                  ),
                  builder: (context, disc) => Transform.rotate(
                    angle: _rotation,
                    child: disc,
                  ),
                ),
              );
              return SizedBox(
                width: size * 1.56,
                height: size,
                child: Stack(clipBehavior: Clip.none, children: [
                  AnimatedBuilder(
                    animation: _frame,
                    child: disc,
                    builder: (context, child) {
                      final amount = _extension;
                      return Transform.translate(
                        key: const ValueKey('vinyl-travel'),
                        offset: Offset(size * (.07 + .49 * amount), 0),
                        child: child,
                      );
                    },
                  ),
                  RepaintBoundary(child: _Sleeve(song, size)),
                ]),
              );
            }),
            if (lyrics && line != null)
              Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: AnimatedSwitcher(
                    duration: Duration(milliseconds: _still ? 0 : 180),
                    layoutBuilder: (current, previous) =>
                        current ?? const SizedBox.shrink(),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, .22),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Text(line,
                        key: ValueKey(line),
                        style: Theme.of(context).textTheme.titleMedium),
                  )),
            Row(children: [
              IconButton(
                tooltip: playing ? 'Pause' : 'Play',
                onPressed: MusicClip.enabled ? toggle : null,
                icon: AnimatedSwitcher(
                  duration: Duration(milliseconds: _still ? 0 : 160),
                  child: Icon(
                    playing ? Iconsax.pause_copy : Iconsax.play_copy,
                    key: ValueKey(playing),
                  ),
                ),
              ),
              Expanded(
                child: KyronProgressBar(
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
              Column(children: [
                Text('Clip  ${_clock(offset)} – ${_clock(offset + 30)}'),
                Stack(alignment: Alignment.center, children: [
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: SizedBox(
                          width: double.infinity,
                          height: 36,
                          child: CustomPaint(
                              painter: _Wave(song, offset, scheme.onSurface)))),
                  Slider(
                    activeColor: Colors.transparent,
                    inactiveColor: Colors.transparent,
                    thumbColor: scheme.onSurface,
                    value: offset.toDouble(),
                    max: song.limit.toDouble(),
                    divisions: song.limit,
                    onChanged: (v) => change(v.round(), lyrics),
                  )
                ])
              ]),
            if (song.id >= 2)
              Text(
                  'Kevin MacLeod · incompetech.com/music/royalty-free/?isrc=${song.id == 2 ? "USUAN1400037" : "USUAN1400011"}\nCC BY 4.0 · creativecommons.org/licenses/by/4.0/\nMono excerpt · interactive scratching',
                  style: Theme.of(context).textTheme.labelSmall),
          ],
        ));
  }
}

String _clock(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, "0")}';

class _Wave extends CustomPainter {
  const _Wave(this.song, this.offset, this.color);
  final PreviewSong song;
  final int offset;
  final Color color;
  static const levels = [
    "cdd778687878bb97867777cebb77778689bc997868679eb786877779efb87787878fcb77686877bdeb8787787ced67777686",
    "ffedfffedeffeeeffedeffedeffedeffedeffedeffedfffedeffedeffedeffedeffedeffedeffedeffedfffedeffedeffede",
    "bbbcbadabccbcd9bdaccdcbbcbbaccccddcebdeebccdcebdddcbcbcbacdbbcbbadbdfaccbcdccdf88a98b8aab89b8aa89a64",
    "8999cc9a9889898969747879ace9a9996989977955876765677765568babbbbbacbbdadeeeccdeeefbcdded9ddbbefbdcdee"
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width / 160;
    final bars = levels[song.id];
    for (int i = 0; i < bars.length; i++) {
      final t = (i + .5) / bars.length;
      final time = t * (song.limit + 30);
      final x = t * size.width;
      final h = int.parse(bars[i], radix: 16) * size.height / 32;
      p.color = time >= offset && time < offset + 30
          ? color
          : color.withValues(alpha: .24);
      canvas.drawLine(
          Offset(x, size.height / 2 - h), Offset(x, size.height / 2 + h), p);
    }
  }

  @override
  bool shouldRepaint(_Wave old) =>
      old.offset != offset || old.song != song || old.color != color;
}

// Paint the grooves, glints and paper label on the same rotating surface.
class _Pressing extends CustomPainter {
  const _Pressing();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final p = Paint()..color = const Color(0xff09090a);
    canvas.drawCircle(center, r, p);
    p.style = PaintingStyle.stroke;
    p.strokeWidth = r / 140;
    p.color = const Color(0xff505052);
    canvas.drawCircle(center, r * .99, p);
    final rng = math.Random(31);
    for (var i = 48; i < 136; i++) {
      final radius = r * i / 140;
      final gap = i == 63 || i == 91 || i == 116;
      final opacity = gap ? .01 : rng.nextDouble() * .1;
      p.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(center, radius, p);
      if (gap) continue;
      final band = Rect.fromCircle(center: center, radius: radius);
      final sheen = .08 + rng.nextDouble() * .14;
      for (final axis in [-.87, .48, 2.27, 3.62]) {
        for (var j = 1; j <= 5; j++) {
          final width = j * (axis < 0 ? .075 : .052);
          final strength = axis == .48 || axis == 3.62 ? .58 : 1.0;
          p.color = Colors.white.withValues(alpha: strength * sheen / (j + 1));
          canvas.drawArc(band, axis - width, width * 2, false, p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Pressing oldDelegate) => false;
}

class _Record extends CustomPainter {
  const _Record(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final p = Paint()..color = ink;
    canvas.drawCircle(center, r * .292, p);
    p.style = PaintingStyle.stroke;
    p.strokeWidth = .5;
    p.color = Colors.white38;
    canvas.drawCircle(center, r * .275, p);
    canvas.drawCircle(center, r * .115, p);
    p.color = Colors.white70;
    for (var i = 0; i < 4; i++) {
      final y = r * (.16 + i * .021);
      final x = r * (.12 - i * .012);
      canvas.drawLine(center + Offset(-x, y), center + Offset(x, y), p);
    }
    p.style = PaintingStyle.fill;
    p.color = const Color(0xffe7d8bd);
    canvas.drawCircle(center - Offset(0, r * .19), r * .045, p);
    p.color = Colors.black;
    canvas.drawCircle(center, r * .026, p);
  }

  @override
  bool shouldRepaint(_Record oldDelegate) => ink != oldDelegate.ink;
}
