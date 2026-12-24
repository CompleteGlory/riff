import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/features/home/follow/data/repos/follow_repo.dart';
import 'package:riff/features/home/user_profile/data/repos/user_profile_repo.dart';

enum PrivacyStatus { loading, ready, saving, loadFailed, saveFailed }

class PrivacyState {
  const PrivacyState(this.status, {this.isPrivate = false});

  final PrivacyStatus status;
  final bool isPrivate;
}

/// Whether your account is private, and changing it.
///
/// Reads the value from your public profile, because `GET /users/me` does not
/// include it. The switch used to start at "off" without asking, which told
/// people with a private account that it was public.
class PrivacyCubit extends Cubit<PrivacyState> {
  PrivacyCubit(this._profiles, this._follows)
    : super(const PrivacyState(PrivacyStatus.loading));

  final UserProfileRepo _profiles;
  final FollowRepo _follows;

  Future<void> load() async {
    emit(const PrivacyState(PrivacyStatus.loading));
    final id = await SharedPrefHelper.getString(SharedPrefKeys.userId);
    final result = await _profiles.getUserProfile(id as String);
    if (isClosed) return;
    result.when(
      success: (profile) =>
          emit(PrivacyState(PrivacyStatus.ready, isPrivate: profile.isPrivate)),
      failure: (_) => emit(const PrivacyState(PrivacyStatus.loadFailed)),
    );
  }

  Future<void> toggle() async {
    final before = state;
    if (before.status == PrivacyStatus.loading ||
        before.status == PrivacyStatus.saving) {
      return;
    }
    emit(PrivacyState(PrivacyStatus.saving, isPrivate: !before.isPrivate));
    try {
      await _follows.updatePrivacy(!before.isPrivate);
      if (isClosed) return;
      emit(PrivacyState(PrivacyStatus.ready, isPrivate: !before.isPrivate));
    } catch (_) {
      if (isClosed) return;
      emit(PrivacyState(PrivacyStatus.saveFailed, isPrivate: before.isPrivate));
    }
  }
}
