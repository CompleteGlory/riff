import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/features/home/feed/data/repos/report_repo.dart';
import 'report_state.dart';

enum ReportTarget { post, comment, account }

class ReportCubit extends Cubit<ReportState> {
  final ReportRepo _repo;
  ReportCubit(this._repo) : super(ReportInitial());

  Future<void> report(
    ReportTarget target,
    String id, {
    required String reason,
    String? details,
  }) async {
    emit(ReportLoading());
    final result = await switch (target) {
      ReportTarget.post => _repo.reportPost(
        postId: id,
        reason: reason,
        details: details,
      ),
      ReportTarget.comment => _repo.reportComment(
        commentId: id,
        reason: reason,
        details: details,
      ),
      ReportTarget.account => _repo.reportUser(
        userId: id,
        reason: reason,
        details: details,
      ),
    };
    // Nothing to report to a screen the user has already left; emitting
    // here throws "Cannot emit new states after calling close".
    if (isClosed) return;
    result.when(
      success: (_) => emit(ReportSuccess()),
      failure: (err) =>
          emit(ReportFailure(err.message ?? 'Failed to submit report')),
    );
  }
}
