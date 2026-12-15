import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' as audio;
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/widgets/action_button.dart';
import 'package:kyron_app/widgets/create_post/voice_recorder_sheet.dart';
import 'package:kyron_app/widgets/kyron_toggle.dart';
import 'package:kyron_app/widgets/voice_waveform.dart';
import 'package:record/record.dart';

class _Recorder extends Fake implements AudioRecorder {
  final calls = <String>[];

  @override
  Future<bool> hasPermission({bool request = true}) async => true;

  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    calls.add('start');
  }

  @override
  Stream<Amplitude> onAmplitudeChanged(Duration interval) =>
      Stream.value(Amplitude(current: -20, max: -10));

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> resume() async => calls.add('resume');

  @override
  Future<String?> stop() async {
    calls.add('stop');
    return 'sample.m4a';
  }

  @override
  Future<void> dispose() async {}
}

class _Player extends Fake implements audio.AudioPlayer {
  String? loaded;
  bool played = false;

  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Stream<audio.PlayerState> get playerStateStream => const Stream.empty();

  @override
  Duration get duration => const Duration(seconds: 3);

  @override
  bool get playing => played;

  @override
  audio.ProcessingState get processingState => audio.ProcessingState.ready;

  @override
  Future<Duration?> setFilePath(String filePath,
      {Duration? initialPosition, bool preload = true, dynamic tag}) async {
    loaded = filePath;
    return duration;
  }

  @override
  Future<void> play() async => played = true;

  @override
  Future<void> dispose() async {}
}

void main() {
  for (final chat in [false, true]) {
    testWidgets('pause, resume, preview and ${chat ? "send" : "attach"}',
        (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final recorder = _Recorder();
      final player = _Player();
      final once = ValueNotifier(false);
      addTearDown(once.dispose);
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final result = VoiceRecorderSheet.show(
        tester.element(find.byType(Scaffold)),
        forMessage: chat,
        viewOnce: chat ? once : null,
        recorder: recorder,
        player: player,
        temporaryDirectory: () async => Directory('.'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      if (!chat) {
        expect(recorder.calls, isEmpty);
        await tester.tap(find.byType(ActionButton));
        await tester.pump();
      }
      await tester.pump();
      expect(find.byType(LiveWaveform), findsOneWidget);
      await tester.tap(find.text('Pause'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Continue'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(LiveWaveform), findsOneWidget);
      await tester.tap(find.text('Stop'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(recorder.calls, ['start', 'pause', 'resume', 'stop']);
      expect(player.loaded, 'sample.m4a');
      expect(find.byType(VoiceWaveform), findsOneWidget);
      await tester.tap(find.byTooltip('Play'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(player.played, isTrue);
      if (chat) {
        await tester.tap(find.byType(KyronToggle));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(once.value, isTrue);
      } else {
        expect(find.byType(KyronToggle), findsNothing);
      }
      await tester.tap(find.byType(ActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final media = await result;
      expect(media?.kind, MediaKind.voice);
      expect(media?.path, 'sample.m4a');
      expect(media?.waveform, isNotEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}
