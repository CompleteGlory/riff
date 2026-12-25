import 'package:flutter/material.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/utils/media_url.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_record.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_media.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_tile.dart';
import 'package:riff/features/home/follow/UI/widgets/follow_pill.dart';
import 'package:riff/core/social/post_source_link.dart';
import 'package:riff/core/widgets/linkified_text.dart';
import 'package:riff/core/social/social_platform_labels.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/Ui/widgets/comments/comment_sheet.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/share_sheet.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/feed/logic/cubit/posts/post_cubit.dart';
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:riff/features/home/feed/logic/view_tracker.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_options.dart';
import 'package:riff/features/home/feed/Ui/post_detail_screen.dart';
import 'package:riff/generated/l10n.dart';

/// Full-screen reel card.
class ReelItem extends StatefulWidget {
  final Post post;
  final bool isActive;
  final bool showBackButton;
  final VideoPlayerController? controller;
  final bool isReady;

  /// The video could not be played on this phone.
  final bool isBroken;

  /// Opens a new post, from the camera button at the top.
  final VoidCallback? onNewPost;

  const ReelItem({
    super.key,
    required this.post,
    required this.isActive,
    this.controller,
    this.isReady = false,
    this.isBroken = false,
    this.onNewPost,
    this.showBackButton = false,
  });

  @override
  State<ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  bool _showIcon = false;
  bool _lastActionWasPause = false;

  // Like / comment / share (optimistic)
  late bool _isLiked;
  late int _likeCount;
  late int _commentCount;
  late int _shareCount;

  String? _myUserId;

  // Slider drag
  bool _draggingSlider = false;
  double _sliderValue = 0;
  double _bufferedValue = 0;

  // Playback speed
  double _playbackSpeed = 1.0;
  bool _isFastForward = false; // true while long-pressing right side

