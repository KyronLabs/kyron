import 'dart:async';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/music_clip.dart';

/// Only trusted adapters can supply delivery hosts. Never share Kyron's
/// authenticated HTTP client or follow a redirect to a different host.
class MusicDelivery {
  const MusicDelivery._(this.url, this.size, this.digest);
  final String url;
  final int size;
  final String digest;

  static MusicDelivery? parse(Map row) {
    final provider = MusicProvider.named(row['provider']);
    if (provider == null) return null;
    final raw = row['url'];
    final uri = raw is String ? Uri.tryParse(raw) : null;
    final size = row['bytes'];
    final digest = row['sha1'];
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != provider.host ||
        uri.port != 443 ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        !uri.path.startsWith(provider.path) ||
        size is! int ||
        size < 1 ||
        size > 8388608 ||
        digest is! String ||
        !RegExp(r'^[0-9a-f]{40}$').hasMatch(digest)) return null;
    return MusicDelivery._(uri.toString(), size, digest);
  }

  static String _checksum(Uint8List data) => sha1.convert(data).toString();

  Future<Uint8List> fetch(CancelToken cancel) async {
    final client = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 12),
        followRedirects: false,
        headers: {
          'User-Agent': 'KyronMusic/1.0 (https://github.com/KyronLabs)'
        }));
    final timeout =
        Timer(const Duration(seconds: 30), () => client.close(force: true));
    try {
      final res = await client.get<ResponseBody>(url,
          options: Options(responseType: ResponseType.stream),
          cancelToken: cancel);
      final data = Uint8List(size);
      int at = 0;
      await for (final chunk in res.data!.stream) {
        if (cancel.isCancelled || at + chunk.length > size)
          throw const FormatException();
        data.setRange(at, at + chunk.length, chunk);
        at += chunk.length;
      }
      if (at != size || await compute(_checksum, data) != digest)
        throw const FormatException();
      return data;
    } finally {
      timeout.cancel();
      client.close(force: true);
    }
  }
}
