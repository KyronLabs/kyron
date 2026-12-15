import '../../l10n/app_localizations.dart';

// lib/widgets/create_post/voice_recorder_sheet.dart
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:just_audio/just_audio.dart' as audio;
import 'package:kyron_design_system/kyron_design_system.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../models/post_media.dart';
import '../action_button.dart';
import '../kyron_toggle.dart';
import '../post_action_colors.dart';
import '../view_once.dart';
import '../voice_waveform.dart';
import '../app_sheet.dart';

/// Recording a voice post.
///
/// The waveform is sampled here, while the microphone is open, because that is
/// the only place the signal exists. Reading it back off the finished file
/// would mean decoding the audio again, and doing it on the server would mean
/// decoding every upload just to draw a picture of it.
class VoiceRecorderSheet {
  /// Opens the recorder and answers with the recording, or null if it was
  /// cancelled or never started.
  ///
  /// [forMessage] is the chat's voice note: it starts listening as soon as
  /// it opens, since the microphone button was the "start", and it ends in
  /// Send rather than Attach, since nothing else is going with it.
  ///
  /// [viewOnce], for a message, puts a switch over Send and holds what it
  /// was left at: a voice note that opens once and is deleted after.
  static Future<PendingMedia?> show(
    BuildContext context, {
    bool forMessage = false,
    ValueNotifier<bool>? viewOnce,
    AudioRecorder? recorder,
    audio.AudioPlayer? player,
    Future<Directory> Function()? temporaryDirectory,
  }) {
    return showAppSheet<PendingMedia>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => _Sheet(
        forMessage: forMessage,
        viewOnce: viewOnce,
        recorder: recorder,
        player: player,
        temporaryDirectory: temporaryDirectory ?? getTemporaryDirectory,
      ),
    );
  }
}

class _Sheet extends StatefulWidget {
  final bool forMessage;
  final ValueNotifier<bool>? viewOnce;

  final AudioRecorder? recorder;
  final audio.AudioPlayer? player;
  final Future<Directory> Function() temporaryDirectory;

  const _Sheet({
    required this.forMessage,
    required this.temporaryDirectory,
    this.viewOnce,
    this.recorder,
    this.player,
  });

  @override
  State<_Sheet> createState() => _SheetState();
}

enum _Stage { idle, recording, paused, recorded }

class _SheetState extends State<_Sheet> {
  late final _player = widget.player ?? audio.AudioPlayer();
  bool _busy = false;
  bool _loaded = false;

