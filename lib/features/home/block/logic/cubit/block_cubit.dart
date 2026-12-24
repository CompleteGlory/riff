import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/blocked_user.dart';
import '../../data/repos/block_repo.dart';

part 'block_state.dart';

class BlockCubit extends Cubit<BlockState> {
  final BlockRepo _repo;
  BlockCubit(this._repo) : super(BlockInitial());

  Future<void> loadBlockedUsers() async {
    emit(BlockLoading());
    try {
      final users = await _repo.getBlockedUsers();
      if (!isClosed) emit(BlockLoaded(users));
    } catch (e) {
      if (!isClosed) emit(BlockError(e.toString()));
    }
  }

  Future<bool> blockUser(String userId) async {
    try {
      await _repo.blockUser(userId);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// False when it failed, in which case the person is put back in the list.
  Future<bool> unblockUser(String userId) async {
    final before = state;
    if (before is BlockLoaded) {
      emit(
        BlockLoaded(before.blockedUsers.where((u) => u.id != userId).toList()),
      );
    }
    try {
      await _repo.unblockUser(userId);
      return true;
    } catch (_) {
      if (!isClosed && before is BlockLoaded) emit(before);
      return false;
    }
  }
}
