import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/utils/media_url.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_record.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/post_detail_screen.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_tile.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Parts shared by your own profile and everyone else's.

/// A dark round button that stays readable over any photo or colour.
class StageButton extends StatelessWidget {
  const StageButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final RiffIcons icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Center(
    child: Tooltip(
      message: label,
      child: Material(
        color: const Color(0xB3130D12),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: RiffIcon(icon, size: 22, color: RiffPalette.dark.text),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The name in large type over the person's photo, or over their record when
/// they have none. Shrinks to a plain bar as the page scrolls.
class ProfileStage extends StatelessWidget {
  const ProfileStage({
    super.key,
    required this.seed,
    required this.name,
    required this.username,
    this.imageUrl,
    this.isPrivate = false,
    this.leading,
    this.action,
    this.notice,
    this.busy = false,
    this.onOpenPhoto,
  });

  final String seed;
  final String name;
  final String username;
  final String? imageUrl;
  final bool isPrivate;
  final Widget? leading;
  final Widget? action;

  /// A short status, such as "Offline, saved 8 min ago".
  final String? notice;

  /// A new photo is uploading.
  final bool busy;
  final VoidCallback? onOpenPhoto;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final url = MediaUrl.resolve(imageUrl);
    final safe = MediaQuery.paddingOf(context);
    final top = safe.top;
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: p.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 56,
      leadingWidth: 64,
      leading: leading,
      expandedHeight: 300.h,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final collapsed = constraints.maxHeight < top + 56 + 24;
          // The stage is dark in both themes; the bar it shrinks to is not.
          final lightIcons =
              !collapsed || Theme.of(context).brightness == Brightness.dark;
          return AnnotatedRegion(
            value: lightIcons
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: collapsed
                ? SafeArea(
                    bottom: false,
                    child: Container(
                      height: 56,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 72),
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RiffText.s18.copyWith(color: p.text),
                      ),
                    ),
                  )
                : FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: _picture(context, url, safe),
                  ),
          );
        },
      ),
      actions: [if (action != null) action!, const SizedBox(width: 12)],
    );
  }

  Widget _picture(BuildContext context, String? url, EdgeInsets safe) {
    final top = safe.top;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final start = 16.w + (rtl ? safe.right : safe.left);
    final end = 16.w + (rtl ? safe.left : safe.right);
    final art = RiffArt.forPerson(seed);
    const ink = Colors.white;
    // The room takes on the colour of the record that is playing in it.
    final glow = Color.lerp(RiffPalette.dark.background, art.color, .42)!;
    final words = name.trim().split(RegExp(r'\s+'));
    final stage = Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topEnd.resolve(
                Directionality.of(context),
              ),
              end: AlignmentDirectional.bottomStart.resolve(
                Directionality.of(context),
              ),
              colors: [glow, RiffPalette.dark.background],
            ),
          ),
        ),
        if (url == null)
          PositionedDirectional(
            end: -96.w,
            top: top - 30.h,
            child: SizedBox.square(
              dimension: 300.r,
              child: RiffRecord.of(seed),
            ),
          )
        else ...[
          CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => const SizedBox.shrink(),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(0, -.3),
                end: Alignment.bottomCenter,
                colors: [Color(0x00130D12), Color(0xE6130D12)],
              ),
            ),
          ),
        ],
        PositionedDirectional(
          start: start,
          end: end,
          bottom: 20.h,
          // The stage has a fixed height, so its type stops growing before it
          // would run out of room. The rest of the page scales in full.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.15,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  // First and last name on their own lines.
                  words.length == 2 ? words.join('\n') : name,
                  semanticsLabel: name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RiffText.s34.copyWith(
                    color: ink,
                    fontSize: _nameSize(name),
                    height: 1.02,
                    letterSpacing: -.8,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '@$username',
                        textDirection: TextDirection.ltr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RiffText.s15.copyWith(
                          color: ink.withValues(alpha: .8),
                        ),
                      ),
                    ),
                    if (isPrivate) ...[
                      SizedBox(width: 6.w),
                      RiffIcon(
                        RiffIcons.lock,
                        size: 16.r,
                        color: ink,
                        label: S.of(context).privateAccount,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        if (notice != null)
          PositionedDirectional(
            start: start,
            top: top + 13,
            child: Container(
              constraints: BoxConstraints(maxWidth: 260.w),
              padding: const EdgeInsets.fromLTRB(9, 6, 12, 6),
              decoration: BoxDecoration(
                color: RiffPalette.ink,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RiffIcon(
                    RiffIcons.cloudOff,
                    size: 17,
                    color: RiffPalette.dark.text,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      notice!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RiffText.s13.copyWith(
                        color: RiffPalette.dark.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (busy)
          Center(
            child: Container(
              width: 60,
              height: 60,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: RiffPalette.ink,
                shape: BoxShape.circle,
              ),
              child: const RiffSpinner(size: 30, color: RiffPalette.accent),
            ),
          ),
      ],
    );
    if (url == null || onOpenPhoto == null) return stage;
    return GestureDetector(onTap: onOpenPhoto, child: stage);
  }

  /// Big, but small enough that the longest word still fits on one line.
  static double _nameSize(String name) {
    final longest = name
        .split(RegExp(r'\s+'))
        .fold(0, (n, word) => word.length > n ? word.length : n);
    if (longest > 14) return 20;
    if (longest > 10) return 26;
    if (longest > 7) return 34;
    return 42;
  }
}

/// Posts, followers and following. A null callback leaves a number unlinked.
class ProfileCounts extends StatelessWidget {
  const ProfileCounts({
    super.key,
    required this.posts,
    required this.followers,
    required this.following,
    this.onFollowers,
    this.onFollowing,
  });

  final int posts;
  final int followers;
  final int following;
  final VoidCallback? onFollowers;
  final VoidCallback? onFollowing;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    Widget count(int n, String label, [VoidCallback? onTap]) => Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
          child: Text.rich(
            TextSpan(
              text: NumberFormat.decimalPattern('en').format(n),
              style: RiffText.s18.copyWith(color: p.text),
              children: [
                TextSpan(
                  text: '  $label',
                  style: RiffText.s13.copyWith(color: p.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(8.w, 12.h, 8.w, 4.h),
      child: Wrap(
        spacing: 4.w,
        children: [
          count(posts, posts == 1 ? s.postLabel : s.postsLabel),
          count(followers, s.followersLabel, onFollowers),
          count(following, s.followingLabel, onFollowing),
        ],
      ),
    );
  }
}

/// The buttons under a profile's numbers. A button as wide as an open iPhone
/// Duo looks like a bar, so they stop growing.
class ProfileActions extends StatelessWidget {
  const ProfileActions({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: child,
    ),
  );
}

class ProfileBio extends StatelessWidget {
  const ProfileBio(this.bio, {super.key});

  final String? bio;

  @override
  Widget build(BuildContext context) {
    final text = bio?.trim() ?? '';
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 0),
      child: Text(
        text,
        style: RiffText.s15.copyWith(color: RiffPalette.of(context).text),
      ),
    );
  }
}

/// A profile's posts, or the reason there are none.
class ProfilePosts extends StatelessWidget {
  const ProfilePosts({super.key, required this.posts, this.onPost});

  final List<Post> posts;

  /// Offers to write the first post. Null on someone else's profile.
  final VoidCallback? onPost;

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return SliverToBoxAdapter(
        child: ProfileNote(
          icon: RiffIcons.note,
          title: S.of(context).noPostsYet,
          action: onPost == null
              ? null
              : RiffButton(
                  label: S.of(context).postBtn,
                  small: true,
                  onPressed: onPost,
                ),
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: riffGridColumns(context, 2),
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 8.w,
        ),
        itemCount: posts.length,
        itemBuilder: (context, i) => PostTile(
          key: ValueKey(posts[i].id),
          post: posts[i],
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PostDetailScreen(post: posts[i])),
          ),
        ),
      ),
    );
  }
}

