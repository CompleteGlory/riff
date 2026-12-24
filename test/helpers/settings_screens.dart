import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/networks/api_error_model.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/features/home/about/about_us_screen.dart';
import 'package:riff/features/home/account_settings/UI/account_settings_screen.dart';
import 'package:riff/features/home/account_settings/UI/change_password_screen.dart';
import 'package:riff/features/home/account_settings/logic/change_password_cubit.dart';
import 'package:riff/features/home/account_settings/logic/privacy_cubit.dart';
import 'package:riff/features/home/block/UI/blocked_users_screen.dart';
import 'package:riff/features/home/block/data/models/blocked_user.dart';
import 'package:riff/features/home/block/data/repos/block_repo.dart';
import 'package:riff/features/home/block/logic/cubit/block_cubit.dart';
import 'package:riff/features/home/core/UI/bug_report/bug_report_screen.dart';
import 'package:riff/features/home/core/UI/drawer/app_drawer.dart';
import 'package:riff/features/home/core/UI/feature_request/feature_request_screen.dart';
import 'package:riff/features/home/core/data/repos/feedback_repo.dart';
import 'package:riff/features/home/core/data/repos/home_repo.dart';
import 'package:riff/features/home/core/logic/bug_report/bug_report_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_state.dart';
import 'package:riff/features/home/core/logic/feature_request/feature_request_cubit.dart';
import 'package:riff/features/home/profile/UI/profile_screen.dart';
import 'package:riff/features/home/settings/UI/settings_screen.dart';
import 'package:riff/features/legal/privacy_policy_screen.dart';

/// Every settings screen on fakes, for tests that look at all of them.

class FakePrivacyCubit extends Cubit<PrivacyState> implements PrivacyCubit {
  FakePrivacyCubit(super.state);

  int toggles = 0;
  int loads = 0;
  @override
  Future<void> toggle() async => toggles++;
  @override
  Future<void> load() async => loads++;
}

class FakeHomeRepo implements HomeRepo {
  FakeHomeRepo({this.passwordError});

  final ApiErrorModel? passwordError;
  (String, String)? sent;

  @override
  Future<ApiResult<void>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    sent = (oldPassword, newPassword);
    return passwordError == null
        ? const ApiResult.success(null)
        : ApiResult.failure(passwordError!);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeBlockRepo implements BlockRepo {
  FakeBlockRepo({this.users = const [], this.unblockFails = false});

  final List<BlockedUser> users;
  final bool unblockFails;
  final unblocked = <String>[];

  @override
  Future<List<BlockedUser>> getBlockedUsers() async => users;
  @override
  Future<void> unblockUser(String userId) async {
    if (unblockFails) throw Exception('offline');
    unblocked.add(userId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeFeedbackRepo implements FeedbackRepo {
  FakeFeedbackRepo({this.fails = false});

  final bool fails;
  String? severity;
  int sent = 0;

  ApiResult<void> get _result {
    sent++;
    return fails
        ? ApiResult.failure(ApiErrorModel(message: 'x'))
        : const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> reportBug({
    required String title,
    required String description,
    String? stepsToReproduce,
    String? severity,
  }) async {
    this.severity = severity;
    return _result;
  }

  @override
  Future<ApiResult<void>> requestFeature({
    required String title,
    required String description,
    String? motivation,
  }) async => _result;
}

const me = UserProfile(
  id: 'me',
  fullName: 'Magd Kamal',
  username: 'magdkamal',
  email: 'magd@example.com',
);

class FakeHomeCubit extends Cubit<HomeState> implements HomeCubit {
  FakeHomeCubit({this.profile = me}) : super(const HomeState.initial());

  @override
  final UserProfile? profile;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final twoBlocked = [
  for (final (id, name, username) in [
    ('a', 'Tarek Aziz', 'tarek.drums'),
    ('b', 'Hana Lotfy', 'hana.sings'),
  ])
    BlockedUser.fromJson({
      'id': id,
      'full_name': name,
      'username': username,
      'blocked_at': '2026-11-01T10:00:00Z',
    }),
];

Widget drawer({HomeCubit? home}) => BlocProvider<HomeCubit>.value(
  value: home ?? FakeHomeCubit(),
  child: const Scaffold(
    body: Align(
      alignment: AlignmentDirectional.centerStart,
      child: AppDrawer(),
    ),
  ),
);

Widget accountSettings(PrivacyState state) => BlocProvider<PrivacyCubit>.value(
  value: FakePrivacyCubit(state),
  child: const AccountSettingsScreen(),
);

Widget changePassword([HomeRepo? repo]) => BlocProvider(
  create: (_) => ChangePasswordCubit(repo ?? FakeHomeRepo()),
  child: const ChangePasswordScreen(),
);

Widget blockedUsers(BlockRepo repo) => BlocProvider(
  create: (_) => BlockCubit(repo),
  child: const BlockedUsersScreen(),
);

Widget bugReport([FeedbackRepo? repo]) => BlocProvider(
  create: (_) => BugReportCubit(repo ?? FakeFeedbackRepo()),
  child: const BugReportScreen(),
);

Widget featureRequest([FeedbackRepo? repo]) => BlocProvider(
  create: (_) => FeatureRequestCubit(repo ?? FakeFeedbackRepo()),
  child: const FeatureRequestScreen(),
);

final everySettingsScreen = <String, Widget Function()>{
  'drawer': drawer,
  'app settings': () => const SettingsScreen(),
  'account settings': () =>
      accountSettings(const PrivacyState(PrivacyStatus.ready, isPrivate: true)),
  'change password': changePassword,
  'blocked users': () => blockedUsers(FakeBlockRepo(users: twoBlocked)),
  'no blocked users': () => blockedUsers(FakeBlockRepo()),
  'bug report': bugReport,
  'feature request': featureRequest,
  'privacy policy': () => const PrivacyPolicyScreen(),
  'about': () => const AboutUsScreen(),
};
