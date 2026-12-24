import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/utils/media_url.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:video_player/video_player.dart';

/// Media carries no type of its own, so the extension decides.
bool isVideoUrl(String url) {
  final lower = url.toLowerCase();
  return const ['.mp4', '.mov', '.webm', '.avi', '.mkv'].any(lower.endsWith);
}

/// One photo, or the first frame of a video, filling the space it is given.
class PostMedia extends StatefulWidget {
  const PostMedia(this.url, {super.key});

  final String url;

  @override
  State<PostMedia> createState() => _PostMediaState();
}

class _PostMediaState extends State<PostMedia> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    _loadVideoFrame();
  }

  @override
  void didUpdateWidget(covariant PostMedia old) {
    super.didUpdateWidget(old);
    // A list reuses a State when its posts change underneath it.
    if (old.url == widget.url) return;
    _controller?.dispose();
    _controller = null;
    _loadVideoFrame();
  }

  Future<void> _loadVideoFrame() async {
    final media = widget.url;
    if (!isVideoUrl(media)) return;
    final url = MediaUrl.resolveOrEmpty(media);
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(MediaUrl.videoStream(url) ?? url),
    );
    try {
      await controller.initialize();
      await controller.seekTo(Duration.zero);
      if (mounted && widget.url == media) {
        setState(() => _controller = controller);
        return;
      }
    } catch (_) {
      // Keeps its plain background.
    }
    controller.dispose();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    if (!isVideoUrl(widget.url)) {
      return CachedNetworkImage(
        imageUrl: MediaUrl.resolveOrEmpty(widget.url),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (_, __) => ColoredBox(color: p.raised),
        errorWidget: (_, __, ___) => ColoredBox(
          color: p.surface,
          child: Center(
            child: RiffIcon(RiffIcons.image, size: 26.r, color: p.muted),
          ),
        ),
      );
    }
    final video = _controller;
    return ColoredBox(
      color: RiffPalette.dark.surface,
      child: video == null
          ? const SizedBox.expand()
          : FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: video.value.size.width,
                height: video.value.size.height,
                child: VideoPlayer(video),
              ),
            ),
    );
  }
}

/// Says that a tap plays something.
class PlayMark extends StatelessWidget {
  const PlayMark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: size.r,
      height: size.r,
      decoration: const BoxDecoration(
        color: Color(0x8C000000),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: RiffIcon(RiffIcons.play, size: size.r * .5, color: Colors.white),
      ),
    ),
  );
}