/// A short explanation where the posts would be.
class ProfileNote extends StatelessWidget {
  const ProfileNote({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });

  final RiffIcons icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(28.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 34.w, vertical: 36.h),
      child: Column(
        children: [
          Container(
            width: 72.r,
            height: 72.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.raised, shape: BoxShape.circle),
            child: RiffIcon(icon, size: 32.r, color: p.text),
          ),
          SizedBox(height: 16.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: RiffText.s18.copyWith(color: p.text),
          ),
          if (body != null) ...[
            SizedBox(height: 8.h),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: RiffText.s15.copyWith(color: p.muted),
            ),
          ],
          if (action != null) ...[SizedBox(height: 14.h), action!],
        ],
      ),
    );
  }
}

/// Stands in for a whole profile while it loads.
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return ColoredBox(
      color: p.background,
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Container(
            height: 300.h + MediaQuery.paddingOf(context).top,
            color: p.surface,
            padding: EdgeInsets.all(16.r),
            alignment: AlignmentDirectional.bottomStart,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RiffSkeleton(width: 190, height: 36),
                SizedBox(height: 10),
                RiffSkeleton(width: 110, height: 14),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 18.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: 20.w,
                  children: const [
                    RiffSkeleton(width: 70, height: 14),
                    RiffSkeleton(width: 90, height: 14),
                    RiffSkeleton(width: 90, height: 14),
                  ],
                ),
                SizedBox(height: 18.h),
                const RiffSkeleton(width: 343, height: 54, radius: 27),
              ],
            ),
          ),
          const _GridBlocks(),
        ],
      ),
    );
  }
}

/// Grey blocks where a grid of posts will be.
class ProfileGridSkeleton extends StatelessWidget {
  const ProfileGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) =>
      const SliverToBoxAdapter(child: _GridBlocks());
}

class _GridBlocks extends StatelessWidget {
  const _GridBlocks();

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: riffGridColumns(context, 2),
    mainAxisSpacing: 8.w,
    crossAxisSpacing: 8.w,
    shrinkWrap: true,
    padding: EdgeInsets.symmetric(horizontal: 10.w),
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (var i = 0; i < 6; i++)
        DecoratedBox(
          decoration: BoxDecoration(
            color: RiffPalette.of(context).surface,
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
    ],
  );
}

/// The menu button on your own profile, which is a tab with no app bar.
class ProfileMenuButton extends StatelessWidget {
  const ProfileMenuButton({super.key});

  @override
  Widget build(BuildContext context) => StageButton(
    icon: RiffIcons.menu,
    label: MaterialLocalizations.of(context).openAppDrawerTooltip,
    onPressed: () => Scaffold.of(context).openDrawer(),
  );
}

/// Your profile when it could not be loaded and there is no saved copy. Keeps
/// the menu, so settings and log out stay within reach.
class ProfileUnavailable extends StatelessWidget {
  const ProfileUnavailable({super.key, this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: RiffPalette.of(context).background,
    child: SafeArea(
      child: Column(
        children: [
          Container(
            height: 56,
            alignment: AlignmentDirectional.centerEnd,
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: const SizedBox(width: 40, child: ProfileMenuButton()),
          ),
          Expanded(
            child: AppErrorWidget(message: message, onRetry: onRetry),
          ),
        ],
      ),
    ),
  );
}
