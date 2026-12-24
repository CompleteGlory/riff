import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/utils/media_url.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/block/data/repos/block_repo.dart';
import 'package:riff/features/home/chat/UI/chat_detail_screen.dart';
import 'package:riff/features/home/chat/data/repos/chat_repo.dart';
import 'package:riff/features/home/chat/data/services/chat_socket_service.dart';
import 'package:riff/features/home/chat/logic/cubit/chat_cubit.dart';
import 'package:riff/features/home/chat/logic/cubit/chats_list_cubit.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/fullscsreen_image.dart';
import 'package:riff/features/home/feed/data/repos/report_repo.dart';
import 'package:riff/features/home/follow/UI/follow_list_screen.dart';
import 'package:riff/features/home/notifications/logic/cubit/notifications_cubit.dart';
import 'package:riff/features/home/profile/UI/widgets/music_tags.dart';
import 'package:riff/features/home/profile/UI/widgets/profile_parts.dart';
import 'package:riff/features/home/user_profile/data/models/user_profile_model.dart';
import 'package:riff/features/home/user_profile/logic/cubit/user_profile_cubit.dart';
import 'package:riff/features/social_share/UI/widgets/now_playing_card.dart';
import 'package:riff/generated/l10n.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  const UserProfileScreen({super.key, required this.userId});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late final UserProfileCubit _cubit;
  String _currentUserId = '';
  bool _openingChat = false;

  bool get _isMe =>
      _currentUserId.isNotEmpty && _currentUserId == widget.userId;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<UserProfileCubit>();
    _cubit.loadProfile(widget.userId);
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    final id =
        await SharedPrefHelper.getString(SharedPrefKeys.userId) as String;
    if (mounted) setState(() => _currentUserId = id);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  // ── Following ───────────────────────────────────────────────────────────────

  Future<void> _unfollow() async {
    await _cubit.unfollow(widget.userId);
    if (!mounted) return;
    try {
      context.read<NotificationsCubit>().silentRefresh();
    } catch (_) {
      // Not provided on every route here; the badge catches up on its own.
    }
  }

  Future<void> _onFollowing(UserProfileModel profile) async {
    final s = S.of(context);
    final unfollow = await showRiffSheet<bool>(
      context,
      children: (sheet) => [
        RiffPersonRow(
          seed: profile.id,
          name: profile.fullName,
          subtitle: '@${profile.username}',
          imageUrl: profile.profileImageUrl,
        ),
        RiffSheetOption(
          icon: RiffIcons.close,
          label: s.unfollowBtn,
          destructive: true,
          onTap: () => Navigator.pop(sheet, true),
        ),
        RiffSheetOption(
          icon: RiffIcons.back,
          label: s.cancelBtn,
          onTap: () => Navigator.pop(sheet),
        ),
      ],
    );
    if (unfollow != true || !mounted) return;
    await _unfollow();
    final state = _cubit.state;
    if (!mounted ||
        state is! UserProfileLoaded ||
        !state.profile.isFollowingMe) {
      return;
    }
    final remove = await showRiffConfirm(
      context,
      title: s.removeFollowerTitle,
      body: s.removeFollowerBody(profile.fullName),
      cancelLabel: s.keepBtn,
      confirmLabel: s.removeBtn,
    );
    if (remove) await _cubit.removeFollower(widget.userId);
  }

  // ── Messaging ───────────────────────────────────────────────────────────────

  Future<void> _openChat() async {
    // Synchronous guard, not just the setState flag: two taps in the same frame
    // both see the old value and both fire, and the endpoint creates a second
    // conversation when two calls race.
    if (_openingChat) return;
    setState(() => _openingChat = true);
    final conversation = await getIt<ChatsListCubit>().startDirectConversation(
      widget.userId,
    );
    if (!mounted) return;
    setState(() => _openingChat = false);
    if (conversation == null) {
      showRiffSnack(context, S.of(context).couldNotStartChat);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            // .value — ChatsListCubit is an app-lifetime singleton; providing
            // it with create: would close it when this route pops and freeze
            // the chat list for the rest of the session.
            BlocProvider.value(value: getIt<ChatsListCubit>()),
            BlocProvider(
              create: (_) =>
                  ChatCubit(getIt<ChatRepo>(), getIt<ChatSocketService>()),
            ),
          ],
          child: ChatDetailScreen(conversation: conversation),
        ),
      ),
    );
  }

  // ── Report and block ────────────────────────────────────────────────────────

  Future<void> _showMenu(String username) async {
    final s = S.of(context);
    final action = await showRiffSheet<VoidCallback>(
      context,
      children: (sheet) => [
        RiffSheetOption(
          icon: RiffIcons.flag,
          label: s.reportLabel,
          onTap: () => Navigator.pop(sheet, _report),
        ),
        RiffSheetOption(
          icon: RiffIcons.block,
          label: s.blockLabel,
          destructive: true,
          onTap: () => Navigator.pop(sheet, () => _block(username)),
        ),
      ],
    );
    if (mounted) action?.call();
  }

  void _report() => showRiffSheet<void>(
    context,
    children: (_) => [_ReportAccount(userId: widget.userId, screen: context)],
  );

  Future<void> _block(String username) async {
    final s = S.of(context);
    final confirmed = await showRiffConfirm(
      context,
      title: s.blockUserTitle(username),
      body: s.blockUserBody,
      cancelLabel: s.cancelBtn,
      confirmLabel: s.blockLabel,
    );
    if (!confirmed) return;
    try {
      await getIt<BlockRepo>().blockUser(widget.userId);
      if (!mounted) return;
      showRiffSnack(context, s.userBlocked(username), icon: RiffIcons.check);
      Navigator.pop(context); // pop profile screen
    } catch (_) {
      if (mounted) showRiffSnack(context, s.blockFailed);
    }
  }

  // ── Page ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<UserProfileCubit, UserProfileState>(
        builder: (context, state) {
          final p = RiffPalette.of(context);
          return switch (state) {
            UserProfileLoaded() => Scaffold(
              backgroundColor: p.background,
              body: _page(state),
            ),
            UserProfileFailure(:final message) => Scaffold(
              backgroundColor: p.background,
              appBar: const RiffAppBar(title: ''),
              body: AppErrorWidget(
                message: message,
                onRetry: () => _cubit.loadProfile(widget.userId),
              ),
            ),
            _ => Scaffold(
              backgroundColor: p.background,
              body: Stack(
                children: [
                  const ProfileSkeleton(),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        8,
                        0,
                        0,
                      ),
                      child: SizedBox.square(dimension: 40, child: _back()),
                    ),
                  ),
                ],
              ),
            ),
          };
        },
      ),
    );
  }

  Widget _back() => StageButton(
    icon: RiffIcons.back,
    label: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: () => Navigator.maybePop(context),
  );

  Widget _page(UserProfileLoaded state) {
    final s = S.of(context);
    final profile = state.profile;
    final follows = profile.followStatus == 'following';
    final canSeeInside = _isMe || !profile.isPrivate || follows;
    final tags = [...?profile.instruments, ...?profile.genres];
    final photo = MediaUrl.resolve(profile.profileImageUrl);

    VoidCallback? list(FollowListType type) => !canSeeInside
        ? null
        : () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FollowListScreen(
                userId: widget.userId,
                type: type,
                profileName: profile.username,
              ),
            ),
          );

    return RefreshIndicator(
      onRefresh: () => _cubit.loadProfile(widget.userId),
      color: RiffPalette.ink,
      backgroundColor: RiffPalette.lime,
      edgeOffset: 226.h,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          ProfileStage(
            seed: profile.id,
            name: profile.fullName,
            username: profile.username,
            imageUrl: profile.profileImageUrl,
            isPrivate: profile.isPrivate,
            onOpenPhoto: photo == null
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FullScreenImage.single(imageUrl: photo),
                    ),
                  ),
            leading: _back(),
            action: _isMe
                ? null
                : StageButton(
                    icon: RiffIcons.more,
                    label: s.moreOptions,
                    onPressed: () => _showMenu(profile.username),
                  ),
          ),
          SliverToBoxAdapter(
            child: NowPlayingCard(isOwnProfile: false, userId: profile.id),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileCounts(
                  posts: profile.postsCount,
                  followers: profile.followersCount,
                  following: profile.followingCount,
                  onFollowers: list(FollowListType.followers),
                  onFollowing: list(FollowListType.following),
                ),
                ProfileBio(profile.bio),
                if (!_isMe) _actions(profile),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                  child: tags.isEmpty ? null : MusicTags(tags),
                ),
                if (tags.isNotEmpty) SizedBox(height: 16.h),
              ],
            ),
          ),
          if (canSeeInside)
            ProfilePosts(posts: state.posts)
          else
            SliverToBoxAdapter(
              child: ProfileNote(
                icon: RiffIcons.lock,
                title: s.accountIsPrivate,
                body: s.onlyFollowersSeePosts,
              ),
            ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: MediaQuery.paddingOf(context).bottom + 24.h,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions(UserProfileModel profile) {
    final s = S.of(context);
    final follow = switch (profile.followStatus) {
      'following' => RiffButton(
        label: s.followingStatus,
        kind: RiffButtonKind.quiet,
        onPressed: () => _onFollowing(profile),
      ),
      'pending' => RiffButton(
        label: s.requestedBtn,
        kind: RiffButtonKind.quiet,
        onPressed: _unfollow,
      ),
      _ => RiffButton(
        label: profile.isPrivate ? s.requestBtn : s.followBtn,
        onPressed: () => _cubit.follow(widget.userId),
      ),
    };
    final canMessage =
        profile.followStatus == 'following' || profile.isFollowingMe;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
      child: Row(
        children: [
          Expanded(child: follow),
          if (canMessage) ...[
            SizedBox(width: 8.w),
            Expanded(
              child: RiffButton(
                label: s.messageBtn,
                kind: RiffButtonKind.quiet,
                loading: _openingChat,
                onPressed: _openChat,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReportAccount extends StatefulWidget {
  const _ReportAccount({required this.userId, required this.screen});

  final String userId;

  /// The profile underneath, which outlives the sheet and shows the result.
  final BuildContext screen;

  @override
  State<_ReportAccount> createState() => _ReportAccountState();
}

class _ReportAccountState extends State<_ReportAccount> {
  String? _reason;
  bool _sending = false;

  Future<void> _submit() async {
    setState(() => _sending = true);
    final result = await getIt<ReportRepo>().reportUser(
      userId: widget.userId,
      reason: _reason!,
    );
    if (!mounted) return;
    final s = S.of(context);
    Navigator.pop(context);
    if (!widget.screen.mounted) return;
    result.when(
      success: (_) => showRiffSnack(
        widget.screen,
        s.reportSubmittedThankYou,
        icon: RiffIcons.check,
      ),
      failure: (_) => showRiffSnack(widget.screen, s.failedToSubmitReport),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
          child: Text(
            s.whyReportingAccount,
            style: RiffText.s18.copyWith(color: p.text),
          ),
        ),
        RiffChoices(
          // The keys are what the moderators read, so they stay in English.
          options: {
            'Spam or misleading': s.spamOrMisleading,
            'Hate speech or discrimination': s.hateSpeechOrDiscrimination,
            'Harassment or bullying': s.harassmentOrBullying,
            'Impersonation': s.impersonation,
            'Violence or dangerous content': s.violenceOrDangerous,
            'Nudity or sexual content': s.nudityOrSexual,
            'Intellectual property violation': s.intellectualPropertyViolation,
            'Other': s.otherReason,
          },
          selected: _reason,
          onSelected: (reason) => setState(() => _reason = reason),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 14.h),
          child: Text(
            s.yourReportIsAnonymous,
            style: RiffText.s13.copyWith(color: p.muted),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
          child: RiffButton(
            label: s.submitReportBtn,
            loading: _sending,
            onPressed: _reason == null ? null : _submit,
          ),
        ),
      ],
    );
  }
}
