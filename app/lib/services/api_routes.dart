import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/supabase_config.dart';

class ApiRoutes {
  ApiRoutes({this.load, this.probe});
  final Future<List<String>> Function()? load;
  final Future<bool> Function(String)? probe;
  static final live = ApiRoutes();
  final current = ValueNotifier<String>(SupabaseConfig.apiOrigin);
  static const project = SupabaseConfig.url;
  static const key = 'api.routes.v1.$project';
  static const storage = FlutterSecureStorage();
  final _client = Dio(BaseOptions(
      followRedirects: false,
      connectTimeout: const Duration(seconds: 4),
      receiveTimeout: const Duration(seconds: 4)));
  List<String> _approved = [SupabaseConfig.apiOrigin];
  Future<void>? _busy;
  DateTime? _lastFailure;
  Timer? _timer;

  // The project allowlist and live issuer check still apply to every new host.
  static bool environmentAllows(String origin, String issuer) {
    const production = 'https://zgzvclssemsyctstwgod.supabase.co';
    final name = Uri.parse(origin).host;
    if (name.startsWith('kyron-play-test-')) return issuer != production;
    if (name == 'kyron-47r6.onrender.com' || name == 'kyron-baxz.onrender.com')
      return issuer == production;
    return true;
  }

  static List<String> parse(Object? value) {
    if (value is! Map || value['project_origin'] != project) return [];
    final rows = value['origins'];
    if (rows is! List || rows.isEmpty || rows.length > 4) return [];
    final result = <String>[];
    for (final host in rows) {
      if (host is! String ||
          host.length > 261 ||
          !RegExp(r'^https://(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$')
              .hasMatch(host) ||
          host.endsWith('.local') ||
          host.endsWith('.localhost') ||
          host.endsWith('.internal') ||
          !environmentAllows(host, project)) return [];
      if (!result.contains(host)) result.add(host);
    }
    return result;
  }

  Future<void> start() async {
    try {
      final raw = await storage
          .read(key: key)
          .timeout(const Duration(milliseconds: 500));
      if (raw != null) {
        final row = jsonDecode(raw) as Map;
        final origins = parse(row);
        final age =
            DateTime.now().millisecondsSinceEpoch - (row['saved'] as int);
        if (origins.isNotEmpty && age >= 0 && age < 86400000) {
          _approved = origins;
          current.value = origins.first;
        }
      }
    } catch (_) {}
    _timer?.cancel();
    _timer =
        Timer.periodic(const Duration(minutes: 5), (_) => unawaited(refresh()));
    await refresh().timeout(const Duration(seconds: 2), onTimeout: () {});
  }

  Future<void> refresh([String? failed]) {
    final running = _busy;
    if (running != null) {
      if (failed == null) return running;
      // A successful health check can coexist with a failing API endpoint.
      // Re-evaluate the exclusion after the current selection has settled.
      return running.then((_) =>
          current.value == failed ? refresh(failed) : Future<void>.value());
    }
    if (failed != null) {
      if (current.value != failed ||
          (_lastFailure != null &&
              DateTime.now().difference(_lastFailure!) <
                  const Duration(seconds: 15))) return Future.value();
      _lastFailure = DateTime.now();
    }
    return _busy = _update(failed).whenComplete(() => _busy = null);
  }

  Future<bool> _check(String origin) async {
    try {
      final response = await _client
          .get<Map>('$origin/health?routing=1')
          .timeout(const Duration(seconds: 4));
      final body = response.data;
      return body?['status'] == 'ok' &&
          body?['database'] == 'reachable' &&
          body?['issuer'] == '$project/auth/v1';
    } catch (_) {
      return false;
    }
  }

  Future<List<String>> _load() async {
    final res = await _client.get<List>('$project/rest/v1/kyron_api_routes',
        options: Options(headers: {'apikey': SupabaseConfig.anonKey}),
        queryParameters: {
          'select': 'project_origin,origins',
          'project_origin': 'eq.$project'
        }).timeout(const Duration(seconds: 3));
    return parse(res.data?.single);
  }

  Future<void> _update(String? failed) async {
    var fresh = false;
    try {
      final routes = await (load ?? _load)();
      if (routes.isNotEmpty) {
        _approved = routes;
        fresh = true;
      }
    } catch (_) {}
    final previous = current.value;
    if (!_approved.contains(previous)) {
      current.value = '';
      if (load == null) {
        try {
          await storage
              .delete(key: key)
              .timeout(const Duration(milliseconds: 500));
        } catch (_) {}
      }
    }
    final choices = _approved.where((s) => s != failed).toList();
    if (choices.isEmpty) return;
    if (choices.first == previous &&
        previous == SupabaseConfig.apiOrigin &&
        choices.length == 1) return;
    // Avoid waking a sleeping standby when the primary is healthy.
    for (final winner in choices) {
      if (!await (probe ?? _check)(winner)) continue;
      current.value = winner;
      if (fresh && load == null) {
        try {
          await storage
              .write(
                  key: key,
                  value: jsonEncode({
                    'project_origin': project,
                    'origins': [winner, ..._approved.where((o) => o != winner)],
                    'saved': DateTime.now().millisecondsSinceEpoch
                  }))
              .timeout(const Duration(seconds: 1));
        } catch (_) {}
      }
      return;
    }
  }

  bool accepts(String origin) => _approved.contains(origin);
}
