import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/networks/api_error_model.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/account_settings/logic/privacy_cubit.dart';

import '../../../../helpers/pump_screen.dart';
import '../../../../helpers/settings_screens.dart';

/// See settings_screens_test.md.
void main() {
  for (final MapEntry(:key, :value) in everySettingsScreen.entries) {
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

  group('private account', () {
    testWidgets('shows a private account as private', (tester) async {
      await pumpScreen(
        tester,
        accountSettings(
          const PrivacyState(PrivacyStatus.ready, isPrivate: true),
        ),
      );
      expect(tester.widget<RiffSwitch>(find.byType(RiffSwitch)).value, isTrue);
    });

    testWidgets('offers no switch until the real value is known', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        accountSettings(const PrivacyState(PrivacyStatus.loadFailed)),
      );
      expect(find.byType(RiffSwitch), findsNothing);
      expect(find.textContaining('Tap to try again'), findsOneWidget);
    });
  });

  group('change password', () {
    Future<void> fill(WidgetTester tester, List<String> values) async {
      for (final (i, value) in values.indexed) {
        await tester.enterText(find.byType(TextField).at(i), value);
      }
      await tester.pump();
      await tester.tap(find.widgetWithText(RiffButton, 'Change Password'));
      await tester.pumpAndSettle();
    }

    testWidgets('sends a password that ends in a space unchanged', (
      tester,
    ) async {
      final repo = FakeHomeRepo();
      await pumpScreen(tester, changePassword(repo));
      await fill(tester, ['old pass ', 'NewPass1! ', 'NewPass1! ']);
      expect(repo.sent, ('old pass ', 'NewPass1! '));
    });

    testWidgets('sends nothing when the two do not match', (tester) async {
      final repo = FakeHomeRepo();
      await pumpScreen(tester, changePassword(repo));
      await fill(tester, ['old', 'NewPass1!', 'NewPass2!']);
      expect(repo.sent, isNull);
      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('puts a wrong current password on its field', (tester) async {
      final repo = FakeHomeRepo(
        passwordError: ApiErrorModel(message: 'Current password is incorrect'),
      );
      await pumpScreen(tester, changePassword(repo));
      await fill(tester, ['old', 'NewPass1!', 'NewPass1!']);
      expect(find.text('Current password is incorrect'), findsOneWidget);
    });
  });

  group('blocked users', () {
    Future<void> unblockFirst(WidgetTester tester) async {
      await tester.tap(find.text('Unblock').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unblock').last);
      await tester.pumpAndSettle();
    }

    testWidgets('unblocking asks first, then removes the row', (tester) async {
      final repo = FakeBlockRepo(users: twoBlocked);
      await pumpScreen(tester, blockedUsers(repo));
      await unblockFirst(tester);
      expect(repo.unblocked, ['a']);
      expect(find.text('Tarek Aziz'), findsNothing);
      expect(find.text('Hana Lotfy'), findsOneWidget);
    });

    testWidgets('a failed unblock puts them back and says so', (tester) async {
      await pumpScreen(
        tester,
        blockedUsers(FakeBlockRepo(users: twoBlocked, unblockFails: true)),
      );
      await unblockFirst(tester);
      expect(find.text('Tarek Aziz'), findsOneWidget);
      expect(find.textContaining('Could not unblock'), findsOneWidget);
    });
  });

  group('bug report', () {
    testWidgets('names what is missing and sends nothing', (tester) async {
      final repo = FakeFeedbackRepo();
      await pumpScreen(tester, bugReport(repo));
      await tester.tap(find.text('Submit Bug Report'));
      await tester.pumpAndSettle();
      expect(find.text('Please add a title'), findsOneWidget);
      expect(find.text('Please describe the bug'), findsOneWidget);
      expect(repo.sent, 0);
    });

    testWidgets('sends the severity in English from the Arabic app', (
      tester,
    ) async {
      final repo = FakeFeedbackRepo(fails: true);
      await pumpScreen(tester, bugReport(repo), language: 'ar');
      await tester.enterText(find.byType(TextField).at(0), 'عنوان');
      await tester.enterText(find.byType(TextField).at(1), 'وصف');
      await tester.ensureVisible(find.byType(RiffChip).last);
      await tester.tap(find.byType(RiffChip).last);
      await tester.tap(find.byType(RiffButton));
      await tester.pumpAndSettle();
      expect(repo.severity, 'Critical');
      // A failure keeps what was typed.
      expect(find.text('عنوان'), findsOneWidget);
    });
  });

  testWidgets('logging out asks first', (tester) async {
    await pumpScreen(tester, drawer());
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsNothing);
  });

  testWidgets('profile settings wait for the profile', (tester) async {
    await pumpScreen(tester, drawer(home: FakeHomeCubit(profile: null)));
    final tile = tester.widget<RiffTile>(
      find.widgetWithText(RiffTile, 'Profile Settings'),
    );
    expect(tile.onTap, isNull);
  });
}
