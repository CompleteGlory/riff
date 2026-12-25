import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:riff/core/networks/connectivity_service.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/offline_banner.dart';
import 'package:riff/core/widgets/music_icon.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/feed/Ui/post_detail_screen.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_tile.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/search/data/models/search_user.dart';
import 'package:riff/features/home/search/logic/search_cubit.dart';
import 'package:riff/features/home/search/logic/search_state.dart';
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

// The values the API filters by, so they are not translated.
const _genres = [
  'Rock',
  'Jazz',
  'Classical',
  'Hip-Hop',
  'Electronic',
  'Gospel',
  'Pop',
  'Metal',
  'R&B',
  'Country',
];

const _instruments = [
  'Guitar',
  'Piano',
  'Drums',
  'Oud',
  'Percussions',
  'Bass',
  'Violin',
  'Harp',
  'Hang',
  'Saxophone',
  'DJ',
  'Singer',
  'Listener',
];

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<SearchCubit>()..loadDiscover(),
      child: const _SearchBody(),
    );
  }
}

class _SearchBody extends StatefulWidget {
  const _SearchBody();

  @override
  State<_SearchBody> createState() => _SearchBodyState();
}

class _SearchBodyState extends State<_SearchBody> {
  final _controller = TextEditingController();
  bool _showInstruments = false;
  String? _genre;
  String? _instrument;

  bool get _hasFilter => _genre != null || _instrument != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    // Coming back from a search starts from the whole of discover.
    setState(() => _genre = _instrument = null);
    context.read<SearchCubit>().onQueryChanged(query);
  }

  void _filter({String? genre, String? instrument}) {
    setState(() {
      _genre = genre;
      _instrument = instrument;
    });
    context.read<SearchCubit>().loadDiscover(
      genre: genre,
      instrument: instrument,
    );
  }

  /// Asks again for whatever is on screen: the search, or this filter.
  void _reload() {
    if (_controller.text.trim().isNotEmpty) {
      context.read<SearchCubit>().onQueryChanged(_controller.text);
    } else {
      _filter(genre: _genre, instrument: _instrument);
    }
  }

  void _openPost(Post post) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => PostDetailScreen(post: post)),
  );

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final searching = _controller.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<SearchCubit, SearchState>(
          listenWhen: (_, state) => state is SearchDiscoverLoaded,
          // The cubit reloads discover by itself on reconnect; keep the chips
          // telling the truth about what is on screen.
          listener: (_, state) {
            state as SearchDiscoverLoaded;
            if (state.activeGenre == _genre &&
                state.activeInstrument == _instrument) {
              return;
            }
            setState(() {
              _genre = state.activeGenre;
              _instrument = state.activeInstrument;
            });
          },
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 14.h),
                child: RiffSearchField(
                  controller: _controller,
                  hint: S.of(context).searchHint,
                  onChanged: _onQueryChanged,
                ),
              ),
              if (!searching) ...[
                if (state is SearchDiscoverLoaded &&
                    context.read<SearchCubit>().isShowingCached) ...[
                  OfflineCachedNotice(
                    savedAt: context.read<SearchCubit>().cacheSavedAt,
                  ),
                  SizedBox(height: 12.h),
                ],
                _Filters(
                  showInstruments: _showInstruments,
                  genre: _genre,
                  instrument: _instrument,
                  onTabChanged: (v) => setState(() => _showInstruments = v),
                  onFilter: _filter,
                ),
              ],
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => _reload(),
                  color: RiffPalette.ink,
                  backgroundColor: RiffPalette.accent,
                  child: _content(state, searching),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(SearchState state, bool searching) {
    final s = S.of(context);
    if (state is SearchLoading) {
      return searching ? const _PeopleSkeleton() : const _GridSkeleton();
    }
    if (state is SearchDiscoverLoaded) return _discover(state);
    if (state is SearchResultsLoaded) {
      return _Results(state: state, onOpenPost: _openPost);
    }
    if (state is SearchOffline) {
      // Nothing to retry until the connection is back, so this is a statement
      // of fact rather than an error with a button that cannot do anything.
      return RiffEmptyState(
        art: RiffArt.headphones,
        title: s.offlineBannerTitle,
        body: s.offlineTryAgain,
      );
    }
    if (state is SearchError) {
      if (ConnectivityService.instance.isOffline) {
        return const OfflineEmptyState();
      }
      return RiffEmptyState(
        art: RiffArt.techno,
        title: s.somethingWentWrong,
        body: s.checkConnectionTryAgain,
        actionLabel: s.retryBtn,
        onAction: _reload,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _discover(SearchDiscoverLoaded state) {
    final s = S.of(context);
    final cached = context.read<SearchCubit>().isShowingCached;
    // Saved posts stay up while the fresh ones load. They were saved without a
    // filter, though, so they never stand in for one.
    if (state.isLoadingPosts && (!cached || _hasFilter)) {
      return const _GridSkeleton();
    }
    if (cached && _hasFilter) return const OfflineEmptyState();
    if (state.posts.isEmpty) {
      return _hasFilter
          ? RiffEmptyState(
              art: RiffArt.choir,
              title: s.noPostsInCategory(_genre ?? _instrument ?? ''),
              body: s.beFirstToPostInCategory,
              actionLabel: s.postBtn,
              onAction: () => context.read<HomeCubit>().changeScreen(2),
            )
          : RiffEmptyState(
              art: RiffArt.violin,
              title: s.nothingToDiscoverYet,
              body: s.followMorePeople,
            );
    }
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (_hasFilter)
          _PostGrid(posts: state.posts, onOpen: _openPost)
        else
          _Mosaic(posts: state.posts, onOpen: _openPost),
        const _BottomInset(),
      ],
    );
  }
}

