import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/networks/api_error_model.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/features/home/account_settings/logic/privacy_cubit.dart';
import 'package:riff/features/home/follow/data/repos/follow_repo.dart';
import 'package:riff/features/home/user_profile/data/models/user_profile_model.dart';
import 'package:riff/features/home/user_profile/data/repos/user_profile_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Profiles implements UserProfileRepo {
  _Profiles({this.isPrivate = false, this.fails = false});

  final bool isPrivate;
  final bool fails;

  @override
  Future<ApiResult<UserProfileModel>> getUserProfile(String userId) async =>
      fails
      ? ApiResult.failure(ApiErrorModel(message: 'x'))
      : ApiResult.success(
          UserProfileModel.fromJson({
            'id': 'me',
            'username': 'magd',
            'full_name': 'Magd',
            'is_private': isPrivate,
          }),
        );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Follows implements FollowRepo {
  _Follows({this.fails = false});

  final bool fails;
  bool? sent;

  @override
  Future<void> updatePrivacy(bool isPrivate) async {
    sent = isPrivate;
    if (fails) throw Exception('offline');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'userId': 'me'}));

  test('a private account loads as private', () async {
    final cubit = PrivacyCubit(_Profiles(isPrivate: true), _Follows());
    await cubit.load();
    expect(cubit.state.status, PrivacyStatus.ready);
    expect(cubit.state.isPrivate, isTrue);
  });

  test('a failed load is not shown as public', () async {
    final cubit = PrivacyCubit(_Profiles(fails: true), _Follows());
    await cubit.load();
    expect(cubit.state.status, PrivacyStatus.loadFailed);
  });

  test('turning it off sends off', () async {
    final follows = _Follows();
    final cubit = PrivacyCubit(_Profiles(isPrivate: true), follows);
    await cubit.load();
    await cubit.toggle();
    expect(follows.sent, isFalse);
    expect(cubit.state.isPrivate, isFalse);
  });

  test('a failed change goes back and says so', () async {
    final cubit = PrivacyCubit(
      _Profiles(isPrivate: true),
      _Follows(fails: true),
    );
    await cubit.load();
    await cubit.toggle();
    expect(cubit.state.status, PrivacyStatus.saveFailed);
    expect(cubit.state.isPrivate, isTrue);
  });
}
