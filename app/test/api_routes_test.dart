import 'dart:async';
import 'package:kyron_app/services/realtime_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/services/api_routes.dart';

void main() {
  test('production and test deployments cannot exchange credentials', () {
    const prod = 'https://zgzvclssemsyctstwgod.supabase.co';
    const other = 'https://example.supabase.co';
    const live = 'https://kyron-baxz.onrender.com';
    const sandbox = 'https://kyron-play-test-api-77rm.onrender.com';
    expect(ApiRoutes.environmentAllows(live, prod), isTrue);
    expect(ApiRoutes.environmentAllows(live, other), isFalse);
    expect(ApiRoutes.environmentAllows(sandbox, prod), isFalse);
    expect(ApiRoutes.environmentAllows(sandbox, other), isTrue);
  });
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
  test('failure during refresh still excludes a healthy-looking origin',
      () async {
    final gate = Completer<void>();
    var loads = 0;
    final routes = ApiRoutes(
        load: () async {
          if (++loads == 2) await gate.future;
          return [a, b];
        },
        probe: (_) async => true);
    await routes.refresh();
    final periodic = routes.refresh();
    final failed = routes.refresh(a);
    final second = routes.refresh(a);
    gate.complete();
    await Future.wait([periodic, failed, second]);
    expect(routes.current.value, b);
    expect(loads, 3);
  });
  test('switching origins preserves background state and a stopped client',
      () async {
    final client = RealtimeClient(baseUrl: a)..setAway(true);
    await client.switchOrigin('');
    await client.switchOrigin(b);
    expect(client.baseUrl, b);
    expect(client.isAway, isTrue);
    expect(client.isConnected, isFalse);
    await client.dispose();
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
