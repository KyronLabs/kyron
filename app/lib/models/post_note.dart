/// A note belongs to its post, including in the draft and retry queue.
class PostNote {
  static const papers = ['classic', 'graphite', 'pine', 'lemon', 'cream'];
  static const supported = [
    ...papers,
    'sticky',
    'stationery',
    'aurora',
    'sunset',
    'midnight',
  ];

  final List<int> format;
  final String title;
  final String body;
  final String paper;

  const PostNote({
    this.title = '',
    required this.body,
    this.paper = 'classic',
    this.format = const [],
  });

  String get summary => title.trim().isEmpty ? body.trim() : title;

  // Clip runs to the retained text in each independent UTF-16 range.
  PostNote trimmed() {
    final t = title.trim();
    final b = body.trim();
    if (t == title && b == body) return this;
    final titleStart = title.length - title.trimLeft().length;
    final bodyStart = body.length - body.trimLeft().length;
    final styles = <int>[format.firstOrNull ?? 0];
    for (var i = 1; i + 2 < format.length; i += 3) {
      final heading = format[i] < 161;
      final base = heading ? 0 : 161;
      final shift = heading ? titleStart : bodyStart;
      final limit = base + (heading ? t.length : b.length);
      final start = (format[i] - shift).clamp(base, limit);
      final end = (format[i + 1] - shift).clamp(base, limit);
      if (end > start) styles.addAll([start, end, format[i + 2]]);
    }
    return PostNote(
        title: t,
        body: b,
        paper: paper,
        format: styles.length == 1 && styles.first == 0 ? const [] : styles);
  }

  Map<String, dynamic> toJson() => {
        if (format.isNotEmpty) 'format': format,
        'title': title,
        'body': body,
        'paper': paper,
      };

  static PostNote? read(Object? value) {
    if (value is! Map || value['body'] is! String) return null;
    final body = value['body'] as String;
    if (body.trim().isEmpty && (value['title'] ?? '').toString().trim().isEmpty)
      return null;
    return PostNote(
      title: value['title'] is String ? value['title'] as String : '',
      body: body,
      format: value['format'] is List
          ? (value['format'] as List).whereType<int>().toList()
          : const [],
      paper: supported.contains(value['paper'])
          ? value['paper'] as String
          : 'classic',
    ).trimmed();
  }
}
