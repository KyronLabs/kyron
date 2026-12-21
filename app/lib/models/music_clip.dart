import 'package:flutter/foundation.dart';

enum MusicProvider {
  commons('v4', 'upload.wikimedia.org', '/wikipedia/commons/'),
  duru('v5', 'raw.githubusercontent.com',
      '/uncle-sheepsky/duru-ai-cc0-bgm/21f08fd3e3e63454e6993666ae48a45ab7db60cc/mp3/'),
  vk('v6', String.fromEnvironment('KYRON_VK_HOST'),
      '/storage/v1/object/sign/kyron-vinyl/');

  const MusicProvider(this.version, this.host, this.path);
  final String version, host, path;
  String get endpoint => '/feed/music/providers/$name';
  static MusicProvider? named(Object? key) =>
      values.where((p) => p.name == key).firstOrNull;
}

/// An immutable recording ID, never a URL or user-supplied audio.
class MusicClip {
  const MusicClip(
    this.track, {
    this.offset = 0,
    this.lyrics = false,
    this.provider,
  });

  static const catalogue = bool.fromEnvironment('KYRON_MUSIC_CATALOGUE');
  static const preview = bool.fromEnvironment('KYRON_MUSIC_PREVIEW');

  static bool get enabled =>
      catalogue != preview &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android;

  final int track;
  final int offset;
  final bool lyrics;
  final MusicProvider? provider;

  bool get remote => provider != null || track >= 100;
  String toJson() {
    if (provider == MusicProvider.vk)
      return 'v6:$track:$offset:${lyrics ? 1 : 0}';
    if (provider != null) return '${provider!.version}:$track:$offset';
    return remote
        ? 'v3:$track:$offset:${lyrics ? 1 : 0}'
        : 'v${track < 2 ? 1 : 2}:$track:$offset:${lyrics ? 1 : 0}';
  }

  static const limits = [15, 15, 175, 95, 12];

  static MusicClip? read(Object? value) {
    if (value is String && !(catalogue && preview)) {
      final vk = RegExp(r'^v6:([1-9][0-9]{3,7}):([0-9]|[12][0-9]|30):([01])$')
          .firstMatch(value);
      if (vk != null)
        return MusicClip(int.parse(vk[1]!),
            offset: int.parse(vk[2]!),
            lyrics: vk[3] == '1',
            provider: MusicProvider.vk);
      final duru = RegExp(r'^v5:(11[5-9]|12[0-4]):([0-9]|[12][0-9]|30)$')
          .firstMatch(value);
      if (duru != null)
        return MusicClip(int.parse(duru[1]!),
            offset: int.parse(duru[2]!), provider: MusicProvider.duru);
      final commons = RegExp(r'^v4:([1-9][0-9]{2,9}):([0-9]|[12][0-9]|30)$')
          .firstMatch(value);
      if (commons != null)
        return MusicClip(int.parse(commons[1]!),
            offset: int.parse(commons[2]!), provider: MusicProvider.commons);
      final remote =
          RegExp(r'^v3:([1-9][0-9]{2,7}):([0-9]|[12][0-9]|30):([01])$')
              .firstMatch(value);
      if (remote != null)
        return MusicClip(int.parse(remote[1]!),
            offset: int.parse(remote[2]!), lyrics: remote[3] == '1');
    }
    if (value is! String ||
        !RegExp(r'^v[12]:[0-4]:(0|[1-9][0-9]{0,2}):[01]$').hasMatch(value))
      return null;
    final fields = value.split(':');
    final id = int.parse(fields[1]);
    if (catalogue && (preview || id != 4)) return null;
    if (fields[0] != (id < 2 ? 'v1' : 'v2') ||
        int.parse(fields[2]) > limits[id] ||
        (id != 0 && id != 4 && fields[3] == '1')) return null;
    return MusicClip(int.parse(fields[1]),
        offset: int.parse(fields[2]), lyrics: fields[3] == '1');
  }
}