/// Lets the last row scroll clear of the tab bar.
class _BottomInset extends StatelessWidget {
  const _BottomInset();

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 16.h),
  );
}

// ─── Filters ──────────────────────────────────────────────────────────────────

class _Filters extends StatelessWidget {
  const _Filters({
    required this.showInstruments,
    required this.genre,
    required this.instrument,
    required this.onTabChanged,
    required this.onFilter,
  });

  final bool showInstruments;
  final String? genre;
  final String? instrument;
  final ValueChanged<bool> onTabChanged;
  final void Function({String? genre, String? instrument}) onFilter;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final labels = showInstruments ? _instruments : _genres;
    final active = showInstruments ? instrument : genre;

    Widget link(String label, Color color, VoidCallback onTap, bool? on) =>
        Semantics(
          button: true,
          selected: on,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 8.h),
              child: Text(label, style: RiffText.s18.copyWith(color: color)),
            ),
          ),
        );

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 7.w),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  children: [
                    link(
                      s.genresFilter,
                      showInstruments ? p.muted : p.text,
                      () => onTabChanged(false),
                      !showInstruments,
                    ),
                    link(
                      s.instrumentsFilter,
                      showInstruments ? p.text : p.muted,
                      () => onTabChanged(true),
                      showInstruments,
                    ),
                  ],
                ),
              ),
              if (genre != null || instrument != null)
                link(s.clearFilter, p.accentText, () => onFilter(), null),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              for (final label in labels)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: 8.w),
                  child: RiffChip(
                    label: label,
                    icon: MusicIcons.byName(label),
                    selected: label == active,
                    onTap: () {
                      if (label == active) {
                        onFilter();
                      } else if (showInstruments) {
                        onFilter(instrument: label);
                      } else {
                        onFilter(genre: label);
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }
}

// ─── Posts ────────────────────────────────────────────────────────────────────

const _gap = 6.0;

/// Clear of the screen's edges, like every other card.
const _edge = EdgeInsets.symmetric(horizontal: 10);

SliverGridDelegate _tiles(BuildContext context) =>
    SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: riffGridColumns(context, 3),
      crossAxisSpacing: _gap,
      mainAxisSpacing: _gap,
    );

class _PostGrid extends StatelessWidget {
  const _PostGrid({required this.posts, required this.onOpen});

  final List<Post> posts;
  final ValueChanged<Post> onOpen;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: _edge,
    sliver: SliverGrid.builder(
      gridDelegate: _tiles(context),
      itemCount: posts.length,
      itemBuilder: (_, i) => PostTile(
        key: ValueKey(posts[i].id),
        post: posts[i],
        onTap: () => onOpen(posts[i]),
      ),
    ),
  );
}

