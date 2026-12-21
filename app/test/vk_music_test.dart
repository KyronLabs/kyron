import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:kyron_app/services/music_delivery.dart';

void main() {
  test('VK selections retain offset and lyric preference', () {
    expect(MusicClip.read('v6:1001:30:1')?.toJson(), 'v6:1001:30:1');
    expect(MusicClip.read('v6:1001:31:0'), isNull);
    expect(MusicClip.read('v6:1001:0'), isNull);
  });
  test('VK delivery requires a pinned host, object and signature', () {
    final p = MusicProvider.vk;
    final digest = 'a' * 64;
    final url = 'https://${p.host}${p.path}1001/$digest.mp3';
    final row = {
      'provider': 'vk',
      'sha256': digest,
      'id': 1001,
      'bytes': 720000,
      'url': '$url?token=value',
    };
    expect(MusicDelivery.parse(row) != null, p.host.isNotEmpty);
    expect(MusicDelivery.parse({...row, 'id': 1002}), isNull);
    expect(MusicDelivery.parse({...row, 'url': url}), isNull);
    expect(
      MusicDelivery.parse({...row, 'url': '$url?token=x&token=y'}),
      isNull,
    );
  });
}
