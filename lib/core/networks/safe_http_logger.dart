import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

/// Request logging for development, which must never reach a shipped build.
///
/// `PrettyDioLogger` writes with `print`, and `print` is not stripped from a
/// release binary: whatever it logs is readable in the device's system log by
/// anyone who plugs the phone in. It used to be installed unconditionally with
/// headers on, so production printed the `Authorization` bearer token on every
/// request and both session cookies on every login.
///
/// Two independent rules now apply:
///
/// - outside a debug build, [create] returns null and nothing is installed;
/// - inside one, headers are never printed, and a call to an endpoint that
///   carries a credential is not logged at all.
class SafeHttpLogger {
  SafeHttpLogger._();

  /// Path fragments whose request or response body holds a password, a
  /// one-time code or a token.
  static const _credentialPaths = <String>[
    '/auth/',
    '/change-password',
    '/spotify/connect',
    'fcm-token',
  ];

  static Interceptor? create({
    bool enabled = kDebugMode,
    void Function(Object object) logPrint = _debugPrint,
  }) {
    if (!enabled) return null;
    return PrettyDioLogger(
      requestBody: true,
      requestHeader: false,
      responseHeader: false,
      logPrint: logPrint,
      filter: (options, _) => !carriesCredentials(options),
    );
  }

  @visibleForTesting
  static bool carriesCredentials(RequestOptions options) {
    final path = options.uri.path;
    // Deleting the account re-sends the password to `/users/me`, a path that is
    // otherwise an ordinary profile read.
    if (options.method == 'DELETE' && path.endsWith('/users/me')) return true;
    return _credentialPaths.any(path.contains);
  }

  static void _debugPrint(Object object) => debugPrint(object.toString());
}