  // Internal thumbnail controller (shows first frame while parent loads)
  VideoPlayerController? _thumbController;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked ?? false;
    _likeCount = int.tryParse(widget.post.likesCount ?? '0') ?? 0;
    _commentCount = int.tryParse(widget.post.commentsCount ?? '0') ?? 0;
    _shareCount = widget.post.sharesCount ?? 0;
    _loadMyId();
    ViewTracker.instance.track(widget.post.id);
    // Attach listener immediately if controller is already ready on first build.
    if (widget.isReady && widget.controller != null) {
      widget.controller!.addListener(_onControllerUpdate);
    } else {
      // Parent controller not ready yet — load a thumbnail controller so we
      // can show the first frame instead of a black screen.
      _loadThumb();
    }
  }

  String? _extractVideoUrl() =>
      MediaUrl.resolve(widget.post.media?.where(isVideoUrl).firstOrNull);

  Future<void> _loadThumb() async {
    final url = _extractVideoUrl();
    if (url == null) return;
    final c = VideoPlayerController.networkUrl(
      Uri.parse(MediaUrl.videoStream(url) ?? url),
    );
    try {
      await c.initialize();
      await c.seekTo(Duration.zero);
      if (mounted && !widget.isReady) {
        setState(() {
          _thumbController = c;
        });
      } else {
        c.dispose();
      }
    } catch (_) {
      c.dispose();
    }
  }

  void _disposeThumb() {
    _thumbController?.dispose();
    _thumbController = null;
  }

  @override
  void didUpdateWidget(ReelItem old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      // Controller instance swapped — reattach.
      old.controller?.removeListener(_onControllerUpdate);
      if (widget.isReady && widget.controller != null) {
        widget.controller!.addListener(_onControllerUpdate);
      }
    } else if (!old.isReady && widget.isReady) {
      // Controller became ready — attach now and drop thumbnail.
      widget.controller?.addListener(_onControllerUpdate);
      // Apply any speed that was set before controller was ready
      if (_playbackSpeed != 1.0) {
        widget.controller?.setPlaybackSpeed(_playbackSpeed);
      }
      _disposeThumb();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerUpdate);
    _disposeThumb();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (!mounted || _draggingSlider) return;
    final c = widget.controller;
    if (c == null) return;
    final dur = c.value.duration.inMilliseconds;
    if (dur <= 0) return;
    final pos = c.value.position.inMilliseconds.clamp(0, dur);

    // Compute how far the video has buffered (max buffered end / duration)
    double buffered = 0;
    for (final range in c.value.buffered) {
      final end = range.end.inMilliseconds;
      if (end > buffered * dur) buffered = end / dur;
    }

    setState(() {
      _sliderValue = pos / dur;
      _bufferedValue = buffered.clamp(0.0, 1.0);
    });
  }

  Future<void> _loadMyId() async {
    final id =
        await SharedPrefHelper.getString(SharedPrefKeys.userId) as String?;
    if (mounted) setState(() => _myUserId = id ?? '');
  }

  bool get _isOwnPost =>
      _myUserId != null &&
      _myUserId!.isNotEmpty &&
      widget.post.author?.id == _myUserId;

  // ── Tap to pause / resume ───────────────────────────────────────────────

  void _togglePlay() {
    final c = widget.controller;
    if (c == null || !widget.isReady) return;
    final wasPlaying = c.value.isPlaying;
    wasPlaying ? c.pause() : c.play();
    setState(() {
      _lastActionWasPause = wasPlaying;
      _showIcon = true;
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showIcon = false);
    });
  }

  // ── Double-tap to like ──────────────────────────────────────────────────

  void _toggleLike() async {
    HapticFeedback.mediumImpact();
    final postCubit = getIt<PostCubit>();
    final likedBefore = _isLiked;
    final countBefore = _likeCount;
    await postCubit.toggleLike(
      widget.post,
      currentIsLiked: _isLiked,
      currentLikeCount: _likeCount,
      onOptimisticUpdate: (newLiked, newCount) {
        if (mounted) {
          setState(() {
            _isLiked = newLiked;
            _likeCount = newCount;
          });
        }
      },
      onRevert: () {
        if (!mounted) return;
        setState(() {
          _isLiked = likedBefore;
          _likeCount = countBefore;
        });
      },
      onError: (_) {
        if (mounted) showRiffSnack(context, S.of(context).failedToLikePost);
      },
    );
  }

  // ── Comments ────────────────────────────────────────────────────────────

  void _openComments() => showComments(
    context,
    postId: widget.post.id.toString(),
    // The sheet outlives this reel when the pager moves on underneath it.
    onCountChanged: (count) {
      if (mounted) setState(() => _commentCount = count);
    },
  );

  void _sharePost() => showShareSheet(
    context,
    post: widget.post,
    onShared: () {
      if (mounted) setState(() => _shareCount++);
    },
  );

  // ── Playback speed ──────────────────────────────────────────────────────────

  void _setSpeed(double speed) {
    // Called from the options sheet, which outlives this reel: the sheet stays
    // up while the pager moves underneath it. The speed itself still applies —
    // the controller is not owned by this State — but the rebuild must not.
    if (mounted) setState(() => _playbackSpeed = speed);
    widget.controller?.setPlaybackSpeed(speed);
  }

  void _onLongPressRightStart(LongPressStartDetails _) {
    widget.controller?.setPlaybackSpeed(2.0);
    setState(() => _isFastForward = true);
  }

  void _onLongPressRightEnd(LongPressEndDetails _) {
    widget.controller?.setPlaybackSpeed(_playbackSpeed);
    setState(() => _isFastForward = false);
  }

  void _onLongPressRightCancel() {
    widget.controller?.setPlaybackSpeed(_playbackSpeed);
    setState(() => _isFastForward = false);
  }

  void _openOptions() => showPostOptions(
    isMine: _isOwnPost,
    context: context,
    post: widget.post,
    above: [
      if (_extractVideoUrl() != null)
        _SpeedPicker(speed: _playbackSpeed, onPicked: _setSpeed),
    ],
  );

  void _open(Widget page) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => withHomeCubit(context, page)),
  );

  void _goToAuthorProfile() {
    final authorId = widget.post.author?.id;
    if (authorId != null) _open(UserProfileScreen(userId: authorId));
  }

  /// What this post points at, from its stored share columns or from a link
  /// in its body.
  late final PostSourceLink? _source = resolvePostSourceLink(
    sourceUrl: widget.post.sourceUrl,
    sourcePlatform: widget.post.sourcePlatform,
    content: widget.post.content,
  );

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final playing = widget.isReady && controller != null;
    final padding = MediaQuery.paddingOf(context);
    final hasVideo = _extractVideoUrl() != null;

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _togglePlay,
            onDoubleTap: _toggleLike,
            child: hasVideo ? _video(context) : _ArtBackdrop(post: widget.post),
          ),
          // Holding the right side plays at double speed.
          if (hasVideo)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: MediaQuery.sizeOf(context).width * 0.45,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onLongPressStart: _onLongPressRightStart,
                onLongPressEnd: _onLongPressRightEnd,
                onLongPressCancel: _onLongPressRightCancel,
              ),
            ),
          // Words and buttons have to be readable over any video.
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x73000000),
                    Color(0x00000000),
                    Color(0x00000000),
                    Color(0xCC000000),
                  ],
                  stops: [0, .18, .5, 1],
                ),
              ),
            ),
          ),
          if (_isFastForward)
            const IgnorePointer(child: Center(child: _Badge('2×'))),
          if (_showIcon)
            IgnorePointer(
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(18.r),
                  decoration: const BoxDecoration(
                    color: Color(0x8C000000),
                    shape: BoxShape.circle,
                  ),
                  child: RiffIcon(
                    _lastActionWasPause ? RiffIcons.pause : RiffIcons.play,
                    size: 36.r,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          Positioned(
            top: padding.top,
            left: padding.left,
            right: padding.right,
            child: _topBar(context),
          ),
          Positioned(
            left: padding.left,
            right: padding.right,
            bottom: padding.bottom,
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(width: 16.w),
                    Expanded(child: _about(context)),
                    _actions(context),
                  ],
                ),
                if (playing) _scrubber(controller) else SizedBox(height: 20.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _video(BuildContext context) {
    final controller = widget.controller;
    if (widget.isReady && controller != null) {
      return Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: VideoPlayer(controller),
          ),
          if (controller.value.isBuffering)
            const RiffSpinner(size: 36, color: Colors.white),
        ],
      );
    }
    final thumb = _thumbController;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (thumb != null)
          FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: thumb.value.size.width,
              height: thumb.value.size.height,
              child: VideoPlayer(thumb),
            ),
          ),
        Center(
          child: widget.isBroken
              ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    S.of(context).reelWontPlay,
                    textAlign: TextAlign.center,
                    style: RiffText.s15.copyWith(color: Colors.white),
                  ),
                )
              : const RiffSpinner(size: 36, color: Colors.white),
        ),
      ],
    );
  }

  Widget _topBar(BuildContext context) {
    final s = S.of(context);
    final speed = _playbackSpeed == _playbackSpeed.truncateToDouble()
        ? _playbackSpeed.toInt()
        : _playbackSpeed;
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          if (widget.showBackButton)
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.pop(context),
              icon: const RiffIcon(RiffIcons.back, color: Colors.white),
            )
          else ...[
            SizedBox(width: 16.w),
            Text(
              s.reelsTitle,
              style: RiffText.s24.copyWith(color: Colors.white),
            ),
          ],
          const Spacer(),
          if (_playbackSpeed != 1 && !_isFastForward) _Badge('$speed×'),
          if (!widget.showBackButton && widget.onNewPost != null)
            IconButton(
              tooltip: s.newPostTitle,
              onPressed: widget.onNewPost,
              icon: const RiffIcon(RiffIcons.camera, color: Colors.white),
            ),
          SizedBox(width: 8.w),
        ],
      ),
    );
  }

  Widget _about(BuildContext context) {
    final author = widget.post.author;
    final status = author?.followStatus ?? 'not_following';
    final text = widget.post.content ?? '';
    final source = _source;
    final white = RiffText.s15.copyWith(color: Colors.white);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: GestureDetector(
                onTap: _goToAuthorProfile,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RiffAvatar(
                      seed: author?.id ?? '',
                      imageUrl: author?.profileImageUrl,
                    ),
                    SizedBox(width: 10.w),
                    Flexible(
                      child: Text(
                        author?.fullName ?? S.of(context).unknown,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: white.strong,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Nothing to offer on your own reel, or before it is known whose
            // it is, or once you already follow them.
            if (author != null &&
                _myUserId != null &&
                !_isOwnPost &&
                status != 'following') ...[
              SizedBox(width: 10.w),
              Flexible(
                child: FollowPill(userId: author.id, status: status),
              ),
            ],
          ],
        ),
        if (text.isNotEmpty) ...[
          SizedBox(height: 10.h),
          GestureDetector(
            onTap: () => _open(PostDetailScreen(post: widget.post)),
            child: LinkifiedText(
              text: text,
              style: white,
              linkStyle: white.copyWith(color: RiffPalette.accent),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        if (source != null) ...[
          SizedBox(height: 10.h),
          _SourcePill(source: source),
        ],
        SizedBox(height: 6.h),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final s = S.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ReelAction(
          icon: _isLiked ? RiffIcons.heartFilled : RiffIcons.heart,
          color: _isLiked ? RiffPalette.danger : Colors.white,
          name: _isLiked ? s.unlike : s.likeBtn,
          label: compactCount(_likeCount),
          onTap: _toggleLike,
        ),
        _ReelAction(
          icon: RiffIcons.chat,
          name: s.commentsLabel,
          label: compactCount(_commentCount),
          onTap: _openComments,
        ),
        _ReelAction(
          icon: RiffIcons.share,
          name: s.shareBtn,
          label: _shareCount > 0 ? compactCount(_shareCount) : s.shareBtn,
          onTap: _sharePost,
        ),
        _ReelAction(
          icon: RiffIcons.file,
          name: s.viewPostLabel,
          onTap: () => _open(PostDetailScreen(post: widget.post)),
        ),
        _ReelAction(
          icon: RiffIcons.more,
          name: s.postOptionsLabel,
          onTap: _openOptions,
        ),
      ],
    );
  }

  Widget _scrubber(VideoPlayerController controller) {
    String time(Duration d) =>
        '${d.inMinutes}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
    final length = controller.value.duration;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_draggingSlider)
          Text(
            '${time(length * _sliderValue)} / ${time(length)}',
            textDirection: TextDirection.ltr,
            style: RiffText.s13.copyWith(color: Colors.white),
          ),
        // A video runs left to right in every language.
        Directionality(
          textDirection: TextDirection.ltr,
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              trackShape: const RectangularSliderTrackShape(),
              thumbShape: RoundSliderThumbShape(
                enabledThumbRadius: _draggingSlider ? 7 : 0,
              ),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
              activeTrackColor: RiffPalette.accent,
              inactiveTrackColor: const Color(0x40FFFFFF),
              secondaryActiveTrackColor: const Color(0x66FFFFFF),
              thumbColor: RiffPalette.accent,
              overlayColor: Colors.transparent,
            ),
            child: Slider(
              value: _sliderValue.clamp(0.0, 1.0),
              secondaryTrackValue: _bufferedValue.clamp(0.0, 1.0),
              semanticFormatterCallback: (v) => time(length * v),
              onChangeStart: (_) {
                setState(() => _draggingSlider = true);
                controller.pause();
              },
              onChanged: (v) => setState(() => _sliderValue = v),
              onChangeEnd: (v) async {
                await controller.seekTo(length * v);
                // Letting go of the scrubber and immediately swiping to the
                // next reel disposes this one while the seek is still running.
                if (!mounted) return;
                if (widget.isActive) controller.play();
                setState(() => _draggingSlider = false);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ReelAction extends StatelessWidget {
  const _ReelAction({
    required this.icon,
    required this.name,
    required this.onTap,
    this.label,
    this.color = Colors.white,
  });

  final RiffIcons icon;
  final String name;
  final String? label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: name,
    child: InkResponse(
      onTap: onTap,
      child: SizedBox(
        width: 68.w,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 9.h),
          child: Column(
            children: [
              RiffIcon(icon, size: 28.r, color: color),
              if (label != null) ...[
                SizedBox(height: 4.h),
                Text(
                  label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RiffText.s12.strong.copyWith(color: Colors.white),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
    decoration: BoxDecoration(
      color: const Color(0x8C000000),
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: Text(text, style: RiffText.s14.copyWith(color: Colors.white)),
  );
}

/// Opens the track or video this reel links to.
class _SourcePill extends StatelessWidget {
  const _SourcePill({required this.source});

  final PostSourceLink source;

  Future<void> _launch() async {
    final uri = Uri.tryParse(source.url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: const Color(0x8C000000),
      borderRadius: BorderRadius.circular(20.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _launch,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 9.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RiffIcon(
                source.platform == null ? RiffIcons.link : RiffIcons.play,
                size: 16.r,
                color: Colors.white,
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  source.platform?.openLabel(context) ??
                      neutralLinkLabel(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RiffText.s13.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Behind a reel that is only a link: its picture, or a record.
class _ArtBackdrop extends StatelessWidget {
  const _ArtBackdrop({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final picture = post.media?.where((m) => m.isNotEmpty).firstOrNull;
    if (picture != null) return PostMedia(picture);
    final art = RiffArt.forPerson('${post.id}');
    return ColoredBox(
      color: Color.lerp(RiffPalette.dark.background, art.color, .35)!,
      child: Center(
        child: FractionallySizedBox(
          widthFactor: .9,
          child: AspectRatio(
            aspectRatio: 1,
            child: RiffRecord(art: art, seed: '${post.id}'),
          ),
        ),
      ),
    );
  }
}

class _SpeedPicker extends StatefulWidget {
  const _SpeedPicker({required this.speed, required this.onPicked});

  final double speed;
  final ValueChanged<double> onPicked;

  @override
  State<_SpeedPicker> createState() => _SpeedPickerState();
}

class _SpeedPickerState extends State<_SpeedPicker> {
  late double _speed = widget.speed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context).playbackSpeedTitle,
          style: RiffText.s13.copyWith(color: RiffPalette.of(context).muted),
        ),
        SizedBox(height: 10.h),
        Wrap(
          spacing: 6.w,
          runSpacing: 6.h,
          children: [
            for (final (speed, label) in const [
              (1.0, '1×'),
              (1.25, '1.25×'),
              (1.5, '1.5×'),
              (1.75, '1.75×'),
              (2.0, '2×'),
            ])
              RiffChip(
                label: label,
                selected: _speed == speed,
                onTap: () {
                  setState(() => _speed = speed);
                  widget.onPicked(speed);
                },
              ),
          ],
        ),
      ],
    ),
  );
}
