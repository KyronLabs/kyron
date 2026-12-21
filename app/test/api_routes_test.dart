import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/services/api_routes.dart';

void main() {
  const a = 'https://one.example.org';
  const b = 'https://two.example.org';
  test('accepts only ordered HTTPS origins scoped to this Supabase project',
      () {
    List<String> parse(String url) => ApiRoutes.parse({
          'project_origin': ApiRoutes.project,
          'origins': [url]
        });
    expect(parse(a), [a]);
    for (final bad in [
      'http://x.org',
      'https://x.org/',
      'https://x.org?q=1',
      'https://user@x.org',
      'https://127.0.0.1',
      'https://x.org:443',
      'https://x.org#y',
      'https://x.org/a'
    ]) {
      expect(parse(bad), isEmpty);
    }
    expect(
        ApiRoutes.parse({
          'project_origin': 'https://other.supabase.co',
          'origins': [a]
        }),
        isEmpty);
  });
  test('prioritizes primary, fails over once and restores it after recovery',
      () async {
    final routes =
        ApiRoutes(load: () async => [a, b], probe: (_) async => true);
    await routes.refresh();
    expect(routes.current.value, a);
    await Future.wait([routes.refresh(a), routes.refresh(a)]);
    expect(routes.current.value, b);
    await routes.refresh();
    expect(routes.current.value, a);
  });
  test('revoked host is removed even when replacement is down', () async {
    var active = a;
    final routes =
        ApiRoutes(load: () async => [active], probe: (o) async => o == a);
    await routes.refresh();
    active = b;
    await routes.refresh();
    expect(routes.current.value, isEmpty);
    expect(routes.accepts(a), isFalse);
  });
}
