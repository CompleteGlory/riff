// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/themes/app_theme.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_media.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/reels/logic/cubit/reels_cubit.dart';
import 'package:riff/features/home/reels/logic/reels_merge.dart';
import 'package:riff/features/home/reels/logic/cubit/reels_state.dart';
import 'package:riff/features/home/reels/ui/widgets/reel_item.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/utils/media_url.dart';
import 'dart:async';
import 'package:sentry_flutter/sentry_flutter.dart';

class ReelsScreen extends StatelessWidget {
  /// When provided the reel list starts with this post (index 0) and the rest
  /// of the fetched reels follow after it.
  final Post? initialPost;

  const ReelsScreen({super.key, this.initialPost});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ReelsCubit>()..loadReels(),
      child: _ReelsBody(initialPost: initialPost),
    );
  }
}

class _ReelsBody extends StatefulWidget {
  final Post? initialPost;
  const _ReelsBody({this.initialPost});

  @override
  State<_ReelsBody> createState() => _ReelsBodyState();
}

class _ReelsBodyState extends State<_ReelsBody> {
  final PageController _pageController = PageController(keepPage: true);
  int _currentPage = 0;

  // --- 5-slot controller cache (currentPage ± 2) ---
  final Map<int, VideoPlayerController> _controllers = {};
  final Map<int, bool> _ready = {};

  /// Reels this phone could not play, by post id.
  final Set<int> _broken = {};

  /// False behind another tab or another screen. A tab stays mounted, so
  /// nothing else would stop a reel from playing on where it can't be seen.
  bool _onScreen = true;
  List<Post> _reels = [];

