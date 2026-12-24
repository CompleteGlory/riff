import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/helpers/time_ago.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/linkified_text.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_media.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/generated/l10n.dart';

/// The post being shared, quoted inside the share.
class SharedPostCard extends StatelessWidget {
  const SharedPostCard({
    super.key,
    required this.originalPost,
    this.onTap,
    this.onRaised = false,
  });

  final Post originalPost;
  final VoidCallback? onTap;

  /// On a sheet, whose colour the card would otherwise share.
  final bool onRaised;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final author = originalPost.author;
    final media = (originalPost.media ?? []).where((m) => m.isNotEmpty);
    final text = originalPost.content ?? '';
    final style = RiffText.s14.copyWith(color: p.text);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: onRaised ? p.raised : p.surface,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.all(12.r),
              child: Row(
                children: [
                  RiffAvatar(
                    seed: author?.id ?? '',
                    imageUrl: author?.profileImageUrl,
                    size: 32,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          author?.fullName ??
                              author?.username ??
                              S.of(context).unknown,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style.strong,
                        ),
                        Text(
                          timeAgo(originalPost.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RiffText.s12.copyWith(color: p.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (media.isNotEmpty)
              SizedBox(
                height: 170.h,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PostMedia(media.first),
                    if (isVideoUrl(media.first)) const PlayMark(size: 44),
                  ],
                ),
              ),
            if (text.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  12.w,
                  media.isEmpty ? 0 : 12.h,
                  12.w,
                  12.h,
                ),
                child: LinkifiedText(
                  text: text,
                  style: style,
                  linkStyle: style.copyWith(color: p.accentText),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
