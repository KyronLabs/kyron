import 'package:flutter/foundation.dart';

/// A reference to a bundled recording, never a URL or user-supplied audio.
class MusicClip {
  const MusicClip(this.track, {this.offset = 0, this.lyrics = false});

  static bool get enabled =>
      const bool.fromEnvironment('KYRON_MUSIC_PREVIEW') &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android;

  final int track;
  final int offset;
  final bool lyrics;

  String toJson() => 'v1:$track:$offset:${lyrics ? 1 : 0}';

  static MusicClip? read(Object? value) {
    if (value is! String ||
        !RegExp(r'^v1:(0:(?:[0-9]|1[0-5]):[01]|1:(?:[0-9]|1[0-5]):0)$')
            .hasMatch(value)) return null;
    final fields = value.split(':');
    return MusicClip(int.parse(fields[1]),
        offset: int.parse(fields[2]), lyrics: fields[3] == '1');
  }
}
