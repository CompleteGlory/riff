import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/networks/safe_http_logger.dart';

/// See safe_http_logger_test.md for what this covers and why.

class _FakeAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    return ResponseBody.fromString(
      '{"accessToken":"BODY_SECRET","ok":"visible"}',
      200,
      headers: {
        'content-type': ['application/json'],
        'set-cookie': ['AccessToken=COOKIE_SECRET; Path=/'],
      },
    );
  }
}

void main() {
  late List<String> log;

  Future<void> send(String method, String path, {Object? data}) async {
    final dio = Dio(BaseOptions(
      baseUrl: 'https://example.test',
      headers: {
        'Authorization': 'Bearer HEADER_SECRET',
        'Cookie': 'AccessToken=HEADER_SECRET',
      },
    ))
      ..httpClientAdapter = _FakeAdapter()
      ..interceptors.add(SafeHttpLogger.create(
        enabled: true,
        logPrint: (o) => log.add(o.toString()),
      )!);
    await dio.request<dynamic>(path,
        data: data, options: Options(method: method));
  }

  setUp(() => log = []);

  test('installs nothing outside a debug build', () {
    expect(SafeHttpLogger.create(enabled: false), isNull);
  });

  test('never prints the bearer token or the session cookies', () async {
    await send('GET', '/api/posts');

    final output = log.join('\n');
    expect(output, contains('visible'), reason: 'ordinary calls are logged');
    expect(output, isNot(contains('HEADER_SECRET')));
    expect(output, isNot(contains('COOKIE_SECRET')));
  });

  for (final (method, path) in [
    ('POST', '/api/auth/log-in'),
    ('POST', '/api/auth/refresh'),
    ('POST', '/api/auth/reset-password'),
    ('POST', '/api/admin/auth/log-in'),
    ('PATCH', '/api/users/me/change-password'),
    ('POST', '/api/users/me/spotify/connect'),
    ('POST', '/api/users/me/fcm-token'),
    ('DELETE', '/api/users/me'),
  ]) {
    test('$method $path is not logged at all', () async {
      await send(method, path, data: {'password': 'REQUEST_SECRET'});
      expect(log, isEmpty);
    });
  }
}
