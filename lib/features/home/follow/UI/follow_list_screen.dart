import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/data/repos/like_repo.dart';
import 'package:riff/features/home/follow/data/models/follow_user.dart';
import 'package:riff/features/home/follow/data/repos/follow_repo.dart';
import 'package:riff/features/home/follow/logic/cubit/follow_cubit.dart';
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Which list of people the screen is showing.
///
/// [postLikes] rides along here rather than in a screen of its own: the API
/// returns the same user-with-follow-status rows for all three, so everything
/// below the fetch — search, follow buttons, message button, shimmer, rows —
/// is identical, and a separate screen would have been ~350 duplicated lines.
enum FollowListType { followers, following, postLikes }

class FollowListScreen extends StatefulWidget {
  /// Whose followers/following. Empty for [FollowListType.postLikes].
  final String userId;

  /// Which post's likes. Null unless [type] is [FollowListType.postLikes].
  final int? postId;

  final FollowListType type;

  /// Shown as `@name` under the title — the profile owner, or the post author.
  final String profileName;

  const FollowListScreen({
    super.key,
    required this.userId,
    required this.type,
    required this.profileName,
  }) : postId = null;

  /// The people who liked a post.
  const FollowListScreen.postLikers({
    super.key,
    required int this.postId,
    required String authorName,
  }) : userId = '',
       type = FollowListType.postLikes,
       profileName = authorName;

  @override
  State<FollowListScreen> createState() => _FollowListScreenState();
}

class _FollowListScreenState extends State<FollowListScreen> {
  late final FollowRepo _repo;
  late Future<List<FollowUser>> _future;

  List<FollowUser> _allUsers = [];
  String _currentUserId = '';
  String _query = '';
  final _searchController = TextEditingController();
  final Map<String, String> _statusOverrides = {};

  @override
  void initState() {
    super.initState();
    _repo = GetIt.I<FollowRepo>();
    _loadCurrentUser();
    _load();
  }

  Future<void> _loadCurrentUser() async {
    final id =
        await SharedPrefHelper.getString(SharedPrefKeys.userId) as String;
    if (mounted) setState(() => _currentUserId = id);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _load() {
    _future = _fetch().then((list) {
      _allUsers = list;
      return list;
    });
  }

  Future<List<FollowUser>> _fetch() {
    switch (widget.type) {
      case FollowListType.followers:
        return _repo.getFollowers(widget.userId);
      case FollowListType.following:
        return _repo.getFollowing(widget.userId);
      case FollowListType.postLikes:
        // Goes through LikeRepo rather than FollowRepo — same row shape, but
        // it's the likes feature's endpoint.
        return GetIt.I<LikeRepo>()
            .getPostLikers(widget.postId!)
            .then(
              (result) => result.when(
                success: (users) => users,
                // The screen's FutureBuilder renders the error state.
                failure: (error) =>
                    throw Exception(error.message ?? 'Failed to load likes'),
              ),
            );
    }
  }

  List<FollowUser> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _allUsers;
    return _allUsers.where((u) {
      return u.username.toLowerCase().contains(q) ||
          u.fullName.toLowerCase().contains(q);
    }).toList();
  }

  String _statusFor(FollowUser u) => _statusOverrides[u.id] ?? u.followStatus;

  Future<void> _toggleFollow(FollowUser u) async {
    final cubit = GetIt.I<FollowCubit>();
    final before = _statusFor(u);
    final wasFollowing = before == 'following' || before == 'pending';
    setState(
      () => _statusOverrides[u.id] = wasFollowing
          ? 'not_following'
          : u.isPrivate
          ? 'pending'
          : 'following',
    );
    cubit.setStatus(before);
    await (wasFollowing ? cubit.unfollow(u.id) : cubit.follow(u.id));
    // The cubit swallows a failure and goes back to the status it had, so its
    // state is the answer; a catch here could never run.
    final after = cubit.state;
    if (mounted && after is FollowSuccess) {
      setState(() => _statusOverrides[u.id] = after.status);
    }
    await cubit.close();
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final title = switch (widget.type) {
      FollowListType.followers => s.followersTitle,
      FollowListType.following => s.followingTitle,
      FollowListType.postLikes => s.postLikesTitle,
    };

    return Scaffold(
      backgroundColor: p.background,
      appBar: RiffAppBar(title: title),
      body: RiffColumn(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
              child: RiffSearchField(
                controller: _searchController,
                hint: s.searchHintFollow,
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<FollowUser>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const _Loading();
                  }
                  if (snapshot.hasError) {
                    return RiffEmptyState(
                      art: RiffArt.techno,
                      title: s.failedToLoad,
                      body: s.checkConnectionTryAgain,
                      actionLabel: s.retryBtn,
                      onAction: () => setState(_load),
                    );
                  }
                  if (_allUsers.isEmpty) return _empty(s);
                  final visible = _filtered;
                  if (visible.isEmpty) {
                    return RiffEmptyState(
                      art: RiffArt.hang,
                      title: s.noResultsForQueryShort(_query.trim()),
                      body: s.tryDifferentName,
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.paddingOf(context).bottom + 16.h,
                    ),
                    itemCount: visible.length,
                    itemBuilder: (_, i) => _row(visible[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(S s) => switch (widget.type) {
    FollowListType.followers => RiffEmptyState(
      art: RiffArt.choir,
      title: s.noFollowersYet,
      body: s.whenSomeonFollows,
    ),
    FollowListType.following => RiffEmptyState(
      art: RiffArt.headphones,
      title: s.notFollowingAnyone,
      body: s.accountsFollowed,
    ),
    FollowListType.postLikes => RiffEmptyState(
      art: RiffArt.guitar,
      title: s.noLikesYet,
      body: s.noLikesYetSubtitle,
    ),
  };

  Widget _row(FollowUser u) {
    final s = S.of(context);
    final isMe = _currentUserId.isNotEmpty && u.id == _currentUserId;
    final status = _statusFor(u);
    final follows = status == 'following' || status == 'pending';
    return RiffPersonRow(
      key: ValueKey(u.id),
      seed: u.id,
      name: u.fullName,
      subtitle: isMe ? s.youLabel : '@${u.username}',
      imageUrl: u.profileImageUrl,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => UserProfileScreen(userId: u.id)),
      ),
      trailing: isMe
          ? null
          : ConstrainedBox(
              // Leaves room for the name when the system text is large.
              constraints: BoxConstraints(maxWidth: 150.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (u.isPrivate) ...[
                    RiffIcon(
                      RiffIcons.lock,
                      size: 16.r,
                      color: RiffPalette.of(context).muted,
                      label: s.privateAccount,
                    ),
                    SizedBox(width: 10.w),
                  ],
                  Flexible(
                    child: RiffButton(
                      label: status == 'following'
                          ? s.followingStatus
                          : status == 'pending'
                          ? s.requestedBtn
                          : s.followBtn,
                      kind: follows
                          ? RiffButtonKind.quiet
                          : RiffButtonKind.primary,
                      small: true,
                      onPressed: () => _toggleFollow(u),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: 6,
    itemBuilder: (_, __) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        children: [
          const RiffPersonSkeleton(),
          const Spacer(),
          const RiffSkeleton(width: 84, height: 36, radius: 18),
        ],
      ),
    ),
  );
}
