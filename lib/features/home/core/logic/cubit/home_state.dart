// ignore_for_file: depend_on_referenced_packages
import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_state.freezed.dart';

@freezed
class HomeState<T> with _$HomeState<T> {
  const factory HomeState.initial() = _Initial<T>;

  /// [revision] counts profile loads. Without it, a profile that arrives while
  /// the same tab is open makes a state equal to the current one, which a cubit
  /// drops, and the tab goes on showing the old profile.
  const factory HomeState.changeScreen(int index, [@Default(0) int revision]) =
      ChangeScreen<T>;
}
