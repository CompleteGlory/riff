import 'package:flutter/material.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/data/repos/feed_repo.dart';
import 'package:riff/features/home/feed/Ui/widgets/comments/comment_sheet.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_item.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Navigates to a post by its numeric ID. Used by like / comment notifications.
/// When [openComments] is true the comment sheet is automatically shown after
/// the post loads.
class PostByIdScreen extends StatefulWidget {
  final int postId;
  final bool openComments;

  const PostByIdScreen({
    super.key,
    required this.postId,
    this.openComments = false,
  });

  @override
  State<PostByIdScreen> createState() => _PostByIdScreenState();
}

class _PostByIdScreenState extends State<PostByIdScreen> {
  Post? _post;
  String? _error;
  bool _loading = true;
  bool _commentsOpened = false;

  @override
  void initState() {
    super.initState();
    _fetchPost();
  }

  Future<void> _fetchPost() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await getIt<FeedRepo>().getPostById(widget.postId);
    if (!mounted) return;
    result.when(
      success: (post) {
        setState(() {
          _post = post;
          _loading = false;
        });
        if (widget.openComments && !_commentsOpened) {
          _commentsOpened = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _openComments();
          });
        }
      },
      failure: (err) => setState(() {
        _error = err.message ?? S.of(context).failedToLoad;
        _loading = false;
      }),
    );
  }

  void _openComments() => showComments(
    context,
    postId: widget.postId.toString(),
    // The post below reads its own count.
    onCountChanged: (_) {},
  );

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: RiffAppBar(title: S.of(context).postScreenTitle),
      body: RiffColumn(
        child: _loading
            ? const Center(child: RiffSpinner())
            : _post == null
            ? AppErrorWidget(message: _error, onRetry: _fetchPost)
            : RefreshIndicator(
                onRefresh: _fetchPost,
                color: p.accentText,
                backgroundColor: p.raised,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: PostItem(post: _post!, disableTap: true),
                ),
              ),
      ),
    );
  }
}
