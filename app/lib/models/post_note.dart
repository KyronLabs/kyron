/// A note belongs to its post, including in the draft and retry queue.
class PostNote {
  static const papers = ['graphite', 'pine', 'lemon', 'cream'];
  static const supported = [
    ...papers,
    'classic',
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
    this.paper = 'graphite',
    this.format = const [],
  });

  String get summary => title.trim().isEmpty ? body.trim() : title;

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
    );
  }
}
