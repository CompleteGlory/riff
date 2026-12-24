import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/new_user_onboarding/data/repos/suggested_users_repo.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_media.dart';
import 'package:riff/features/home/follow/UI/widgets/follow_pill.dart';
import 'package:riff/features/home/notifications/UI/post_by_id_screen.dart';
import 'package:riff/features/home/search/data/models/search_user.dart';
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:riff/generated/l10n.dart';

/// A feed with nobody followed yet: people to follow, and what they post.
class FeedEmptyState extends StatefulWidget {
  const FeedEmptyState({super.key});

  @override
  State<FeedEmptyState> createState() => _FeedEmptyStateState();
}

class _FeedEmptyStateState extends State<FeedEmptyState> {
  final SuggestedUsersRepo _suggestedRepo = getIt<SuggestedUsersRepo>();

  List<SearchUser>? _people;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await _suggestedRepo.getSuggested();
    // Scrolling past the empty state while this is in flight disposes the
    // widget. `setState` is `_element!.markNeedsBuild()` once the debug
    // asserts are stripped, so in a release build that is not a warning —
    // it is `Null check operator used on a null value`, fatal, which is how
    // this reached Sentry.
    if (!mounted) return;
    setState(
      () => _people = result.when(
        success: (users) => users.take(5).toList(),
        failure: (_) => [],
      ),
    );
  }

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final people = _people;
    final posts = [
      for (final person in people ?? <SearchUser>[])
        for (final post in person.topPosts)
          if (post.media?.isNotEmpty ?? false) post,
    ]..sort((a, b) => b.likesCount.compareTo(a.likesCount));

    return CustomScrollView(
      // Pull to refresh has to work on a page too short to scroll.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 12.h),
          sliver: SliverList.list(
            children: [
              Text(
                s.feedStartsHere,
                style: RiffText.s24.copyWith(color: p.text),
              ),
              SizedBox(height: 6.h),
              Text(
                s.followArtistsToFillFeed,
                style: RiffText.s15.copyWith(color: p.muted),
              ),
            ],
          ),
        ),
        if (people == null)
          SliverList.builder(
            itemCount: 5,
            itemBuilder: (_, _) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: const RiffPersonSkeleton(),
            ),
          )
        else if (people.isEmpty)
          SliverToBoxAdapter(
            child: RiffEmptyState(
              art: RiffArt.choir,
              title: s.noSuggestionsYet,
              body: s.noSuggestionsYetBody,
            ),
          )
        else
          SliverList.list(
            children: [
              for (final person in people)
                RiffPersonRow(
                  seed: person.id,
                  name: person.fullName,
                  subtitle: '@${person.username}',
                  imageUrl: person.profileImageUrl,
                  onTap: () => _open(UserProfileScreen(userId: person.id)),
                  trailing: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 150.w),
                    child: FollowPill(userId: person.id),
                  ),
                ),
            ],
          ),
        if (posts.isNotEmpty) ...[
          SliverToBoxAdapter(child: RiffSectionLabel(s.popularPosts)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            sliver: SliverGrid.count(
              crossAxisCount: 3,
              mainAxisSpacing: 6.r,
              crossAxisSpacing: 6.r,
              children: [
                for (final post in posts.take(6))
                  Semantics(
                    button: true,
                    label: post.content,
                    child: GestureDetector(
                      onTap: () => _open(PostByIdScreen(postId: post.id)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            PostMedia(post.media!.first),
                            if (isVideoUrl(post.media!.first))
                              const PlayMark(size: 36),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 16.h),
        ),
      ],
    );
  }
}