  @override
  void initState() {
    super.initState();
    // Seed the list with the tapped post so the video starts loading immediately
    // before the API reels arrive.
    if (widget.initialPost != null) {
      _reels = [widget.initialPost!];
      _initController(0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onScreen = TickerMode.valuesOf(context).enabled;
    if (onScreen == _onScreen) return;
    _onScreen = onScreen;
    final current = _controllers[_currentPage];
    if (_ready[_currentPage] != true) return;
    onScreen ? current?.play() : current?.pause();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _pageController.dispose();
    super.dispose();
  }

  // Called whenever the BLoC delivers a new (or unchanged) reels list.
  //
  // This used to accept a delivery only when the list *length* changed, which
  // quietly threw away every correction to a reel already on screen. Once reels
  // were cached for offline use that stopped being theoretical: the cached list
  // painted first, the live one arrived with the same ten items, the lengths
  // matched, and the fresh counts were discarded — so a reel kept showing the
  // old like count while its own post screen showed the right one.
  void _onReelsUpdated(List<Post> newReels) {
    final merge = mergeReels(
      incoming: newReels,
      current: _reels,
      initialPost: widget.initialPost,
    );
    if (!merge.changed) return;

    setState(() => _reels = merge.reels);
    // Video controllers are cached by index; only rebuild them when the
    // sequence actually moved, so a like count ticking up doesn't interrupt
    // whatever is playing.
    if (merge.orderChanged) _syncCache();
  }

  // Keep controllers alive for [currentPage-2 … currentPage+2].
  void _syncCache() {
    if (_reels.isEmpty) return;
    final min = (_currentPage - 2).clamp(0, _reels.length - 1);
    final max = (_currentPage + 2).clamp(0, _reels.length - 1);

    // Dispose out-of-range controllers.
    for (final k
        in _controllers.keys.where((k) => k < min || k > max).toList()) {
      _controllers.remove(k)!.dispose();
      _ready.remove(k);
    }

    // Initialize any missing controllers in range.
    for (var i = min; i <= max; i++) {
      if (!_controllers.containsKey(i)) _initController(i);
    }

    // Sync play / pause state.
    _syncPlayback();
  }

  void _syncPlayback() {
    for (final entry in _controllers.entries) {
      if (_ready[entry.key] != true) continue;
      if (entry.key == _currentPage) {
        if (_onScreen && !entry.value.value.isPlaying) entry.value.play();
      } else {
        if (entry.value.value.isPlaying) entry.value.pause();
        // Reset to first frame so thumbnail is visible instead of black.
        entry.value.seekTo(Duration.zero);
      }
    }
  }

  Future<void> _initController(int index) async {
    if (index >= _reels.length) return;
    final url = _videoUrl(_reels[index]);
    if (url == null) return;
    final id = _reels[index].id;

    final c = VideoPlayerController.networkUrl(
      Uri.parse(MediaUrl.videoStream(url) ?? url),
    );
    _controllers[index] = c;
    _ready[index] = false;

    // A clip this device cannot decode must not take the app down with it.
    // video_player rethrows an ExoPlayer error as a PlatformException *only*
    // when it arrives before initialize() resolves, and every caller here
    // invokes _initController fire-and-forget — so an unguarded failure became
    // an unhandled zone error and a fatal crash report. Tapping a video in the
    // feed opens this screen, which is exactly the path that crashed.
    try {
      await c.initialize();
    } catch (error, stackTrace) {
      debugPrint('ReelsScreen: reel $index will not play — $error');
      unawaited(Sentry.captureException(error, stackTrace: stackTrace));
      if (_controllers[index] == c) {
        _controllers.remove(index);
        _ready.remove(index);
      }
      unawaited(c.dispose());
      if (mounted) setState(() => _broken.add(id));
      return;
    }
    c.setLooping(true);

    // Guard: make sure this is still the current controller for this slot.
    if (mounted && _controllers[index] == c) {
      setState(() => _ready[index] = true);
      if (_currentPage == index && _onScreen) {
        c.play();
      } else {
        // Seek to first frame so the thumbnail is visible instead of black.
        await c.seekTo(Duration.zero);
      }
    }
  }

  String? _videoUrl(Post post) =>
      MediaUrl.resolve(post.media?.where(isVideoUrl).firstOrNull);

  Future<void> _refresh() async {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();
    _ready.clear();
    _broken.clear();
    setState(() => _currentPage = 0);
    _pageController.jumpToPage(0);
    await context.read<ReelsCubit>().loadReels(refresh: true);
    if (!mounted) return;
    // The players were just thrown away. The same reels in the same order
    // count as no change, so nothing else would build them again and every
    // reel would stay on its loading picture.
    _syncCache();
  }

  void _newPost() {
    if (widget.initialPost == null) context.read<HomeCubit>().changeScreen(2);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReelsCubit, ReelsState>(
      builder: (context, state) {
        // Collect the latest reels from the state.
        final incoming = switch (state) {
          ReelsSuccess s => s.reels,
          ReelsLoadingMore s => s.reels,
          _ => <Post>[],
        };

        // Sync controller cache post-frame so we don't call setState during build.
        if (incoming.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _onReelsUpdated(incoming);
          });
        }

        if (_reels.isEmpty) return _nothingToPlay(context, state);

        return Scaffold(
          backgroundColor: Colors.black,
          body: RefreshIndicator(
            onRefresh: _refresh,
            color: RiffPalette.lime,
            backgroundColor: RiffPalette.dark.raised,
            child: PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: _reels.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
                _syncCache();
                if (index >= _reels.length - 3) {
                  context.read<ReelsCubit>().loadReels();
                }
              },
              itemBuilder: (context, index) => ReelItem(
                key: ValueKey(_reels[index].id),
                post: _reels[index],
                isActive: index == _currentPage,
                controller: _controllers[index],
                isReady: _ready[index] == true,
                isBroken: _broken.contains(_reels[index].id),
                showBackButton: widget.initialPost != null,
                onNewPost: _newPost,
              ),
            ),
          ),
        );
      },
    );
  }

  /// Loading, failed, or simply no reels yet.
  Widget _nothingToPlay(BuildContext context, ReelsState state) {
    // The list arrives in the state a frame before it is copied here.
    final isEmpty = state is ReelsSuccess && state.reels.isEmpty;
    final s = S.of(context);
    return Theme(
      data: darkTheme(),
      child: Scaffold(
        backgroundColor: RiffPalette.dark.background,
        body: switch (state) {
          ReelsFailure(:final message) => AppErrorWidget(
            message: message,
            onRetry: () => context.read<ReelsCubit>().loadReels(refresh: true),
          ),
          _ when isEmpty => Center(
            child: SingleChildScrollView(
              child: RiffEmptyState(
                art: RiffArt.drum,
                title: s.noReelsTitle,
                body: s.noReelsBody,
                actionLabel: s.recordVideo,
                onAction: _newPost,
              ),
            ),
          ),
          _ => const Center(child: RiffSpinner()),
        },
      ),
    );
  }
}