  Future<void> _run(Future<void> Function() task) async {
    if (_busy || !mounted) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await task();
    } catch (_) {
      if (mounted) {
        setState(() => _failure = AppLocalizations.of(context).tryAgain);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _togglePause() async {
    final pause = _stage == _Stage.recording;
    if (pause) {
      await _recorder.pause();
      _clockRun.stop();
    } else {
      await _recorder.resume();
      _clockRun.start();
    }
    if (!mounted) return;
    setState(() {
      _elapsed = _clockRun.elapsed;
      _stage = pause ? _Stage.paused : _Stage.recording;
    });
    unawaited(HapticFeedback.selectionClick());
  }

  Future<void> _loadPreview() async {
    await _player.setFilePath(_path!);
    _loaded = true;
  }

  Future<void> _preview() async {
    if (!_loaded) await _loadPreview();
    if (!mounted) return;
    if (_player.processingState == audio.ProcessingState.completed) {
      await _player.seek(Duration.zero);
    } else if (_player.playing) {
      await _player.pause();
      return;
    }
    if (mounted) {
      unawaited(_player.play().catchError((Object _) {
        if (mounted) {
          setState(() => _failure = AppLocalizations.of(context).tryAgain);
        }
      }));
    }
  }

  late final _recorder = widget.recorder ?? AudioRecorder();

  _Stage _stage = _Stage.idle;
  String? _path;
  String? _failure;

  /// Measured rather than counted. A periodic timer that fires late -- which
  /// they do, under load -- would otherwise leave the clock running slow, and
  /// the length recorded on the post with it.
  final Stopwatch _clockRun = Stopwatch();
  Duration _elapsed = Duration.zero;
  Timer? _ticker;
  StreamSubscription<Amplitude>? _amplitudes;

  /// Every loudness reading taken, 0-100, at full resolution.
  ///
  /// Kept whole rather than folded down as it goes: the live waveform scrolls
  /// through the tail of this, and halving it mid-recording made the row jump
  /// as every bar suddenly stood for twice as long. It is downsampled once, on
  /// the way out.
  final List<int> _samples = [];

  /// The longest a voice post may run. Matches the server's cap.
  static const _limit = Duration(minutes: 10);

  /// How often loudness is sampled. Ten a second is smooth enough to look
  /// alive without being more readings than the bar row can use.
  static const _sampleEvery = Duration(milliseconds: 100);

  /// A ceiling on readings held in memory, in case the platform delivers them
  /// faster than it was asked to. Ten minutes at the sample rate is six
  /// thousand; this is well past that and still nothing.
  static const _maxSamples = 20000;

  @override
  void initState() {
    super.initState();
    if (widget.forMessage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _stage == _Stage.idle) unawaited(_run(_start));
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    unawaited(_amplitudes?.cancel());
    unawaited(_player.dispose());
    unawaited(_recorder.dispose());
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _failure = null);

    final allowed = await _recorder.hasPermission();
    if (!mounted) return;
    if (!allowed) {
      setState(
        () => _failure = AppLocalizations.of(context).ui(
          'ui_voice_no_mic',
          'Kyron needs permission to use the microphone to record. You can grant it in your device settings.',
        ),
      );
      return;
    }

    final directory = await widget.temporaryDirectory();
    if (!mounted) return;
    final path =
        '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    try {
      await _recorder.start(
        // AAC in an m4a container: played by every browser and both phone
        // platforms without a transcode step on our side.
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 96000,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: path,
      );
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _failure = AppLocalizations.of(context)
            .ui('ui_voice_start_failed', 'Could not start recording: {error}')
            .replaceAll('{error}', '$error'),
      );
      return;
    }

    if (!mounted) return;
    _path = path;
    _samples.clear();
    _elapsed = Duration.zero;
    _clockRun
      ..reset()
      ..start();

