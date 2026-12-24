import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_media.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/generated/l10n.dart';

/// 9800 → "9.8k", as every tile shows it.
String compactCount(int n) {
  String short(double value, String unit) {
    final text = value.toStringAsFixed(1);
    return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}$unit';
  }

  if (n >= 1000000) return short(n / 1000000, 'm');
  if (n >= 1000) return short(n / 1000, 'k');
  return '$n';
}

/// A post in a grid: its first photo or video, or its words when it has
/// neither.
class PostTile extends StatelessWidget {
  const PostTile({
    super.key,
    required this.post,
    required this.onTap,
    this.showAuthor = false,
  });

  final Post post;
  final VoidCallback onTap;

  /// Names the author in the corner instead of counting views.
  final bool showAuthor;

  /// The post's own media, or the media of the post it shares.
  static String? _mediaOf(Post post) {
    for (final list in [post.media, post.originalPost?.media]) {
      for (final url in list ?? const <String>[]) {
        if (url.isNotEmpty) return url;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final media = _mediaOf(post);
    final isVideo = media != null && isVideoUrl(media);
    final isShare = post.originalPost != null;
    final corner = showAuthor
        ? (post.author?.fullName ?? '')
        : (post.viewsCount ?? 0) > 0
        ? compactCount(post.viewsCount!)
        : '';

    return Semantics(
      button: true,
      label: [
        post.author?.fullName,
        post.content,
      ].where((t) => t != null && t.isNotEmpty).join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: media == null
              ? _WithoutMedia(post: post, corner: corner)
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    PostMedia(media),
                    // Photos can be any colour, so text over them brings its own
                    // background.
                    if (corner.isNotEmpty)
                      const Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.center,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x00000000), Color(0x99000000)],
                            ),
                          ),
                        ),
                      ),
                    if (corner.isNotEmpty)
                      PositionedDirectional(
                        start: 10.w,
                        end: 8.w,
                        bottom: 8.h,
                        child: Text(
                          corner,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RiffText.s13.strong.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    if (isVideo)
                      PositionedDirectional(
                        end: 8.w,
                        top: 8.h,
                        child: const _Mark(RiffIcons.play),
                      ),
                    if (isShare)
                      PositionedDirectional(
                        start: 8.w,
                        top: 8.h,
                        child: const _Mark(RiffIcons.repeat),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark(this.icon);

  final RiffIcons icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(4.r),
    decoration: const BoxDecoration(
      color: Color(0x8C000000),
      shape: BoxShape.circle,
    ),
    child: RiffIcon(icon, size: 16.r, color: Colors.white),
  );
}

/// Words, a music link, or a share whose original is gone.
class _WithoutMedia extends StatelessWidget {
  const _WithoutMedia({required this.post, required this.corner});

  final Post post;
  final String corner;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final text = post.content?.isNotEmpty == true
        ? post.content!
        : post.originalPost?.content ?? '';
    final words = Text(
      text,
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
      style: RiffText.s14.strong.copyWith(color: p.text),
    );

    final Widget child;
    if (post.originalPostDeleted == true) {
      child = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: RiffIcon(RiffIcons.eyeOff, size: 24.r, color: p.muted),
          ),
          SizedBox(height: 8.h),
          Flexible(
            child: Text(
              text.isEmpty ? S.of(context).postUnavailableTitle : text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: RiffText.s12.copyWith(color: p.muted),
            ),
          ),
        ],
      );
    } else if (post.sourceUrl?.isNotEmpty == true) {
      final platform = post.sourcePlatform ?? '';
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(color: p.text, shape: BoxShape.circle),
            child: RiffIcon(RiffIcons.play, size: 17.r, color: p.background),
          ),
          const Spacer(),
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: RiffText.s13.copyWith(color: p.text),
          ),
          if (platform.isNotEmpty)
            Text(
              platform[0].toUpperCase() + platform.substring(1),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RiffText.s12.copyWith(color: p.muted),
            ),
        ],
      );
    } else {
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: words),
          if (corner.isNotEmpty)
            Text(
              corner,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RiffText.s13.copyWith(color: p.muted),
            ),
        ],
      );
    }
    return Container(
      color: p.surface,
      padding: EdgeInsets.all(12.r),
      child: child,
    );
  }
}
