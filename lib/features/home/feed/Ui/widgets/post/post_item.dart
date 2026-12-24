import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/social/post_source_link.dart';
import 'package:riff/core/social/social_platform.dart';
import 'package:riff/core/social/social_platform_labels.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/Ui/widgets/comments/comment_sheet.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_header.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_content.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_actions.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/shared_post_card.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/share_sheet.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/unavailable_post_card.dart';
import 'package:riff/features/home/feed/Ui/post_detail_screen.dart';
import 'package:riff/features/home/follow/UI/follow_list_screen.dart';
import 'package:riff/core/routing/animated_page_route.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/reels/ui/reels_screen.dart';
import 'package:riff/features/home/feed/logic/cubit/posts/post_cubit.dart';
import 'package:riff/features/home/feed/logic/view_tracker.dart';
import 'package:riff/generated/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

class PostItem extends StatefulWidget {
  final Post post;
  final bool disableTap;

  /// A line above the author, such as why the post is here.
  final String? label;

  const PostItem({
    super.key,
    required this.post,
    this.disableTap = false,
    this.label,
  });

  @override
  State<PostItem> createState() => _PostItemState();
}

class _PostItemState extends State<PostItem>
    with SingleTickerProviderStateMixin {
  late bool isLiked;
  late int likeCount;
  late int commentCount;
  late int shareCount;
  late int viewsCount;
  bool showHeart = false;
  late AnimationController _heartController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    isLiked = widget.post.isLiked ?? false;
    likeCount = int.tryParse(widget.post.likesCount ?? '0') ?? 0;
    commentCount = int.tryParse(widget.post.commentsCount ?? '0') ?? 0;
    shareCount = widget.post.sharesCount ?? 0;
    viewsCount = widget.post.viewsCount ?? 0;
    // Record view when post enters the feed (fire-and-forget, deduplicated)
    ViewTracker.instance.track(widget.post.id);
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.5).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  /// The big heart that pops over the image on a like.
  ///
  /// Deliberately not awaited by [_toggleLike] — see the note there.
  Future<void> _playHeartBurst() async {
    if (!mounted) return;
    setState(() => showHeart = true);
    try {
      // from: 0 so a quick re-like restarts the burst instead of no-opping on
      // an already-completed controller.
      await _heartController.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 200));
      await _heartController.reverse();
    } on TickerCanceled {
      // Scrolled away mid-animation; nothing to do.
    }
    if (mounted) setState(() => showHeart = false);
  }

  Future<void> _toggleLike() async {
    HapticFeedback.mediumImpact();

    final wasLiked = isLiked;

    // The burst plays *alongside* the state change, not before it. This used to
    // be awaited first — 400 ms forward, 200 ms hold, 400 ms reverse — so the
    // icon and the count sat frozen for a full second on every like. The
    // network was never the delay: PostCubit.toggleLike applies its optimistic
    // update before it touches the wire.
    if (!wasLiked) unawaited(_playHeartBurst());

    await getIt<PostCubit>().toggleLike(
      widget.post,
      // What's on screen, not what the server said when the feed loaded.
      // Nothing writes back to the Post model, so a second tap recomputed from
      // the same stale value and sent another *like* instead of an unlike.
      currentIsLiked: isLiked,
      currentLikeCount: likeCount,
      onOptimisticUpdate: (newIsLiked, newLikeCount) {
        if (!mounted) return;
        setState(() {
          isLiked = newIsLiked;
          likeCount = newLikeCount;
        });
      },
      onRevert: () {
        if (!mounted) return;
        setState(() {
          isLiked = !isLiked;
          likeCount += isLiked ? 1 : -1;
        });
      },
      onError: (error) {
        // Fires from an async failure, so the row may be gone — `onRevert`
        // directly above already guards for the same reason.
        if (!mounted) return;
        showRiffSnack(context, S.of(context).failedToLikePost);
      },
    );
  }

  void _openComments() => showComments(
    context,
    postId: widget.post.id.toString(),
    // The sheet outlives this row when the feed rebuilds underneath it.
    onCountChanged: (count) {
      if (mounted) setState(() => commentCount = count);
    },
  );

  /// Opens the list of people who liked [post].
  void _openLikers(Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FollowListScreen.postLikers(
          postId: post.id,
          authorName: post.author?.username ?? '',
        ),
      ),
    );
  }

  void _sharePost() => showShareSheet(
    context,
    post: widget.post,
    onShared: () {
      if (mounted) setState(() => shareCount++);
    },
  );

  void _openPost(Post post) => Navigator.push(
    context,
    FadeSlidePageRoute(
      page: withHomeCubit(context, PostDetailScreen(post: post)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final post = widget.post;
    // Not just the share-sheet columns: a link pasted into the composer never
    // wrote them, so those posts had no affordance at all. See
    // resolvePostSourceLink.
    final source = resolvePostSourceLink(
      sourceUrl: post.sourceUrl,
      sourcePlatform: post.sourcePlatform,
      content: post.content,
    );

    return Container(
      margin: EdgeInsets.fromLTRB(10.w, 0, 10.w, 10.h),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.disableTap ? null : () => _openPost(post),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.label != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                    child: Row(
                      children: [
                        RiffIcon(
                          RiffIcons.flash,
                          size: 16.r,
                          color: p.accentText,
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            widget.label!,
                            style: RiffText.s13.strong.copyWith(
                              color: p.accentText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    14.w,
                    14.h,
                    4.w,
                    12.h,
                  ),
                  child: PostHeader(post: post),
                ),
                PostContent(
                  post: post,
                  onDoubleTap: _toggleLike,
                  heart: showHeart ? _scaleAnimation : null,
                  onVideoTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      fullscreenDialog: true,
                      builder: (_) => ReelsScreen(initialPost: post),
                    ),
                  ),
                ),
                if (post.originalPost != null)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: SharedPostCard(
                      onRaised: true,
                      originalPost: post.originalPost!,
                      onTap: () => _openPost(post.originalPost!),
                    ),
                  )
                // The original was deleted; the share stays, quoting nothing.
                else if (post.originalPostDeleted == true)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: const UnavailablePostCard(),
                  ),
              ],
            ),
          ),
          // Outside the area that opens the post, so it gets its own press.
          if (source != null)
            _SourceLink(platform: source.platform, url: source.url),
          Padding(
            padding: EdgeInsets.fromLTRB(10.w, 12.h, 16.w, 12.h),
            child: PostActions(
              isLiked: isLiked,
              likeCount: likeCount,
              commentCount: commentCount,
              shareCount: shareCount,
              viewsCount: viewsCount,
              onLikeTap: _toggleLike,
              onLikeCountTap: () => _openLikers(post),
              onCommentTap: _openComments,
              onShareTap: _sharePost,
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the track or video this post links to, where it lives.
class _SourceLink extends StatelessWidget {
  const _SourceLink({required this.platform, required this.url});

  /// Null when the post carries a link from somewhere this build has no
  /// branding for. It then reads "Open link".
  final SocialPlatform? platform;
  final String url;

  Future<void> _open() async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final brand = platform;
    return Semantics(
      button: true,
      child: Container(
        margin: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 0),
        child: Material(
          color: p.raised,
          borderRadius: BorderRadius.circular(20.r),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _open,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              child: Row(
                children: [
                  Container(
                    width: 34.r,
                    height: 34.r,
                    decoration: BoxDecoration(
                      color: p.text,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: RiffIcon(
                        brand == null ? RiffIcons.link : RiffIcons.play,
                        size: 17.r,
                        color: p.background,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      brand?.openLabel(context) ?? neutralLinkLabel(context),
                      style: RiffText.s14.strong.copyWith(color: p.text),
                    ),
                  ),
                  RiffIcon(RiffIcons.next, size: 18.r, color: p.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
