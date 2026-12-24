// Fullscreen Image Viewer — supports single image or swipeable gallery
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/utils/media_url.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_content.dart';
import 'package:riff/generated/l10n.dart';

class FullScreenImage extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  /// Whether [images] are on-device file paths rather than URLs.
  ///
  /// Explicit rather than sniffed: a leading `/` is ambiguous — it means a
  /// local path for a chat image still uploading, and a legacy relative URL to
  /// be resolved against the API host for older posts (see [MediaUrl.resolve]).
  final bool isLocalFile;

  const FullScreenImage({
    super.key,
    required this.images,
    this.initialIndex = 0,
  }) : isLocalFile = false;

  /// Convenience constructor for a single image URL.
  FullScreenImage.single({super.key, required String imageUrl})
    : images = [imageUrl],
      initialIndex = 0,
      isLocalFile = false;

  /// A single image that hasn't been uploaded yet, read straight off disk.
  FullScreenImage.localFile({super.key, required String path})
    : images = [path],
      initialIndex = 0,
      isLocalFile = true;

  @override
  State<FullScreenImage> createState() => _FullScreenImageState();
}

class _FullScreenImageState extends State<FullScreenImage> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static final _broken = RiffIcon(
    RiffIcons.image,
    size: 48.r,
    color: RiffPalette.dark.muted,
  );

  Widget _image(String source) => widget.isLocalFile
      ? Image.file(
          File(source),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _broken,
        )
      : CachedNetworkImage(
          imageUrl: MediaUrl.resolveOrEmpty(source),
          fit: BoxFit.contain,
          placeholder: (_, __) => RiffSpinner(color: RiffPalette.dark.text),
          errorWidget: (_, __, ___) => _broken,
        );

  @override
  Widget build(BuildContext context) {
    final total = widget.images.length;
    // Photos are always seen on black, whatever the theme.
    const p = RiffPalette.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: total,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (_, i) => InteractiveViewer(
                child: Center(child: _image(widget.images[i])),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0x8C000000),
                      ),
                      icon: RiffIcon(RiffIcons.close, size: 24, color: p.text),
                    ),
                    Expanded(
                      child: total == 1
                          ? const SizedBox.shrink()
                          : Text(
                              S
                                  .of(context)
                                  .photoCounter(
                                    '${_currentIndex + 1}',
                                    '$total',
                                  ),
                              textAlign: TextAlign.center,
                              style: RiffText.s15.copyWith(color: p.text),
                            ),
                    ),
                    // As wide as the close button, to centre the count.
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
            if (total > 1)
              Positioned(
                bottom: 40.h,
                left: 0,
                right: 0,
                child: PageDots(
                  count: total,
                  index: _currentIndex,
                  color: p.text,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
