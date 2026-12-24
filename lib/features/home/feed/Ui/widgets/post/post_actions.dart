import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_tile.dart';
import 'package:riff/generated/l10n.dart';

class PostActions extends StatelessWidget {
  final bool isLiked;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final int viewsCount;
  final VoidCallback onLikeTap;
  final VoidCallback onCommentTap;
  final VoidCallback onShareTap;

  /// Opens the list of people who liked the post.
  ///
  /// Split from [onLikeTap] deliberately: the heart toggles your own like, the
  /// number next to it shows whose likes they are. Putting both on one target
  /// would mean you can't look without also liking.
  final VoidCallback? onLikeCountTap;

  const PostActions({
    super.key,
    required this.isLiked,
    required this.likeCount,
    required this.commentCount,
    required this.shareCount,
    this.viewsCount = 0,
    required this.onLikeTap,
    required this.onCommentTap,
    required this.onShareTap,
    this.onLikeCountTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return Row(
      children: [
        Expanded(
          // Shrinks rather than overflows when the system text is large.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              children: [
                _ActionButton(
                  icon: isLiked ? RiffIcons.heartFilled : RiffIcons.heart,
                  iconColor: isLiked ? RiffPalette.danger : p.text,
                  name: isLiked ? s.unlike : s.likeBtn,
                  count: likeCount,
                  onTap: onLikeTap,
                  onCountTap: likeCount > 0 ? onLikeCountTap : null,
                  countName: s.seeLikes,
                ),
                SizedBox(width: 8.w),
                _ActionButton(
                  icon: RiffIcons.chat,
                  iconColor: p.text,
                  name: s.commentsLabel,
                  count: commentCount,
                  onTap: onCommentTap,
                ),
                SizedBox(width: 8.w),
                _ActionButton(
                  icon: RiffIcons.share,
                  iconColor: p.text,
                  name: s.shareBtn,
                  count: shareCount,
                  onTap: onShareTap,
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Semantics(
          label: s.viewsLabel,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RiffIcon(RiffIcons.eye, size: 17.r, color: p.muted),
              SizedBox(width: 5.w),
              Text(
                compactCount(viewsCount),
                style: RiffText.s13.copyWith(color: p.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _ActionButton — animated icon + count with press-scale feedback
// ─────────────────────────────────────────────────────────────────────────────

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.icon,
    required this.iconColor,
    required this.name,
    required this.count,
    required this.onTap,
    this.onCountTap,
    this.countName,
  });

  final RiffIcons icon;
  final Color iconColor;

  /// Read out by a screen reader, since the button shows only an icon.
  final String name;
  final int count;
  final VoidCallback onTap;

  /// When set, the count becomes its own tap target instead of part of the
  /// icon's. Null leaves the whole button behaving as one.
  final VoidCallback? onCountTap;
  final String? countName;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.82,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) => _controller.forward();
  void _onTapUp(TapUpDetails _) {
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: RiffPalette.of(context).raised,
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 30.h),
        child: _content(),
      ),
    ),
  );

  Widget _content() {
    final onCountTap = widget.onCountTap;

    final icon = Semantics(
      button: true,
      label: widget.name,
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        behavior: HitTestBehavior.opaque,
        child: ScaleTransition(
          scale: _scale,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon — AnimatedSwitcher handles liked ↔ unliked swap
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: CurvedAnimation(
                    parent: anim,
                    curve: Curves.easeOutBack,
                  ),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: RiffIcon(
                  widget.icon,
                  key: ValueKey(widget.icon),
                  size: 21.r,
                  color: widget.iconColor,
                ),
              ),
              // The count stays inside the icon's tap target unless it has been
              // given one of its own.
              if (onCountTap == null) ...[SizedBox(width: 5.w), _count()],
            ],
          ),
        ),
      ),
    );

    if (onCountTap == null) return icon;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        Semantics(
          button: true,
          hint: widget.countName,
          child: GestureDetector(
            onTap: onCountTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              // Padding rather than a SizedBox gap, so the count has a target big
              // enough to hit without stealing area from the icon.
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
              child: _count(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _count() => AnimatedSwitcher(
    duration: const Duration(milliseconds: 200),
    transitionBuilder: (child, anim) => FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -0.35),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
    child: Text(
      compactCount(widget.count),
      key: ValueKey(compactCount(widget.count)),
      style: RiffText.s13.strong.copyWith(color: RiffPalette.of(context).text),
    ),
  );
}
