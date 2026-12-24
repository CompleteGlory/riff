import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/networks/api_constants.dart';
import 'package:riff/core/networks/connectivity_service.dart';
import 'package:riff/core/networks/dio_factory.dart';
import 'package:riff/core/routing/navigation_service.dart';
import 'package:riff/core/services/session_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// See dio_factory_test.md.

class _AlwaysUnauthorized implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    '{"message":"Invalid or expired OTP","statusCode":401}',
    401,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late int sessionsEnded;
  late Dio dio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    SessionManager.resetInstanceForTest();
    ConnectivityService.resetInstanceForTest();
    NavigationService.readyTimeout = const Duration(milliseconds: 20);
    NavigationService.resetForTest();
    sessionsEnded = 0;
    SessionManager.instance.sleep = (_) async {};
    SessionManager.instance.sessionEndHooks.add(() async => sessionsEnded++);
    DioFactory.dio = null;
    dio = await DioFactory.getDio();
    dio.httpClientAdapter = _AlwaysUnauthorized();
  });

  tearDown(() {
    DioFactory.dio = null;
    NavigationService.readyTimeout = const Duration(seconds: 10);
    ConnectivityService.resetInstanceForTest();
  });

  for (final path in [
    ApiConstants.login,
    ApiConstants.signUp,
    ApiConstants.googleSignin,
    ApiConstants.appleSignin,
    ApiConstants.requestOtp,
    ApiConstants.verifyOtp,
    ApiConstants.resetPassword,
    ApiConstants.adminLogin,
  ]) {
    test('a 401 from $path is reported, not taken for a lost session', () async {
      await expectLater(
        dio.post(path, data: {}),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.data['message'],
            'message',
            'Invalid or expired OTP',
          ),
        ),
      );
      expect(sessionsEnded, 0);
    });
  }

  test('a 401 from anything else, with no session left, ends it', () async {
    await expectLater(
      dio.get(ApiConstants.changePassword),
      throwsA(isA<DioException>()),
    );
    expect(sessionsEnded, 1);
  });
}
