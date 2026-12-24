import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/utils/media_url.dart';
import 'package:riff/core/widgets/linkified_text.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/fullscsreen_image.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_media.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/generated/l10n.dart';

/// What a post says, with its photos and videos inset under it.
class PostContent extends StatelessWidget {
  const PostContent({
    super.key,
    required this.post,
    required this.onDoubleTap,
    required this.onVideoTap,
    this.heart,
  });

  final Post post;
  final VoidCallback onDoubleTap;
  final VoidCallback onVideoTap;

  /// Drawn over the media while it plays. Null when there is nothing to show.
  final Animation<double>? heart;

  @override
  Widget build(BuildContext context) {
    final media = (post.media ?? []).where((e) => e.isNotEmpty).toList();
    final text = post.content ?? '';
    // A short thought with nothing beside it is the post, so it reads as one.
    final large =
        media.isEmpty &&
        text.length <= 90 &&
        post.originalPost == null &&
        post.originalPostDeleted != true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (text.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, large ? 6.h : 0, 16.w, 12.h),
            child: CopyablePostText(text: text, large: large),
          ),
        if (media.isNotEmpty)
          Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: _Gallery(
                  media: media,
                  onDoubleTap: onDoubleTap,
                  onVideoTap: onVideoTap,
                ),
              ),
              if (heart != null)
                IgnorePointer(
                  child: ScaleTransition(
                    scale: heart!,
                    child: RiffIcon(
                      RiffIcons.heartFilled,
                      size: 90.r,
                      color: RiffPalette.danger,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// One photo or video at a time, swiped sideways when there are more.
class _Gallery extends StatefulWidget {
  const _Gallery({
    required this.media,
    required this.onDoubleTap,
    required this.onVideoTap,
  });

  final List<String> media;
  final VoidCallback onDoubleTap;
  final VoidCallback onVideoTap;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  void _open(String url) {
    if (isVideoUrl(url)) {
      widget.onVideoTap();
      return;
    }
    final photos = widget.media.where((m) => !isVideoUrl(m)).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenImage(
          images: photos.map(MediaUrl.resolveOrEmpty).toList(),
          initialIndex: photos.indexOf(url),
        ),
      ),
    );
  }

  Widget _item(String url) => GestureDetector(
    onTap: () => _open(url),
    onDoubleTap: widget.onDoubleTap,
    child: Stack(
      fit: StackFit.expand,
      children: [PostMedia(url), if (isVideoUrl(url)) const PlayMark()],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final media = widget.media;
    final frame = ClipRRect(
      borderRadius: BorderRadius.circular(22.r),
      child: AspectRatio(
        aspectRatio: 1,
        child: media.length == 1
            ? _item(media.first)
            : PageView.builder(
                itemCount: media.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _item(media[i]),
              ),
      ),
    );
    if (media.length == 1) return frame;
    return Column(
      children: [
        Stack(
          children: [
            frame,
            PositionedDirectional(
              top: 12.h,
              end: 12.w,
              child: IgnorePointer(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xB3000000),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    '${_index + 1}/${media.length}',
                    textDirection: TextDirection.ltr,
                    style: RiffText.s13.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        PageDots(count: media.length, index: _index, color: p.text),
      ],
    );
  }
}

/// Which page of several is showing.
class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.index,
    required this.color,
  });

  final int count;
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            width: i == index ? 16.w : 6.w,
            height: 6,
            decoration: BoxDecoration(
              color: color.withValues(alpha: i == index ? 1 : .35),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    ),
  );
}

/// The body of a post, copied to the clipboard on a long press.
///
/// Long-press rather than [SelectableText]: the whole card is wrapped in a
/// `GestureDetector` that opens the post, and a `SelectableText` claims taps
/// over its own text — tapping a post's words would stop opening it, which is
/// a worse trade than losing partial selection. A long press costs nothing and
/// copies the whole body, which is what someone reaching for a link pasted
/// into a post actually wants.
///
/// The two gestures don't fight: a tap ends before the long-press timer fires,
/// so that recognizer rejects and the card's tap recognizer wins the arena.
///
/// Links inside the body are pressable — see [LinkifiedText]. That is a third
/// recognizer in the same arena and it resolves the same way: a link's own
/// recognizer only competes for touches landing on its glyphs, so tapping a
/// URL opens the URL, tapping the rest of the paragraph still opens the post,
/// and a long press anywhere copies.
@visibleForTesting
class CopyablePostText extends StatelessWidget {
  const CopyablePostText({super.key, required this.text, this.large = false});

  final String text;
  final bool large;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: text));
    unawaited(HapticFeedback.selectionClick());
    if (!context.mounted) return;
    showRiffSnack(context, S.of(context).postTextCopied, icon: RiffIcons.check);
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final style = (large ? RiffText.s24 : RiffText.s15).copyWith(color: p.text);
    return GestureDetector(
      // opaque so the whole line box responds, not just the glyphs.
      behavior: HitTestBehavior.opaque,
      onLongPress: () => _copy(context),
      child: LinkifiedText(
        text: text,
        style: style,
        linkStyle: style.copyWith(
          color: p.accentText,
          decoration: TextDecoration.underline,
          decorationColor: p.accentText,
        ),
      ),
    );
  }
}