    _amplitudes =
        _recorder.onAmplitudeChanged(_sampleEvery).listen(_onAmplitude);
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted || _stage != _Stage.recording) return;
      setState(() => _elapsed = _clockRun.elapsed);
      if (_elapsed >= _limit) unawaited(_run(_stop));
    });

    unawaited(HapticFeedback.heavyImpact());
    setState(() => _stage = _Stage.recording);
  }

  void _onAmplitude(Amplitude amplitude) {
    if (_stage != _Stage.recording) return;
    // `current` is decibels, roughly -60 (silence) to 0 (clipping). Mapped
    // onto 0-100 so the bars are a percentage of full height rather than a
    // negative number nobody can draw.
    final db = amplitude.current;
    final normalised = db.isFinite ? ((db + 60) / 60).clamp(0.0, 1.0) : 0.0;

    // Square-rooted, because loudness in decibels is logarithmic and a linear
    // mapping leaves ordinary speech as a barely visible ripple.
    final level = (math.sqrt(normalised) * 100).round();

    if (_samples.length >= _maxSamples) return;
    _samples.add(level);
    // Rebuilt on every reading, so the waveform knows a bar has arrived and
    // can time its scroll from it. The bars themselves are repainted on every
    // frame by the waveform's own ticker, not by this.
    if (mounted) setState(() {});
  }

  Future<void> _stop() async {
    _ticker?.cancel();
    _clockRun.stop();
    _elapsed = _clockRun.elapsed;
    // Meter cleanup must not delay finalizing the microphone recording.
    unawaited(_amplitudes?.cancel());
    _amplitudes = null;

    try {
      final path = await _recorder.stop();
      _path = path ?? _path;
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _failure = AppLocalizations.of(context)
            .ui(
              'ui_voice_finish_failed',
              'Could not finish the recording: {error}',
            )
            .replaceAll('{error}', '$error'),
      );
      return;
    }

    unawaited(HapticFeedback.lightImpact());
    if (!mounted) return;
    setState(() => _stage = _Stage.recorded);
    await _loadPreview();
  }

  Future<void> _discard() async {
    await _player.stop();
    _loaded = false;
    if (!mounted) return;
    final path = _path;
    _path = null;
    _clockRun
      ..stop()
      ..reset();
    setState(() {
      _stage = _Stage.idle;
      _elapsed = Duration.zero;
      _samples.clear();
    });
    // Deleted rather than left behind: a discarded recording is somebody's
    // voice sitting in a cache directory.
    if (path != null) {
      unawaited(File(path).delete().catchError((_) => File(path)));
    }
  }

  void _use() {
    final path = _path;
    if (path == null) return;
    Navigator.pop(
      context,
      PendingMedia(
        path: path,
        kind: MediaKind.voice,
        duration: _elapsed,
        waveform: VoiceWaveform.downsample(_samples, VoiceWaveform.maxBars),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = AppLocalizations.of(context);
    final chat = widget.forMessage;
    final ready = _stage == _Stage.recorded;
    final idle = _stage == _Stage.idle;
    final live = _stage == _Stage.recording;
    final title = switch (_stage) {
      _Stage.idle => chat
          ? strings.ui('ui_dm_voice', 'Record a voice note')
          : strings.ui('voice_record_post', 'Record a voice post'),
      _Stage.recording => strings.ui('voice_recording', 'Recording…'),
      _Stage.paused => chat
          ? strings.ui('ui_dm_quote_voice', 'Voice note')
          : strings.ui('create_voice_post', 'Voice post'),
      _Stage.recorded => chat
          ? strings.ui('voice_ready_send', 'Ready to send')
          : strings.ui('voice_ready_attach', 'Ready to attach'),
    };
    const red = PostActionColors.like;
    final ink = scheme.onSurface;
    final clock = TextStyle(
      color: ink,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget wave(Duration position) {
      final length = _player.duration ?? _elapsed;
      final progress = length.inMilliseconds == 0
          ? 0.0
          : (position.inMilliseconds / length.inMilliseconds).clamp(0.0, 1.0);
      return LayoutBuilder(builder: (context, bounds) {
        void seek(double x) {
          if (!_loaded || bounds.maxWidth <= 0) return;
          unawaited(
              _player.seek(length * (x / bounds.maxWidth).clamp(0.0, 1.0)));
        }

        if (idle) {
          return Center(
              child: Text(
            strings.ui('ui_voice_limit', 'Up to ten minutes.'),
            style: clock,
          ));
        }
        if (live) {
          return LiveWaveform(
            levels: _samples,
            sampleEvery: _sampleEvery,
            color: ink,
          );
        }
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: ready ? (d) => seek(d.localPosition.dx) : null,
          onHorizontalDragUpdate:
              ready ? (d) => seek(d.localPosition.dx) : null,
          child: Stack(fit: StackFit.expand, children: [
            VoiceWaveform(
              levels: VoiceWaveform.downsample(_samples, VoiceWaveform.maxBars),
              progress: ready ? progress : 1,
              color: ink,
              trackColor: ink.withValues(alpha: 0.32),
            ),
            if (ready)
              Align(
                alignment: Alignment(progress * 2 - 1, 0),
                child: Container(width: SpacingTokens.space2, color: red),
              ),
          ]),
        );
      });
    }

    final display = StreamBuilder<Duration>(
      stream: _player.positionStream,
      builder: (context, snapshot) {
        final position =
            ready && _loaded ? snapshot.data ?? Duration.zero : Duration.zero;
        if (chat) {
          return Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: kMinInteractiveDimension,
                  child: wave(position),
                ),
              ),
              const SizedBox(width: SpacingTokens.space12),
              Text(_clock(_elapsed), style: clock),
            ],
          );
        }
        return AspectRatio(
          aspectRatio: 16 / 9,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(RadiusTokens.radiusMd),
              color: scheme.surfaceContainerLow,
            ),
            child: Padding(
              padding: const EdgeInsets.all(SpacingTokens.space16),
              child: Column(children: [
                Expanded(child: wave(position)),
                const SizedBox(height: SpacingTokens.space12),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_clock(ready ? position : _elapsed), style: clock),
                      Text(_clock(ready ? _elapsed : _limit), style: clock),
                    ]),
              ]),
            ),
          ),
        );
      },
    );

    final onceLabel = strings.ui('ui_once_label', 'View once');
    final pauseLabel = strings.ui('ui_pause', 'Pause');

    Future<void> discardTake() async {
      if (!ready) {
        await _recorder.cancel();
        _ticker?.cancel();
        await _amplitudes?.cancel();
        _amplitudes = null;
      }
      if (mounted) await _discard();
    }

    final controls = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SpacingTokens.space8,
      runSpacing: SpacingTokens.space8,
      children: [
        if (!idle)
          ActionIconButton(
            tooltip: strings.literalrecordAgain,
            size: kMinInteractiveDimension,
            outlined: false,
            onPressed: _busy ? null : () => _run(discardTake),
            icon: Iconsax.trash_copy,
          ),
        if (ready)
          StreamBuilder<audio.PlayerState>(
            stream: _player.playerStateStream,
            builder: (context, state) {
              final playing = state.data?.playing == true &&
                  state.data?.processingState !=
                      audio.ProcessingState.completed;
              return ActionIconButton(
                size: kMinInteractiveDimension,
                filled: true,
                tooltip: playing ? pauseLabel : strings.ui('ui_play', 'Play'),
                onPressed: _busy ? null : () => _run(_preview),
                icon: playing ? Iconsax.pause : Iconsax.play,
              );
            },
          )
        else if (!idle)
          ActionButton(
            paddedTarget: true,
            label: live ? pauseLabel : strings.continueAction,
            icon: live ? Iconsax.pause : Iconsax.microphone_copy,
            kind: ActionButtonKind.outlined,
            onPressed: _busy ? null : () => _run(_togglePause),
          ),
        if (!idle && !ready)
          ActionButton(
            paddedTarget: true,
            label: strings.ui('voice_stop', 'Stop'),
            icon: Iconsax.stop,
            destructive: true,
            onPressed: _busy ? null : () => _run(_stop),
          ),
        if (ready)
          ActionButton(
            paddedTarget: true,
            label: chat ? strings.send : strings.ui('voice_attach', 'Attach'),
            icon: chat ? Iconsax.send_1 : Iconsax.tick_circle_copy,
            onPressed: _busy ? null : _use,
          ),
      ],
    );

    return PopScope(
      canPop: idle && !_busy,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            SpacingTokens.space20,
            0,
            SpacingTokens.space20,
            SpacingTokens.space24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: kMinInteractiveDimension,
                ),
                child: Row(
                  children: [
                    if (_stage == _Stage.paused) ...[
                      Icon(Iconsax.pause, semanticLabel: pauseLabel),
                      const SizedBox(width: SpacingTokens.space8),
                    ],
                    Expanded(
                      child: SheetTitle(title),
                    ),
                    if (idle || ready)
                      ActionIconButton(
                        tooltip: strings.cancel,
                        icon: Iconsax.close_circle_copy,
                        size: kMinInteractiveDimension,
                        outlined: false,
                        onPressed: _busy
                            ? null
                            : () => _run(() async {
                                  if (ready) await _discard();
                                  if (context.mounted) Navigator.pop(context);
                                }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: SpacingTokens.space16),
              display,
              if (_failure != null) ...[
                const SizedBox(height: SpacingTokens.space12),
                Text(_failure!, style: TextStyle(color: scheme.error)),
              ],
              if (ready && widget.viewOnce != null) ...[
                const SizedBox(height: SpacingTokens.space12),
                ValueListenableBuilder<bool>(
                  valueListenable: widget.viewOnce!,
                  builder: (context, once, _) => KyronSwitchTile(
                    tileKey: const ValueKey('voice-view-once'),
                    value: once,
                    onChanged: (on) => widget.viewOnce!.value = on,
                    secondary:
                        ViewOnceGlyph(spent: !once, color: scheme.primary),
                    title: onceLabel,
                    semanticsLabel: onceLabel,
                    subtitle: strings.ui(
                      'ui_once_hint',
                      'Opens once, then it is deleted from Kyron.',
                    ),
                  ),
                ),
              ],
              const SizedBox(height: SpacingTokens.space20),
              if (idle)
                ActionButton(
                  paddedTarget: true,
                  expand: true,
                  label: strings.literalstartRecording,
                  icon: Iconsax.microphone_copy,
                  onPressed: _busy ? null : () => _run(_start),
                )
              else
                controls,
            ],
          ),
        ),
      ),
    );
  }

  static String _clock(Duration d) {
    final minutes = d.inMinutes.toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
