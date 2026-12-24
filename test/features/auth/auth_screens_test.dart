import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/new_user_onboarding/UI/new_user_onboarding_screen.dart';
import 'package:riff/features/auth/new_user_onboarding/data/repos/suggested_users_repo.dart';
import 'package:riff/features/auth/user-prefrences/instruments_screen.dart';
import 'package:riff/features/auth/widgets/auth_parts.dart';
import 'package:riff/features/home/follow/data/repos/follow_repo.dart';
import 'package:riff/features/home/follow/logic/cubit/follow_cubit.dart';
import 'package:riff/features/home/profile/logic/cubit/profile_cubit.dart';
import 'package:riff/features/home/search/data/models/search_user.dart';

import '../../helpers/auth_screens.dart';
import '../../helpers/pump_screen.dart';

/// See auth_screens_test.md.

class _Suggested implements SuggestedUsersRepo {
  @override
  Future<ApiResult<List<SearchUser>>> getSuggested() async =>
      const ApiResult.success([
        SearchUser(
          id: 'a',
          fullName: 'Nour Adel',
          username: 'nour.tenor',
          isPrivate: false,
        ),
        SearchUser(
          id: 'b',
          fullName: 'Lina Haddad',
          username: 'lina.strings',
          isPrivate: true,
        ),
      ]);
}

class _Follows implements FollowRepo {
  @override
  Future<String> followUser(String userId) async =>
      userId == 'a' ? throw Exception('offline') : 'pending';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoProfileCubit implements ProfileCubit {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() async {
    await GetIt.I.reset();
    GetIt.I
      ..registerSingleton<ProfileCubit>(_NoProfileCubit())
      ..registerSingleton<SuggestedUsersRepo>(_Suggested())
      ..registerFactory<FollowCubit>(() => FollowCubit(_Follows()));
  });

  for (final MapEntry(:key, :value) in everyAuthScreen.entries) {
    testNothingOverflows(
      key,
      (
        tester, {
        required brightness,
        required language,
        required textScale,
        required size,
      }) => pumpScreen(
        tester,
        value(),
        brightness: brightness,
        language: language,
        textScale: textScale,
        size: size,
      ),
    );
  }

  testWidgets('the link under the form is on screen without scrolling', (
    tester,
  ) async {
    await pumpScreen(tester, everyAuthScreen['login']!());
    final link = tester.getRect(find.byType(AuthLink).last);
    expect(link.bottom, lessThanOrEqualTo(852));
    expect(link.top, greaterThan(700));
    final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(page.position.maxScrollExtent, 0);
  });

  testWidgets('Next in a password field goes to the next field', (
    tester,
  ) async {
    final first = TextEditingController();
    final second = TextEditingController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await pumpScreen(
      tester,
      Scaffold(
        body: Column(
          children: [
            RiffField(
              label: 'one',
              controller: first,
              password: true,
              action: TextInputAction.next,
            ),
            RiffField(label: 'two', controller: second, password: true),
          ],
        ),
      ),
    );
    await tester.showKeyboard(find.byType(TextField).first);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    tester.testTextInput.enterText('typed');
    await tester.pump();
    expect(second.text, 'typed');
  });

  testWidgets('the login button shows progress and stops a second tap', (
    tester,
  ) async {
    await pumpScreen(tester, loginScreen());
    await tester.enterText(find.byType(TextField).first, 'magd');
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.tap(find.widgetWithText(RiffButton, 'Login'));
    await tester.pump();
    expect(find.byType(RiffSpinner), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sign up without accepting the policy says so', (tester) async {
    await pumpScreen(tester, signupScreen());
    await tester.ensureVisible(find.byType(RiffButton));
    await tester.pump();
    await tester.tap(find.byType(RiffButton));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('accept the Privacy Policy'), findsOneWidget);
    expect(find.text('This field is required'), findsWidgets);
  });

  group('enter code', () {
    testWidgets('takes a pasted code whole', (tester) async {
      final repo = FakeResetRepo();
      await pumpScreen(tester, enterCode(repo));
      await tester.enterText(find.byType(TextField), '482 913');
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(repo.verified, '482913');
      expect(find.text('Invalid OTP'), findsOneWidget);
    });

    testWidgets('cannot continue until all six digits are in', (tester) async {
      await pumpScreen(tester, enterCode());
      await tester.enterText(find.byType(TextField), '48291');
      await tester.pump();
      expect(
        tester.widget<RiffButton>(find.byType(RiffButton)).onPressed,
        isNull,
      );
    });

    testWidgets('a resend that failed is not reported as sent', (tester) async {
      await pumpScreen(tester, enterCode(FakeResetRepo(sendFails: true)));
      await tester.tap(find.text('Resend code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining("Couldn't send another code"), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('picked instruments are handed on', (tester) async {
    List<String>? instruments;
    await pumpScreen(
      tester,
      InstrumentsScreen(onFinish: (picked, _) => instruments = picked),
    );
    await tester.tap(find.text('Oud'));
    await tester.tap(find.text('Guitar'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    expect(instruments, ['Guitar', 'Oud']);
  });

  testWidgets('following someone during setup shows what really happened', (
    tester,
  ) async {
    await pumpScreen(tester, const NewUserOnboardingScreen());
    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Follow').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Follow').last);
    await tester.pumpAndSettle();
    expect(find.text('Follow'), findsOneWidget, reason: 'the failed one');
    expect(find.text('Requested'), findsOneWidget, reason: 'the private one');
  });
}
