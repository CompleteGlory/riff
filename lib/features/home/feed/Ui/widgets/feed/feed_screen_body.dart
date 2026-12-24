import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/networks/api_error_handler.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/features/commercial/data/models/ad.dart';
import 'package:riff/features/commercial/data/repos/ad_repo.dart';
import 'package:riff/features/commercial/ui/widgets/ad_card.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_item.dart';
import 'package:riff/features/home/feed/Ui/widgets/feed/feed_empty_state.dart';
import 'package:riff/features/home/feed/Ui/widgets/feed/trending_post_card.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/feed/logic/cubit/feed/feed_cubit.dart';
import 'package:riff/features/home/feed/logic/feed_list_builder.dart';
import 'package:riff/features/home/feed/logic/cubit/feed/feed_state.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/offline_banner.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Fade + slide-up entrance animation for list items with staggered delay
// ─────────────────────────────────────────────────────────────────────────────
class _FadeSlideIn extends StatefulWidget {
  final int index;
  final Widget child;
  const _FadeSlideIn({super.key, required this.index, required this.child});

  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    // Cap stagger at ~300 ms so late items don't wait too long
    final stagger = Duration(milliseconds: (widget.index * 55).clamp(0, 280));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _opacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    Future.delayed(stagger, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class FeedScreenBody extends StatefulWidget {
  const FeedScreenBody({super.key});

  @override
  State<FeedScreenBody> createState() => _FeedScreenBodyState();
}

class _FeedScreenBodyState extends State<FeedScreenBody> {
  // Use the shared controller from HomeCubit so re-tapping the feed tab
  // can animate to top via HomeCubit.changeScreen without needing a new
  // freezed state variant.
  late final ScrollController _controller;
  final AdRepo _adRepo = getIt<AdRepo>();
  List<Ad> _ads = [];

  /// Insert one ad every [_adEvery] posts.
  static const int _adEvery = 3;

  // Placeholder for the trending card in the mixed list — see feed_list_builder.
  static const _trendingSlot = trendingSlot;

  @override
  void initState() {
    super.initState();
    // Borrow HomeCubit's shared scroll controller so HomeCubit can
    // animate to top when the feed tab is re-tapped.
    _controller = context.read<HomeCubit>().feedScrollController;
    _controller.addListener(_onScroll);
    _loadAds();
    // Load trending post after first frame so FeedCubit is available in context
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<FeedCubit>().loadTrending();
      // The cubit emits nothing for it, so a post that arrives after the feed
      // would otherwise wait for the next unrelated rebuild to appear.
      if (mounted) setState(() {});
    });
  }

