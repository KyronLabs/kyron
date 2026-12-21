import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:kyron_app/services/music_delivery.dart';

void main() {
  test('DURU selections keep their provider and reject lyrics', () {
    for (var id = 115; id <= 124; id++) {
      final selection = 'v5:$id:30';
      final clip = MusicClip.read(selection)!;
      expect(clip.provider, MusicProvider.duru);
      expect(clip.toJson(), selection);
    }
    for (final invalid in ['v5:114:0', 'v5:125:0', 'v5:115:31', 'v5:115:0:1']) {
      expect(MusicClip.read(invalid), isNull);
    }
  });

  test('DURU requires a pinned revision and SHA-256', () {
    final provider = MusicProvider.duru;
    final row = {
      'provider': provider.name,
      'url': 'https://${provider.host}${provider.path}duru-ai-ep2-music.mp3',
      'sha256': 'a' * 64,
      'bytes': 4802394,
    };
    expect(MusicDelivery.parse(row), isNotNull);
    expect(MusicDelivery.parse({...row, 'sha256': 'b' * 40}), isNull);
    final other = 'https://raw.githubusercontent.com/main/file.mp3';
    expect(MusicDelivery.parse({...row, 'url': other}), isNull);
  });
}
