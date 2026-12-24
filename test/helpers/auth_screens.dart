import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/networks/api_error_model.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/features/auth/forgot_password/UI/enter_code_screen.dart';
import 'package:riff/features/auth/forgot_password/UI/forgot_password_screen.dart';
import 'package:riff/features/auth/forgot_password/UI/reset_password_screen.dart';
import 'package:riff/features/auth/forgot_password/UI/widgets/reset_password_bloc_listener.dart';
import 'package:riff/features/auth/forgot_password/data/models/request_otp_request_body.dart';
import 'package:riff/features/auth/forgot_password/data/models/verify_otp_request_body.dart';
import 'package:riff/features/auth/forgot_password/data/repos/forgot_pasword_repo.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_cubit.dart';
import 'package:riff/features/auth/login/UI/login_screen.dart';
import 'package:riff/features/auth/login/data/models/login_request_body.dart';
import 'package:riff/features/auth/login/data/models/login_response.dart';
import 'package:riff/features/auth/login/data/repos/login_repo.dart';
import 'package:riff/features/auth/login/logic/cubit/login_cubit.dart';
import 'package:riff/features/auth/new_user_onboarding/UI/new_user_onboarding_screen.dart';
import 'package:riff/features/auth/onboarding/onboarding_screen.dart';
import 'package:riff/features/auth/signup/UI/signup_screen.dart';
import 'package:riff/features/auth/signup/data/repos/signup_repo.dart';
import 'package:riff/features/auth/signup/logic/cubit/signup_cubit.dart';
import 'package:riff/features/auth/user-prefrences/genres_screen.dart';
import 'package:riff/features/auth/user-prefrences/instruments_screen.dart';
import 'package:riff/features/legal/privacy_policy_gate_screen.dart';

/// Every sign-in and setup screen on fakes, for tests that look at all of them.

/// Never answers, so a screen stays in its "working" state.
class StuckLoginRepo implements LoginRepo {
  @override
  Future<ApiResult<LoginResponse>> login(LoginRequestBody body) =>
      Completer<ApiResult<LoginResponse>>().future;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class NoSignupRepo implements SignupRepo {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeResetRepo implements ForgotPasswordRepo {
  FakeResetRepo({this.sendFails = false});

  final bool sendFails;
  String? verified;

  @override
  Future<ApiResult<String?>> requestOtp(RequestOtpRequestBody body) async =>
      sendFails
      ? ApiResult.failure(ApiErrorModel(message: 'x'))
      : const ApiResult.success(null);

  @override
  Future<ApiResult<String?>> verifyOtp(VerifyOtpRequestBody body) async {
    verified = body.otp;
    return ApiResult.failure(ApiErrorModel(message: 'Invalid OTP'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget loginScreen() => BlocProvider(
  create: (_) => LoginCubit(StuckLoginRepo()),
  child: const LoginScreen(),
);

Widget signupScreen() => MultiBlocProvider(
  providers: [
    BlocProvider(create: (_) => SignupCubit(NoSignupRepo(), StuckLoginRepo())),
    BlocProvider(create: (_) => LoginCubit(StuckLoginRepo())),
  ],
  child: const SignupScreen(),
);

Widget _reset(Widget screen, [ForgotPasswordRepo? repo]) => BlocProvider(
  create: (_) => ForgotPasswordCubit(repo ?? FakeResetRepo()),
  child: screen,
);

Widget enterCode([ForgotPasswordRepo? repo]) =>
    _reset(const EnterCodeScreen(email: 'magd@example.com'), repo);

final everyAuthScreen = <String, Widget Function()>{
  'welcome': () => const OnBoardingScreen(),
  'privacy gate': () => const PrivacyPolicyGateScreen(startAtHome: false),
  'instruments': () => const InstrumentsScreen(),
  'genres': () => const GenresScreen(instruments: []),
  'login': loginScreen,
  'sign up': signupScreen,
  'forgot password': () => _reset(const ForgotPasswordScreen()),
  'enter code': enterCode,
  'reset password': () => _reset(const ResetPasswordScreen()),
  'password updated': () => const PasswordUpdatedScreen(),
  // Needs the repos in GetIt.
  'new user setup': () => const NewUserOnboardingScreen(),
};