  Future<void> _loadAds() async {
    final result = await _adRepo.getFeedAds(limit: 10);
    result.when(
      success: (ads) {
        if (mounted) setState(() => _ads = ads);
      },
      failure: (err) =>
          debugPrint('⚠️ Ad load failed: ${err.errors?.first.message}'),
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    // Don't dispose — HomeCubit owns and disposes this controller.
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final maxScroll = _controller.position.maxScrollExtent;
    final current = _controller.position.pixels;
    const threshold = 0.7;
    // A page too short to scroll counts as read to the end.
    if (maxScroll <= 0 || current / maxScroll > threshold) {
      final cubit = context.read<FeedCubit>();
      if (cubit.hasMore && !cubit.isLoadingMore) {
        cubit.getPosts();
      }
    }
  }

  /// Ordering rules live in [buildFeedItems] so they can be unit-tested
  /// without booting the feed.
  List<dynamic> _buildMixedList(List<dynamic> posts, Post? trending) =>
      buildFeedItems(
        posts: posts,
        trending: trending,
        ads: _ads,
        adEvery: _adEvery,
      );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FeedCubit>();
    final p = RiffPalette.of(context);
    final s = S.of(context);
    // The tab bar floats over the page, so the last post has to clear it.
    final bottom = MediaQuery.paddingOf(context).bottom;

    return RefreshIndicator(
      backgroundColor: p.raised,
      color: p.accentText,
      onRefresh: () async {
        await Future.wait([
          cubit.getPosts(refresh: true),
          cubit.loadTrending(),
          _loadAds(),
        ]);
      },
      child: BlocConsumer<FeedCubit, FeedState>(
        // A few short posts can fit on one screen, and then there is no
        // scrolling to ask for the next page.
        listener: (_, state) => state.whenOrNull(
          success: (_) => WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || !_controller.hasClients) return;
            if (cubit.isShowingCached || cubit.lastError != null) return;
            if (_controller.position.maxScrollExtent <= 0) _onScroll();
          }),
        ),
        builder: (context, state) {
          return state.when(
            initial: () => const FeedSkeleton(),
            loading: () => const FeedSkeleton(),
            success: (postsResponse) {
              final posts = postsResponse.data;

              if (posts.isEmpty) {
                return const FeedEmptyState();
              }

              final isLoadingMore = cubit.isLoadingMore;
              final paginationFailed = cubit.lastError != null;
              final trending = cubit.trendingPost;
              final mixed = _buildMixedList(posts, trending);
              final extra = (isLoadingMore || paginationFailed) ? 1 : 0;

              final list = ListView.builder(
                controller: _controller,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(top: 6.h, bottom: bottom),
                itemCount: mixed.length + extra,
                itemBuilder: (context, index) {
                  if (index < mixed.length) {
                    final item = mixed[index];
                    return _FadeSlideIn(
                      // Keyed by what it shows. An ad arriving late pushes
                      // posts down, and without this each would take over the
                      // state (like, counts) of the post that was there.
                      key: ValueKey(
                        identical(item, _trendingSlot)
                            ? 'trending'
                            : item is Ad
                            ? 'ad ${item.id} $index'
                            : 'post ${(item as Post).id}',
                      ),
                      index: index,
                      child: identical(item, _trendingSlot)
                          ? TrendingPostCard(post: trending!)
                          : item is Ad
                          ? AdCard(ad: item, adRepo: _adRepo)
                          : PostItem(post: item as Post),
                    );
                  }

                  return Padding(
                    padding: EdgeInsets.all(16.r),
                    child: paginationFailed
                        ? Row(
                            children: [
                              Expanded(
                                child: Text(
                                  s.failedToLoadMorePosts,
                                  style: RiffText.s14.copyWith(color: p.muted),
                                ),
                              ),
                              RiffButton(
                                label: s.retryBtn,
                                kind: RiffButtonKind.quiet,
                                small: true,
                                onPressed: cubit.retryLoadMore,
                              ),
                            ],
                          )
                        : const Center(child: RiffSpinner()),
                  );
                },
              );

              if (!cubit.isShowingCached) return list;
              // The global banner says the device is offline; this says which
              // list is a snapshot.
              return Column(
                children: [
                  OfflineCachedNotice(savedAt: cubit.cacheSavedAt),
                  Expanded(child: list),
                ],
              );
            },
            failure: (error) {
              // Scrollable, so pull to refresh works here too.
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: error.isOffline
                        ? OfflineEmptyState(
                            onRetry: () => cubit.getPosts(refresh: true),
                          )
                        : AppErrorWidget(
                            message:
                                error.errors?.first.message ?? error.message,
                            isConnectionError: false,
                            onRetry: () => cubit.getPosts(refresh: true),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Two posts' worth of shapes while the first page loads.
class FeedSkeleton extends StatelessWidget {
  const FeedSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView.builder(
    physics: const NeverScrollableScrollPhysics(),
    itemCount: 2,
    padding: EdgeInsets.only(top: 6.h),
    itemBuilder: (context, _) => Container(
      margin: EdgeInsets.fromLTRB(10.w, 0, 10.w, 10.h),
      decoration: BoxDecoration(
        color: RiffPalette.of(context).surface,
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
            child: const RiffPersonSkeleton(),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: RiffPalette.of(context).raised,
                  borderRadius: BorderRadius.circular(22.r),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: const Row(
              children: [
                RiffSkeleton(width: 48, height: 18),
                SizedBox(width: 18),
                RiffSkeleton(width: 48, height: 18),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
