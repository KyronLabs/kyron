import 'package:kyron_app/services/music_delivery.dart';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:kyron_app/providers/api_client_provider.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/widgets/vinyl_preview.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  test('hosted audio only accepts bounded, pinned files on the registered host',
      () {
    final row = <String, dynamic>{
      'provider': 'commons',
      'sha1': 'b' * 40,
      'bytes': 1024,
      'url': 'https://upload.wikimedia.org/wikipedia/commons/a/ab/test.ogg'
    };
    expect(MusicDelivery.parse(row), isNotNull);
    for (final change in [
      {'provider': 'archive'},
      {'bytes': 8388609},
      {'sha1': ''},
      {
        'url':
            'https://upload.wikimedia.org.example.org/wikipedia/commons/x.ogg'
      },
      {'url': 'https://user@upload.wikimedia.org/wikipedia/commons/x.ogg'}
    ]) {
      expect(MusicDelivery.parse({...row, ...change}), isNull);
    }
  });
  testWidgets(
      'a saved Commons attachment never resolves as a local song with the same ID',
      (tester) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    final api = ApiClient()..dio.interceptors.clear();
    final paths = <String>[];
    api.dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      paths.add(request.path);
      handler.resolve(Response<dynamic>(
          requestOptions: request,
          statusCode: 200,
          data: <String, dynamic>{
            'provider': 'commons',
            'id': 101,
            'title': 'Hosted recording',
            'artist': 'Artist',
            'credit': 'Credit',
            'waveform': '',
            'lrc': '',
            'limit': 0
          }));
    }));
    await tester.pumpWidget(ProviderScope(
        overrides: [apiClientProvider.overrideWithValue(api)],
        child: MaterialApp(
            home: Scaffold(
                body: VinylPreview(
                    clip: const MusicClip(101, provider: MusicProvider.commons),
                    onChanged: (_) {})))));
    await tester.pumpAndSettle();
    expect(paths, ['/feed/music/providers/commons/101']);
    expect(find.text('Hosted recording'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('preview shows loading then tracks playback and pause',
      (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('so.kyron.app/vinyl'), (call) async {
      if (call.method == 'state') return [360000, true, true, false];
      return null;
    });
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
      body: VinylPreview(clip: MusicClip(4), listenOnly: true),
    )));
    await tester.tap(find.byTooltip('Preview'));
    await tester.pump();
    final ring = find.byType(CircularProgressIndicator);
    expect(tester.widget<CircularProgressIndicator>(ring).value, isNull);
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pump();
    expect(tester.widget<CircularProgressIndicator>(ring).value, .5);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.byTooltip('Preview'), findsOneWidget);
    expect(tester.widget<CircularProgressIndicator>(ring).value, .5);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('remote post fetches only metadata until tapped', (tester) async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    final api = ApiClient()..dio.interceptors.clear();
    final paths = <String>[];
    api.dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      paths.add(request.path);
      handler.resolve(Response<dynamic>(
        requestOptions: request,
        statusCode: 200,
        data: request.path.endsWith('/audio')
            ? Uint8List(2880000)
            : <dynamic>[
                {
                  'id': 101,
                  'title': 'Test song',
                  'artist': 'Test artist',
                  'credit': 'Test credit',
                  'waveform': 'a' * 100,
                  'lrc': '[00:00]Hello',
                }
              ],
      ));
    }));
    var bytes = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('so.kyron.app/vinyl'), (call) async {
      if (call.method == 'remote') bytes = (call.arguments as Uint8List).length;
      if (call.method == 'state') return [0, true, true, false];
      return null;
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [apiClientProvider.overrideWithValue(api)],
      child: const MaterialApp(
        home: Scaffold(
          body: VinylPreview(clip: MusicClip(101, lyrics: true)),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(paths, ['/feed/music']);
    expect(find.text('Test song'), findsOneWidget);
    expect(find.text('Test credit'), findsOneWidget);
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(paths.last, '/feed/music/101/audio');
    expect(bytes, 2880000);
    expect(find.byTooltip('Pause'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
