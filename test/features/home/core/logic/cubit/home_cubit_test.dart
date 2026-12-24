import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/cache/offline_cache.dart';
import 'package:riff/core/networks/api_error_model.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/networks/connectivity_service.dart';
import 'package:riff/features/home/core/data/repos/home_repo.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_state.dart';
import 'package:riff/features/home/profile/UI/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// See home_cubit_test.md.
class _Repo implements HomeRepo {
  ApiResult<UserProfile> answer = ApiResult.success(_profile());
  int calls = 0;

  @override
  Future<ApiResult<UserProfile>> getMe() async {
    calls++;
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

UserProfile _profile({List<String> genres = const ['Jazz']}) => UserProfile(
  id: 'me',
  fullName: 'Tess Tester',
  username: 'tester',
  email: 'tester@example.test',
  genres: genres,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Repo repo;
  late HomeCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    OfflineCache.resetInstanceForTest();
    ConnectivityService.resetInstanceForTest();
    repo = _Repo();
    cubit = HomeCubit(repo);
    await pumpEventQueue();
  });

  tearDown(() async {
    await cubit.close();
    OfflineCache.resetInstanceForTest();
    ConnectivityService.resetInstanceForTest();
  });

  test('a saved profile is announced while its own tab is open', () async {
    cubit.changeScreen(4);
    await pumpEventQueue();
    final states = <HomeState>[];
    final sub = cubit.stream.listen(states.add);

    repo.answer = ApiResult.success(_profile(genres: ['Jazz', 'Rock']));
    await cubit.refreshProfile();
    await pumpEventQueue();

    expect(states, hasLength(1));
    expect(cubit.profile?.genres, ['Jazz', 'Rock']);
    await sub.cancel();
  });

  test('coming back to the profile tab fetches it again', () async {
    final atLaunch = repo.calls;

    cubit.changeScreen(4);
    expect(repo.calls, atLaunch + 1);

    cubit.changeScreen(4);
    cubit.changeScreen(1);
    expect(repo.calls, atLaunch + 1);
  });

  test('a refresh that fails keeps the profile on screen', () async {
    repo.answer = ApiResult.failure(ApiErrorModel(message: 'No connection'));
    await cubit.refreshProfile();

    expect(cubit.profile?.username, 'tester');
  });
}
