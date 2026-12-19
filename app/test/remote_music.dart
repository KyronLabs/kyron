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
