import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/shared_post_card.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/logic/cubit/posts/post_cubit.dart';
import 'package:riff/generated/l10n.dart';

/// Shares [post], with a caption if the user writes one. [onShared] runs only
/// once the server has it.
void showShareSheet(
  BuildContext context, {
  required Post post,
  required VoidCallback onShared,
}) => showRiffSheet<void>(
  context,
  children: (_) => [_ShareSheet(post: post, onShared: onShared)],
);

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.post, required this.onShared});

  final Post post;
  final VoidCallback onShared;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final _caption = TextEditingController();
  bool _sending = false;
  bool _failed = false;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _sending = true;
      _failed = false;
    });
    final shared = await getIt<PostCubit>().sharePost(
      widget.post,
      caption: _caption.text.trim(),
    );
    // Told even if the sheet was swiped away meanwhile: the share exists.
    if (shared) widget.onShared();
    if (!mounted) return;
    if (shared) {
      Navigator.pop(context);
    } else {
      setState(() {
        _sending = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.shareBtn,
            style: RiffText.s18.copyWith(color: RiffPalette.of(context).text),
          ),
          SizedBox(height: 14.h),
          RiffField(
            label: s.writeCaption,
            controller: _caption,
            maxLines: 5,
            onRaised: true,
            capitalization: TextCapitalization.sentences,
            // Inside the sheet, which would cover a snackbar.
            error: _failed ? s.failedToSharePost : null,
          ),
          SizedBox(height: 14.h),
          SharedPostCard(originalPost: widget.post, onRaised: true),
          SizedBox(height: 16.h),
          RiffButton(label: s.shareBtn, loading: _sending, onPressed: _submit),
        ],
      ),
    );
  }
}
