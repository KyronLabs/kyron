import 'dart:io';

import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/account_standing.dart';
import 'app_log.dart';
import 'api_routes.dart';
import 'read_backoff.dart';

class ApiClient {
  late final Dio dio;
  final _reads = ReadBackoff();

  /// Told whenever the API refuses a request because this account is
  /// suspended or banned, wherever in the app it was made. Set once at the
  /// top of the app (RestrictionGate); a client in a test leaves it null.
  static void Function(AccountRestriction restriction)? onRestricted;

  // 🔥 Routes that should NOT have Authorization header
  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: SupabaseConfig.apiOrigin,
        // Long enough to survive a cold start. The API is on a Render plan
        // that sleeps after a spell of inactivity, and the first request
        // afterwards waits for the container to come up rather than for the
        // server to think. At 20 s that request timed out and the app said it
        // could not reach Kyron, on a service that was merely asleep and
        // about to answer.
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    )..interceptors.add(
        InterceptorsWrapper(
          onRequest: _onRequest,
          onResponse: _onResponse,
          onError: _onError,
        ),
      );
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final routes = ApiRoutes.live;
    if (routes.current.value.isEmpty) {
      await routes.refresh('');
    }
    options.baseUrl = routes.current.value;
    options.followRedirects = false;
    if (routes.current.value.isEmpty ||
        !options.path.startsWith('/') ||
        options.path.startsWith('//') ||
        options.uri.origin != routes.current.value ||
        !routes.accepts(routes.current.value)) {
      return handler.reject(DioException(
          requestOptions: options, error: 'Unapproved API destination'));
    }
    if (options.method == 'GET' &&
        options.path != '/health' &&
        _reads.blocked(options.baseUrl)) {
      return handler.reject(DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Connection interrupted. Try again shortly.',
      ));
    }
    // Read the token off the live session rather than a stored copy: the
    // Supabase SDK refreshes in the background, so whatever it holds now is
    // current and a cached value could already be stale.
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers.remove('Authorization');
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  void _onResponse(Response<dynamic> res, ResponseInterceptorHandler handler) {
    _reads.reached(res.requestOptions.baseUrl);
    // Kept at info, and deliberately without any body: the log can be sent to
    // support, and a profile or a feed page is somebody's content.
    AppLog.instance.info(
      'api',
      '${res.requestOptions.method} ${res.requestOptions.path} '
          '-- ${res.statusCode}',
    );
    handler.next(res);
  }

  Future<void> _onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final req = err.requestOptions;
    if (CancelToken.isCancel(err)) return handler.next(err);
    if (err.response != null) {
      _reads.reached(req.baseUrl);
    } else if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.error is SocketException ||
        err.error is HandshakeException) {
      _reads.failed(req.baseUrl);
    }

    // Recorded so About > System log has something to show. It reported
    // "Nothing logged yet" no matter what went wrong, because the only things
    // that ever wrote to it were a failed post and a cache clear -- so the one
    // screen built for diagnosing a problem never saw any of them.
    AppLog.instance.error(
      'api',
      '${req.method} ${req.path} -- '
          '${err.response?.statusCode ?? err.type.name}'
          '${err.message == null ? '' : ': ${err.message}'}',
    );

    // Refused because of a suspension or a ban: nothing to retry, and not a
    // sign-in problem. Whoever made the request still hears the refusal;
    // the top of the app hears it too, and shows why.
    if (err.response?.statusCode == 403) {
      final restriction = AccountRestriction.fromResponse(err.response?.data);
      if (restriction != null) onRestricted?.call(restriction);
    }

    if (req.extra['failover'] != true &&
        !CancelToken.isCancel(err) &&
        (err.type == DioExceptionType.connectionError ||
            err.type == DioExceptionType.connectionTimeout ||
            err.type == DioExceptionType.receiveTimeout ||
            const [502, 503, 504].contains(err.response?.statusCode))) {
      final routes = ApiRoutes.live;
      final failed = req.baseUrl;
      await routes.refresh(failed);
      if (routes.current.value.isNotEmpty &&
          routes.current.value != failed &&
          req.method == 'GET' &&
          req.data == null &&
          req.cancelToken?.isCancelled != true) {
        req.extra['failover'] = true;
        try {
          return handler.resolve(await dio.fetch<dynamic>(req));
        } on DioException catch (second) {
          return handler.next(second);
        }
      }
    }

    // A 401 means the access token the SDK handed us was rejected. Ask Supabase
    // for a fresh session and replay the request once. Refresh itself is the
    // SDK's job -- this only covers the window where a token expired between
    // being attached and reaching the API.
    if (err.response?.statusCode == 401 && req.extra['retried'] != true) {
      try {
        final refreshed = await Supabase.instance.client.auth.refreshSession();
        final token = refreshed.session?.accessToken;
        if (token != null && token.isNotEmpty) {
          req.extra['retried'] = true;
          req.headers['Authorization'] = 'Bearer $token';
          final retryResponse = await dio.fetch(req);
          return handler.resolve(retryResponse);
        }
      } catch (_) {
        // Fall through: the session cannot be renewed, so the caller should see
        // the original 401 and route to sign-in.
      }
    }

    handler.next(err);
  }
}
