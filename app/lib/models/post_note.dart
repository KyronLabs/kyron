/// A note belongs to its post, including in the draft and retry queue.
class PostNote {
  static const papers = [
    'classic',
    'sticky',
    'stationery',
    'aurora',
    'sunset',
    'midnight',
  ];

  final String title;
  final String body;
  final String paper;

  const PostNote({
    this.title = '',
    required this.body,
    this.paper = 'classic',
  });

  String get summary => title.trim().isEmpty ? body.trim() : title;

  Map<String, String> toJson() => {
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
      paper: papers.contains(value['paper'])
          ? value['paper'] as String
          : 'classic',
    );
  }
}
