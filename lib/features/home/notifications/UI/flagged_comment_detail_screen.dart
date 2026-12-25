import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/helpers/app_date_time.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/data/models/comment.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/data/repos/comment_repo.dart';
import 'package:riff/features/home/feed/data/repos/feed_repo.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_item.dart';
import 'package:riff/features/home/notifications/UI/flag_banner.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// A comment of the user's that was reported, under the reason why, with the
/// post it was on.
class FlaggedCommentDetailScreen extends StatefulWidget {
  const FlaggedCommentDetailScreen({
    super.key,
    required this.commentId,
    this.postId,
    this.flagTitle,
    this.flagBody,
  });

  final int? commentId;
  final int? postId;
  final String? flagTitle;
  final String? flagBody;

  @override
  State<FlaggedCommentDetailScreen> createState() =>
      _FlaggedCommentDetailScreenState();
}

class _FlaggedCommentDetailScreenState
    extends State<FlaggedCommentDetailScreen> {
  Comment? _comment;
  Post? _post;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    var postId = widget.postId;
    if (widget.commentId != null) {
      final result = await getIt<CommentRepo>().getCommentById(
        widget.commentId!,
      );
      result.when(
        success: (data) {
          _comment = Comment.fromJson(data);
          final post = data['post'];
          if (post is Map) postId ??= int.tryParse('${post['id']}');
        },
        failure: (error) {
          // Gone is an answer, not a failure.
          if (error.statusCode != 404) _error = error.message ?? '';
        },
      );
    }
    // Read on its own: the copy inside the comment has no counts.
    if (_error == null && postId != null) {
      final result = await getIt<FeedRepo>().getPostById(postId!);
      result.whenOrNull(success: (post) => _post = post);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final muted = RiffText.s13.copyWith(color: p.muted);
    return Scaffold(
      backgroundColor: p.background,
      appBar: RiffAppBar(title: s.flaggedComment),
      body: RiffColumn(
        child: ListView(
          children: [
            FlagBanner(
              title: widget.flagTitle ?? s.yourCommentFlagged,
              body: widget.flagBody,
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: RiffSpinner()),
              )
            else if (_error != null)
              AppErrorWidget(message: _error, onRetry: _fetch)
            else ...[
              if (_comment == null)
                Padding(
                  padding: EdgeInsets.all(24.r),
                  child: Text(
                    s.commentUnavailable,
                    textAlign: TextAlign.center,
                    style: RiffText.s15.copyWith(color: p.muted),
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.all(16.r),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RiffAvatar(
                        seed: _comment!.author?.id ?? '',
                        imageUrl: _comment!.author?.profileImageUrl,
                        size: 38,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _comment!.author?.fullName ?? s.unknown,
                              style: muted,
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              _comment!.content ?? '',
                              style: RiffText.s15.copyWith(color: p.text),
                            ),
                            SizedBox(height: 4.h),
                            Text(timeAgo(_comment!.createdAt), style: muted),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (_post != null) ...[
                Divider(height: 1, color: p.line),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                  child: Text(s.commentWasOnPost, style: muted),
                ),
                PostItem(post: _post!, disableTap: true),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
