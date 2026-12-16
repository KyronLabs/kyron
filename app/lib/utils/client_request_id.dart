import 'dart:math';

final Random _random = Random.secure();

/// One send's own id, generated on the device.
///
/// Sent with a post or a reply so the server can recognise a repeat of the
/// same send as the same thing rather than a second one: a retry out of the
/// send path must never double-post. Random rather than derived from the
/// content, because two identical posts are two posts.
String clientRequestId() {
  final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
  // Version 4 and the variant bits, so what arrives is a UUID and not just
  // sixteen bytes in a trench coat.
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