/// Discover's uneven wall: a large tile beside two small ones, then a row of
/// three, repeating with the large tile on alternate sides.
class _Mosaic extends StatelessWidget {
  const _Mosaic({required this.posts, required this.onOpen});

  final List<Post> posts;
  final ValueChanged<Post> onOpen;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: _edge,
    sliver: SliverLayoutBuilder(
      builder: (context, constraints) {
        final across = riffGridColumns(context, 3);
        final cell =
            (constraints.crossAxisExtent - (across - 1) * _gap) / across;
        // One large picture with small ones stacked beside it, then a plain row.
        final inLarge = 1 + 2 * (across - 2);
        final blocks = <List<Post>>[];
        for (var i = 0; i < posts.length;) {
          final size = blocks.length.isEven ? inLarge : across;
          blocks.add(posts.skip(i).take(size).toList());
          i += size;
        }
        return SliverList.builder(
          itemCount: blocks.length,
          itemBuilder: (_, block) {
            final group = blocks[block];
            Widget tile(int i, {double span = 1}) => SizedBox(
              width: cell * span + (span - 1) * _gap,
              height: cell * span + (span - 1) * _gap,
              child: PostTile(
                key: ValueKey(group[i].id),
                post: group[i],
                showAuthor: true,
                onTap: () => onOpen(group[i]),
              ),
            );
            final Widget row;
            if (block.isEven && group.length == inLarge) {
              final large = tile(0, span: 2);
              final small = [
                for (var i = 1; i < group.length; i += 2)
                  Column(spacing: _gap, children: [tile(i), tile(i + 1)]),
              ];
              row = Row(
                spacing: _gap,
                children: block % 4 == 0
                    ? [large, ...small]
                    : [...small, large],
              );
            } else {
              row = Wrap(
                spacing: _gap,
                runSpacing: _gap,
                children: [for (var i = 0; i < group.length; i++) tile(i)],
              );
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: _gap),
              child: row,
            );
          },
        );
      },
    ),
  );
}

class _Results extends StatelessWidget {
  const _Results({required this.state, required this.onOpenPost});

  final SearchResultsLoaded state;
  final ValueChanged<Post> onOpenPost;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (state.users.isEmpty && state.posts.isEmpty) {
      return RiffEmptyState(
        art: RiffArt.hang,
        title: s.noResultsForQuery(state.query),
        body: s.tryDifferentName,
      );
    }
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (state.users.isNotEmpty) ...[
          SliverToBoxAdapter(child: RiffSectionLabel(s.peopleSection)),
          SliverList.builder(
            itemCount: state.users.length,
            itemBuilder: (context, i) => _PersonResult(user: state.users[i]),
          ),
        ],
        if (state.posts.isNotEmpty) ...[
          SliverToBoxAdapter(child: RiffSectionLabel(s.postsSection)),
          _PostGrid(posts: state.posts, onOpen: onOpenPost),
        ],
        const _BottomInset(),
      ],
    );
  }
}

class _PersonResult extends StatelessWidget {
  const _PersonResult({required this.user});

  final SearchUser user;

  @override
  Widget build(BuildContext context) => RiffPersonRow(
    seed: user.id,
    name: user.fullName,
    subtitle: '@${user.username}',
    imageUrl: user.profileImageUrl,
    trailing: user.isPrivate
        ? RiffIcon(
            RiffIcons.lock,
            size: 18.r,
            color: RiffPalette.of(context).muted,
            label: S.of(context).privateAccount,
          )
        : null,
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UserProfileScreen(userId: user.id)),
    ),
  );
}

// ─── Loading ──────────────────────────────────────────────────────────────────

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) => GridView.builder(
    padding: _edge,
    gridDelegate: _tiles(context),
    itemCount: 18,
    itemBuilder: (context, _) => DecoratedBox(
      decoration: BoxDecoration(
        color: RiffPalette.of(context).surface,
        borderRadius: BorderRadius.circular(16.r),
      ),
    ),
  );
}

class _PeopleSkeleton extends StatelessWidget {
  const _PeopleSkeleton();

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: 4,
    itemBuilder: (_, __) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: const RiffPersonSkeleton(),
    ),
  );
}
