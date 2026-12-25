import 'package:flutter/material.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/data/repos/feed_repo.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_item.dart';
import 'package:riff/features/home/notifications/UI/flag_banner.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// A post of the user's that was reported, under the reason why.
class FlaggedPostDetailScreen extends StatefulWidget {
  const FlaggedPostDetailScreen({
    super.key,
    required this.postId,
    this.flagTitle,
    this.flagBody,
  });

  /// Null for notifications from before the post was recorded with them.
  final int? postId;
  final String? flagTitle;
  final String? flagBody;

  @override
  State<FlaggedPostDetailScreen> createState() =>
      _FlaggedPostDetailScreenState();
}

class _FlaggedPostDetailScreenState extends State<FlaggedPostDetailScreen> {
  Post? _post;
  String? _error;
  late bool _loading = widget.postId != null;

  @override
  void initState() {
    super.initState();
    if (widget.postId != null) _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await getIt<FeedRepo>().getPostById(widget.postId!);
    if (!mounted) return;
    setState(() {
      _loading = false;
      result.when(
        success: (post) => _post = post,
        failure: (error) => _error = error.message ?? '',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: RiffAppBar(title: s.flaggedPost),
      body: RiffColumn(
        child: ListView(
          children: [
            FlagBanner(
              title: widget.flagTitle ?? s.yourPostFlagged,
              body: widget.flagBody,
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: RiffSpinner()),
              )
            else if (_error != null)
              AppErrorWidget(message: _error, onRetry: _fetch)
            else if (_post != null)
              PostItem(post: _post!, disableTap: true),
          ],
        ),
      ),
    );
  }
}
