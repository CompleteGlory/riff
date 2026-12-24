import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/networks/connectivity_service.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/chat/data/models/chat_models.dart';
import 'package:riff/features/home/chat/logic/cubit/chats_list_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_state.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_tile.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/data/repos/report_repo.dart';
import 'package:riff/features/home/profile/UI/profile_screen.dart';
import 'package:riff/features/home/profile/UI/widgets/profile_parts.dart';
import 'package:riff/features/home/profile/logic/cubit/profile_cubit.dart';
import 'package:riff/features/home/user_profile/data/models/user_profile_model.dart';
import 'package:riff/features/home/user_profile/logic/cubit/user_profile_cubit.dart';
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/post_fixtures.dart';
import '../../../../helpers/pump_screen.dart';

class _FakeProfileCubit extends Cubit<ProfileState> implements ProfileCubit {
  _FakeProfileCubit(super.state, {this.isShowingCached = false});

  @override
  final bool isShowingCached;
  @override
  DateTime? get cacheSavedAt =>
      DateTime.now().subtract(const Duration(minutes: 8));
  @override
  List<Post> get posts => switch (state) {
    ProfileSuccess(:final posts) => posts,
    _ => const [],
  };
  @override
  Future<void> loadUserPosts(String userId) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHomeCubit extends Cubit<HomeState> implements HomeCubit {
  _FakeHomeCubit() : super(const HomeState.initial());

  int? openedTab;
  @override
  void changeScreen(int index) => openedTab = index;

  int refreshes = 0;
  @override
  Future<void> refreshProfile() async => refreshes++;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserProfileCubit extends Cubit<UserProfileState>
    implements UserProfileCubit {
  _FakeUserProfileCubit(super.state);

  final calls = <String>[];
  @override
  Future<void> loadProfile(String userId) async {}
  @override
  Future<void> follow(String userId) async => calls.add('follow');
  @override
  Future<void> unfollow(String userId) async => calls.add('unfollow');
  @override
  Future<void> removeFollower(String userId) async => calls.add('remove');
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeReportRepo implements ReportRepo {
  String? reason;
  @override
  Future<ApiResult<void>> reportUser({
    required String userId,
    required String reason,
    String? details,
  }) async {
    this.reason = reason;
    return const ApiResult.success(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Every attempt to open a chat fails.
class _FailingChats implements ChatsListCubit {
  @override
  Future<Conversation?> startDirectConversation(String userId) async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _me = UserProfile(
  id: 'me',
  fullName: 'Salma Wahba',
  username: 'salma.keys',
  email: 'salma@example.com',
  bio: 'Keys and choir arranging. Cairo.',
  instruments: ['Piano'],
  genres: ['Jazz', 'Gospel'],
  followersCount: 2310,
  followingCount: 412,
);

UserProfileModel _nour({
  String status = 'not_following',
  bool private = false,
  bool followsMe = false,
}) => UserProfileModel(
  id: 'nour',
  fullName: 'Nour Adel',
  username: 'nour.tenor',
  bio: 'Tenor sax. Late sets, one take.',
  postsCount: 126,
  followersCount: 9204,
  followingCount: 318,
  isPrivate: private,
  followStatus: status,
  isFollowingMe: followsMe,
  instruments: const ['Saxophone'],
  genres: const ['Jazz'],
);

/// See profile_screens_test.md for what this covers and why.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ConnectivityService.resetInstanceForTest();
  });
  tearDown(() async {
    await GetIt.I.reset();
    ConnectivityService.resetInstanceForTest();
  });

  Future<_FakeHomeCubit> pumpMine(
    WidgetTester tester,
    ProfileState state, {
    bool cached = false,
    Brightness brightness = Brightness.dark,
    String language = 'en',
    double textScale = 1,
    Size size = const Size(393, 852),
  }) async {
    GetIt.I.registerFactory<ProfileCubit>(
      () => _FakeProfileCubit(state, isShowingCached: cached),
    );
    final home = _FakeHomeCubit();
    await pumpScreen(
      tester,
      const Scaffold(
        drawer: Drawer(child: Text('drawer')),
        body: ProfileScreen(profile: _me),
      ),
      wrap: (app) => BlocProvider<HomeCubit>.value(value: home, child: app),
      brightness: brightness,
      language: language,
      textScale: textScale,
      size: size,
    );
    return home;
  }

  Future<_FakeUserProfileCubit> pumpOther(
    WidgetTester tester,
    UserProfileState state, {
    Brightness brightness = Brightness.dark,
    String language = 'en',
    double textScale = 1,
    Size size = const Size(393, 852),
  }) async {
    final cubit = _FakeUserProfileCubit(state);
    GetIt.I.registerFactory<UserProfileCubit>(() => cubit);
    await pumpScreen(
      tester,
      const UserProfileScreen(userId: 'nour'),
      brightness: brightness,
      language: language,
      textScale: textScale,
      size: size,
    );
    return cubit;
  }

  UserProfileLoaded loaded(UserProfileModel profile, [List<Post>? posts]) =>
      UserProfileLoaded(profile: profile, posts: posts ?? everyKindOfPost());

  Finder button(String label) => find.widgetWithText(RiffButton, label);

  group('your profile', () {
    testWidgets('shows the numbers and posts', (tester) async {
      await pumpMine(tester, ProfileState.success(everyKindOfPost()));
      expect(find.textContaining('2,310'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pump();
      expect(find.byType(PostTile), findsWidgets);
    });

    // The tab has no app bar, so this is the only way to settings and log out.
    testWidgets('the menu button opens the drawer', (tester) async {
      await pumpMine(tester, const ProfileState.success([]));
      await tester.tap(find.byType(StageButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('drawer'), findsOneWidget);
    });

    testWidgets('no posts offers to write one', (tester) async {
      final home = await pumpMine(tester, const ProfileState.success([]));
      await tester.ensureVisible(button('Post'));
      await tester.pump();
      await tester.tap(button('Post'));
      expect(home.openedTab, 2);
    });

    testWidgets('says when the posts are a saved copy', (tester) async {
      await pumpMine(
        tester,
        ProfileState.success(everyKindOfPost()),
        cached: true,
      );
      expect(find.textContaining('8'), findsWidgets);
      expect(find.textContaining('min'), findsOneWidget);
    });

    testNothingOverflows(
      'your profile',
      (
        tester, {
        required brightness,
        required language,
        required textScale,
        required size,
      }) => pumpMine(
        tester,
        ProfileState.success(everyKindOfPost()),
        cached: true,
        brightness: brightness,
        language: language,
        textScale: textScale,
        size: size,
      ),
    );
  });

  group('someone else', () {
    testWidgets('a stranger can be followed but not messaged', (tester) async {
      final cubit = await pumpOther(tester, loaded(_nour()));
      expect(button('Message'), findsNothing);
      await tester.tap(button('Follow'));
      expect(cubit.calls, ['follow']);
    });

    testWidgets('someone who follows you can be messaged', (tester) async {
      await pumpOther(tester, loaded(_nour(followsMe: true)));
      expect(button('Message'), findsOneWidget);
    });

    testWidgets('a private account hides its posts and lists', (tester) async {
      await pumpOther(tester, loaded(_nour(private: true)));
      expect(button('Request'), findsOneWidget);
      expect(find.text('This account is private'), findsOneWidget);
      expect(find.byType(PostTile), findsNothing);
      final counts = tester.widget<ProfileCounts>(find.byType(ProfileCounts));
      expect(counts.onFollowers, isNull);
      expect(counts.onFollowing, isNull);
    });

    testWidgets('tapping Requested withdraws it', (tester) async {
      final cubit = await pumpOther(
        tester,
        loaded(_nour(private: true, status: 'pending')),
      );
      await tester.tap(button('Requested'));
      expect(cubit.calls, ['unfollow']);
    });

    testWidgets('unfollowing a follower offers to remove them too', (
      tester,
    ) async {
      final cubit = await pumpOther(
        tester,
        loaded(_nour(status: 'following', followsMe: true)),
      );
      await tester.tap(button('Following'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unfollow'));
      await tester.pumpAndSettle();
      expect(find.text('Remove Follower?'), findsOneWidget);
      await tester.tap(button('Remove'));
      await tester.pumpAndSettle();
      expect(cubit.calls, ['unfollow', 'remove']);
    });

    testWidgets('a chat that will not open says so', (tester) async {
      GetIt.I.registerSingleton<ChatsListCubit>(_FailingChats());
      await pumpOther(tester, loaded(_nour(status: 'following')));
      await tester.tap(button('Message'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Could not start this chat'), findsOneWidget);
    });

    // Moderators read the reason, so it must not depend on the app language.
    testWidgets('a report sends its reason in English', (tester) async {
      final repo = _FakeReportRepo();
      GetIt.I.registerSingleton<ReportRepo>(repo);
      await pumpOther(tester, loaded(_nour()), language: 'ar');
      await tester.tap(find.byType(StageButton).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(RiffSheetOption).first);
      await tester.pumpAndSettle();
      final submit = find.byType(RiffButton).last;
      expect(tester.widget<RiffButton>(submit).onPressed, isNull);
      await tester.tap(find.text('انتحال شخصية'));
      await tester.pump();
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(repo.reason, 'Impersonation');
    });

    testWidgets('a failed load offers a retry', (tester) async {
      await pumpOther(tester, const UserProfileFailure('nope'));
      expect(find.text('Retry'), findsOneWidget);
    });

    for (final (name, profile) in [
      ('a profile', _nour(status: 'following', followsMe: true)),
      ('a private profile', _nour(private: true)),
    ]) {
      testNothingOverflows(
        name,
        (
          tester, {
          required brightness,
          required language,
          required textScale,
          required size,
        }) => pumpOther(
          tester,
          loaded(profile),
          brightness: brightness,
          language: language,
          textScale: textScale,
          size: size,
        ),
      );
    }
  });
}
