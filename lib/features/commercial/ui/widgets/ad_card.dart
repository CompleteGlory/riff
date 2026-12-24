import 'package:flutter/material.dart';
import 'package:riff/features/commercial/data/models/ad.dart';
import 'package:riff/features/commercial/data/repos/ad_repo.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_media.dart';
import 'package:riff/core/utils/media_url.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:riff/generated/l10n.dart';

class AdCard extends StatefulWidget {
  final Ad ad;
  final AdRepo adRepo;

  const AdCard({super.key, required this.ad, required this.adRepo});

  @override
  State<AdCard> createState() => _AdCardState();
}

class _AdCardState extends State<AdCard> {
  bool _viewTracked = false;

  @override
  void initState() {
    super.initState();
    _trackView();
  }

  void _trackView() {
    if (_viewTracked) return;
    _viewTracked = true;
    widget.adRepo.trackView(widget.ad.id);
  }

  Future<void> _openLink() async {
    var link = widget.ad.link;
    if (link == null || link.isEmpty) return;
    if (!link.startsWith('http://') && !link.startsWith('https://')) {
      link = 'https://$link';
    }
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;
    final media = ad.media ?? [];
    final storeName = ad.storeManager?.storeName ?? S.of(context).sponsored;

    final hasLink = ad.link != null && ad.link!.isNotEmpty;

    final p = RiffPalette.of(context);
    return Semantics(
      button: hasLink,
      child: GestureDetector(
        onTap: hasLink ? _openLink : null,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.line)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
                child: Row(
                  children: [
                    RiffAvatar(
                      seed: storeName,
                      imageUrl: ad.storeManager?.storeLogo,
                      size: 42,
                    ),
                    SizedBox(width: 11.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            storeName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RiffText.s15.copyWith(color: p.text),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            S.of(context).sponsored,
                            style: RiffText.s13.copyWith(color: p.muted),
                          ),
                        ],
                      ),
                    ),
                    if (hasLink)
                      RiffIcon(RiffIcons.link, size: 20.r, color: p.muted),
                  ],
                ),
              ),
              if (ad.caption != null && ad.caption!.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                  child: Text(
                    ad.caption!,
                    style: RiffText.s15.copyWith(color: p.text),
                  ),
                ),
              if (media.isNotEmpty)
                _AdMedia(
                  mediaUrls: media.map(MediaUrl.resolveOrEmpty).toList(),
                  isVideo: isVideoUrl(media.first),
                ),
              if (media.isEmpty) SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Media sub-widget ──────────────────────────────────────────────────────────

class _AdMedia extends StatefulWidget {
  final List<String> mediaUrls;
  final bool isVideo;

  const _AdMedia({required this.mediaUrls, required this.isVideo});

  @override
  State<_AdMedia> createState() => _AdMediaState();
}

class _AdMediaState extends State<_AdMedia> {
  VideoPlayerController? _controller;
  bool _videoReady = false;

  @override
  void initState() {
    super.initState();
    if (widget.isVideo && widget.mediaUrls.isNotEmpty) {
      _controller =
          VideoPlayerController.networkUrl(
              Uri.parse(
                MediaUrl.videoStream(widget.mediaUrls.first) ??
                    widget.mediaUrls.first,
              ),
            )
            ..initialize()
                .then((_) {
                  if (mounted) setState(() => _videoReady = true);
                  _controller!.setLooping(true);
                  _controller!.play();
                })
                .catchError((Object error) {
                  // Without an onError this rejection escapes into the zone and is
                  // reported as a fatal crash. An ad that will not decode should
                  // simply not play.
                  debugPrint('AdCard: video will not play — $error');
                  if (mounted) setState(() => _videoReady = false);
                });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isVideo) {
      if (!_videoReady) {
        return const AspectRatio(
          aspectRatio: 16 / 9,
          child: Center(child: RiffSpinner()),
        );
      }
      return AspectRatio(
        aspectRatio: _controller!.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_controller!),
            GestureDetector(
              onTap: () {
                setState(() {
                  _controller!.value.isPlaying
                      ? _controller!.pause()
                      : _controller!.play();
                });
              },
              behavior: HitTestBehavior.opaque,
              child: Container(color: Colors.transparent),
            ),
          ],
        ),
      );
    }

    // Several photos show the first only.
    return AspectRatio(
      aspectRatio: 1.1,
      child: PostMedia(widget.mediaUrls.first),
    );
  }
}
