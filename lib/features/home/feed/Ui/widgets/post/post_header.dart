import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/helpers/time_ago.dart';
import 'package:riff/core/routing/animated_page_route.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_options.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:riff/generated/l10n.dart';

/// Who posted and when, with the post's menu.
class PostHeader extends StatelessWidget {
  const PostHeader({super.key, required this.post});

  final Post post;

  void _openProfile(BuildContext context) {
    final authorId = post.author?.id;
    if (authorId == null) return;
    Navigator.push(
      context,
      FadeSlidePageRoute(
        page: withHomeCubit(context, UserProfileScreen(userId: authorId)),
      ),
    );
  }

  Future<void> _openOptions(BuildContext context) async {
    final myId = await SharedPrefHelper.getString(SharedPrefKeys.userId) ?? '';
    if (!context.mounted) return;
    showPostOptions(
      isMine: post.author?.id == myId,
      context: context,
      post: post,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final isShare =
        post.originalPost != null || post.originalPostDeleted == true;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _openProfile(context),
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                RiffAvatar(
                  seed: post.author?.id ?? '',
                  imageUrl: post.author?.profileImageUrl,
                  size: 42,
                ),
                SizedBox(width: 11.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author?.fullName ?? s.unknown,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RiffText.s15.copyWith(color: p.text),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        [
                          if (isShare) s.sharedAPost,
                          timeAgo(post.createdAt),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RiffText.s13.copyWith(color: p.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: s.postOptionsLabel,
          onPressed: () => _openOptions(context),
          icon: RiffIcon(RiffIcons.more, size: 22.r, color: p.muted),
        ),
      ],
    );
  }
}
