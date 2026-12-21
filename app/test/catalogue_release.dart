import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/music_clip.dart';
import 'package:kyron_app/widgets/vinyl_preview.dart';

void main() {
  test('public music excludes preview attachments and conflicting flags', () {
    expect(MusicClip.catalogue, isTrue);
    expect(MusicClip.enabled, !MusicClip.preview);
    for (final id in [0, 1, 2, 3]) {
      expect(MusicClip.read(MusicClip(id).toJson()), isNull);
    }
    final clip = MusicClip.read('v2:4:12:1');
    if (MusicClip.preview) {
      expect(clip, isNull);
      return;
    }
    expect(MusicClip.read('v3:100:30:0')?.toJson(), 'v3:100:30:0');
    expect(MusicClip.read('v3:100:31:0'), isNull);
    expect(clip!.toJson(), 'v2:4:12:1');
    expect(PreviewSong.songs[clip.track].timing, isNotNull);
    expect(MusicClip.read('v2:4:13:1'), isNull);
  });
}
