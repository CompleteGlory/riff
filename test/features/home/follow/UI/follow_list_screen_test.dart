import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/follow/UI/follow_list_screen.dart';
import 'package:riff/features/home/follow/data/models/follow_user.dart';
import 'package:riff/features/home/follow/data/repos/follow_repo.dart';
import 'package:riff/features/home/follow/logic/cubit/follow_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/pump_screen.dart';

class _FakeRepo implements FollowRepo {
  _FakeRepo(this.people);

  final List<FollowUser>? people;
  bool followFails = false;

  @override
  Future<List<FollowUser>> getFollowers(String userId) async =>
      people ?? (throw Exception('offline'));
  @override
  Future<String> followUser(String userId) async =>
      followFails ? throw Exception('offline') : 'following';
  @override
  Future<void> unfollowUser(String userId) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

FollowUser _user(
  String id,
  String name, {
  String status = 'not_following',
  bool private = false,
}) => FollowUser(
  id: id,
  fullName: name,
  username: '$id.riff',
  isPrivate: private,
  followStatus: status,
);

/// See follow_list_screen_test.md for what this covers and why.
void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({SharedPrefKeys.userId: 'me'}),
  );
  tearDown(GetIt.I.reset);

  Future<_FakeRepo> pump(
    WidgetTester tester,
    List<FollowUser>? people, {
    Brightness brightness = Brightness.dark,
    String language = 'en',
    double textScale = 1,
    Size size = const Size(393, 852),
  }) async {
    final repo = _FakeRepo(people);
    GetIt.I.registerSingleton<FollowRepo>(repo);
    GetIt.I.registerFactory(() => FollowCubit(repo));
    await pumpScreen(
      tester,
      const FollowListScreen(
        userId: 'nour',
        type: FollowListType.followers,
        profileName: 'nour.tenor',
      ),
      brightness: brightness,
      language: language,
      textScale: textScale,
      size: size,
    );
    return repo;
  }

  final people = [
    _user('omar', 'Omar Khalil', status: 'following'),
    _user('lina', 'Lina Mostafa'),
    _user('maya', 'Maya Said', status: 'pending', private: true),
    _user('me', 'Salma Wahba'),
  ];

  testWidgets('each person gets their own button, and you get none', (
    tester,
  ) async {
    await pump(tester, people);
    expect(find.byType(RiffButton), findsNWidgets(3));
    expect(find.text('Following'), findsOneWidget);
    expect(find.text('Follow'), findsOneWidget);
    expect(find.text('Requested'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
  });

  testWidgets('following sticks when the server agrees', (tester) async {
    await pump(tester, people);
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsNWidgets(2));
  });

  // FollowCubit swallows the error, so the button used to stay on "Following".
  testWidgets('a follow that fails goes back to Follow', (tester) async {
    final repo = await pump(tester, people);
    repo.followFails = true;
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.text('Follow'), findsOneWidget);
    expect(find.text('Following'), findsOneWidget);
  });

  testWidgets('search narrows by name and says when nobody matches', (
    tester,
  ) async {
    await pump(tester, people);
    await tester.enterText(find.byType(TextField), 'omar');
    await tester.pump();
    expect(find.byType(RiffPersonRow), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zed');
    await tester.pump();
    expect(find.byType(RiffPersonRow), findsNothing);
    expect(find.byType(RiffEmptyState), findsOneWidget);
  });

  testWidgets('nobody yet, and could not load', (tester) async {
    await pump(tester, []);
    expect(find.text('No followers yet'), findsOneWidget);
    await GetIt.I.reset();
    await tester.pumpWidget(const SizedBox());
    await pump(tester, null);
    expect(find.text('Failed to load'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testNothingOverflows(
    'a list of people',
    (
      tester, {
      required brightness,
      required language,
      required textScale,
      required size,
    }) => pump(
      tester,
      people,
      brightness: brightness,
      language: language,
      textScale: textScale,
      size: size,
    ),
  );
}
