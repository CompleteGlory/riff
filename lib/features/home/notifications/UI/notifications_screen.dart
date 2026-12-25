import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/helpers/app_date_time.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/feed/data/repos/comment_repo.dart';
import 'package:riff/features/home/follow/UI/widgets/follow_pill.dart';
import 'package:riff/features/home/follow/logic/cubit/follow_cubit.dart';
import 'package:riff/features/home/notifications/UI/flagged_comment_detail_screen.dart';
import 'package:riff/features/home/notifications/UI/flagged_post_detail_screen.dart';
import 'package:riff/features/home/notifications/UI/post_by_id_screen.dart';
import 'package:riff/features/home/notifications/data/models/notification_model.dart';
import 'package:riff/features/home/notifications/logic/cubit/notifications_cubit.dart';
import 'package:riff/features/home/profile_settings/UI/profile_settings_screen.dart'
    show ProfileSettingsArgs;
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Reports whether the OS has notifications turned off for this app.
typedef NotificationsDeniedCheck = Future<bool> Function();

Future<bool> _firebaseNotificationsDenied() async {
  // Use FirebaseMessaging's authorization status — the source this app actually
  // requests notification permission through. On iOS, permission_handler's
  // `Permission.notification.status` can report `denied` even when the user has
  // authorized notifications (they were granted via FCM, not permission_handler),
  // which made this banner show incorrectly. `authorized` and `provisional` both
  // mean notifications are on.
  final settings = await FirebaseMessaging.instance.getNotificationSettings();
  return settings.authorizationStatus == AuthorizationStatus.denied ||
      settings.authorizationStatus == AuthorizationStatus.notDetermined;
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    this.notificationsDenied = _firebaseNotificationsDenied,
  });

  /// Injectable so widget tests don't need a live Firebase.
  final NotificationsDeniedCheck notificationsDenied;

  @override
  Widget build(BuildContext context) {
    // Cubit already provided via BlocProvider.value from HomeLayout
    return _NotificationsBody(notificationsDenied: notificationsDenied);
  }
}

class _NotificationsBody extends StatefulWidget {
  const _NotificationsBody({required this.notificationsDenied});

  final NotificationsDeniedCheck notificationsDenied;

  @override
  State<_NotificationsBody> createState() => _NotificationsBodyState();
}

class _NotificationsBodyState extends State<_NotificationsBody>
    with WidgetsBindingObserver {
  bool _notifsDenied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check when user returns from Settings
    if (state == AppLifecycleState.resumed) _checkPermission();
  }

  Future<void> _checkPermission() async {
    final denied = await widget.notificationsDenied();
    if (mounted) {
      setState(() => _notifsDenied = denied);
    }
  }

  Future<void> _markAllRead() async {
    // A silent no-op used to be indistinguishable from success, which is what
    // "sometimes it works, sometimes it doesn't" looked like.
    final ok = await context.read<NotificationsCubit>().markAllRead();
    if (!ok && mounted) showRiffSnack(context, S.of(context).markAllReadFailed);
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        final items = state is NotificationsLoaded
            ? state.notifications
            : const <NotificationModel>[];
        final anyUnread = items.any((n) => !n.isRead);
        return Scaffold(
          backgroundColor: p.background,
          appBar: RiffAppBar(
            title: s.notificationsTitle,
            actions: [
              if (items.isNotEmpty)
                TextButton(
                  onPressed: anyUnread ? _markAllRead : null,
                  child: Text(
                    s.markAllRead,
                    style: RiffText.s14.copyWith(
                      color: anyUnread ? p.accentText : p.muted,
                    ),
                  ),
                ),
            ],
          ),
          body: RiffColumn(
            child: switch (state) {
              NotificationsError(:final message) => AppErrorWidget(
                message: message,
                onRetry: context.read<NotificationsCubit>().load,
              ),
              NotificationsLoaded() => _list(context, items),
              _ => ListView.separated(
                padding: EdgeInsets.all(16.r),
                itemCount: 6,
                separatorBuilder: (_, _) => SizedBox(height: 20.h),
                itemBuilder: (_, _) => const RiffPersonSkeleton(),
              ),
            },
          ),
        );
      },
    );
  }

  Widget _list(BuildContext context, List<NotificationModel> items) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final cubit = context.read<NotificationsCubit>();
    return RefreshIndicator(
      onRefresh: cubit.load,
      color: p.accentText,
      backgroundColor: p.raised,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (_notifsDenied) const SliverToBoxAdapter(child: _TurnedOff()),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: RiffEmptyState(
                  art: RiffArt.hang,
                  title: s.noNotificationsYet,
                  body: s.notificationsEmptyBody,
                ),
              ),
            )
          else
            SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, i) => Dismissible(
                key: ValueKey(items[i].id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => cubit.removeNotification(items[i].id),
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  padding: EdgeInsetsDirectional.only(end: 24.w),
                  color: RiffPalette.danger,
                  child: RiffIcon(
                    RiffIcons.trash,
                    size: 22.r,
                    color: RiffPalette.ink,
                  ),
                ),
                child: _Row(notification: items[i], cubit: cubit),
              ),
            ),
        ],
      ),
    );
  }
}

/// The phone has notifications off for Riff.
class _TurnedOff extends StatelessWidget {
  const _TurnedOff();

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(24.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: openAppSettings,
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Row(
              children: [
                RiffIcon(RiffIcons.bell, size: 22.r, color: p.text),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.notificationsOffTitle,
                        style: RiffText.label.copyWith(color: p.text),
                      ),
                      Text(
                        s.notificationsOffBody,
                        style: RiffText.s13.copyWith(color: p.muted),
                      ),
                    ],
                  ),
                ),
                RiffIcon(RiffIcons.next, size: 18.r, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.notification, required this.cubit});

  final NotificationModel notification;
  final NotificationsCubit cubit;

  String? _meta(String key) {
    final value = notification.metadata?[key]?.trim();
    return value == null || value.isEmpty || value == 'null' ? null : value;
  }

  int? _id(String key) => int.tryParse(_meta(key) ?? '');

  bool get _isNudge => notification.type == 'complete_profile';

  /// From Riff rather than from a person.
  bool get _isSystem => notification.sender == null || _isNudge;

  // ── Where a tap goes ─────────────────────────────────────────────────────

  void _push(BuildContext context, Widget page) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => withHomeCubit(context, page)),
  );

  Future<void> _open(BuildContext context) async {
    if (_isNudge) {
      return _openProfileSettings(context, cubit, notification.id);
    }
    cubit.markRead(notification.id);
    final postId = _id('post_id');
    final commentId = _id('comment_id');

    if (_isSystem) {
      if (commentId != null || notification.type == 'comment_flagged') {
        _push(
          context,
          FlaggedCommentDetailScreen(
            commentId: commentId,
            postId: postId,
            flagTitle: _meta('title'),
            flagBody: _meta('body'),
          ),
        );
      } else if (postId != null || notification.type == 'post_flagged') {
        _push(
          context,
          FlaggedPostDetailScreen(
            postId: postId,
            flagTitle: _meta('title'),
            flagBody: _meta('body'),
          ),
        );
      }
      return;
    }

    switch (notification.type) {
      case 'like' || 'comment' || 'share':
        await _openPost(context, postId: postId, commentId: commentId);
      default:
        _openProfile(context);
    }
  }

  void _openProfile(BuildContext context) =>
      _push(context, UserProfileScreen(userId: notification.sender!.id));

  Future<void> _openPost(
    BuildContext context, {
    int? postId,
    int? commentId,
  }) async {
    // A share opens the share itself, where what they wrote is.
    var id = notification.type == 'share'
        ? _id('share_post_id') ?? postId
        : postId;
    if (id == null && commentId != null) {
      // A like on a comment only says which comment.
      final result = await getIt<CommentRepo>().getCommentById(commentId);
      result.whenOrNull(
        success: (data) {
          final post = data['post'];
          if (post is Map) id = int.tryParse('${post['id']}');
        },
      );
    }
    if (!context.mounted) return;
    if (id == null) {
      showRiffSnack(context, S.of(context).postNotFoundDeleted);
      return;
    }
    _push(
      context,
      PostByIdScreen(
        postId: id!,
        openComments: notification.type == 'comment' || commentId != null,
      ),
    );
  }

  // ── Layout ───────────────────────────────────────────────────────────────

  String _message(S s) => switch (notification.type) {
    'follow' => s.startedFollowingYou,
    'follow_request' => s.requestedToFollowYou,
    'follow_accepted' => s.acceptedYourFollowRequest,
    'like' when _meta('comment_id') != null => s.likedYourComment,
    'like' => s.likedYourPost,
    'comment' => s.commentedOnYourPost,
    'share' => s.sharedYourPost,
    _ => _meta('body') ?? '',
  };

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      child: Material(
        key: notification.isRead ? null : const ValueKey('unread'),
        color: notification.isRead ? p.background : p.surface,
        borderRadius: BorderRadius.circular(22.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 11.h),
            child: Row(
              children: _isSystem ? _fromRiff(context) : _fromPerson(context),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fromRiff(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final (icon, color, title, body) = switch (notification.type) {
      'complete_profile' => (
        RiffIcons.note,
        RiffPalette.accent,
        s.completeYourProfile,
        s.addGenresInstruments,
      ),
      'post_flagged' => (
        RiffIcons.flag,
        RiffArt.drum.color,
        _meta('title') ?? s.yourPostFlagged,
        _meta('body') ?? s.tapToSeeWhy,
      ),
      'comment_flagged' => (
        RiffIcons.flag,
        RiffArt.drum.color,
        _meta('title') ?? s.yourCommentFlagged,
        _meta('body') ?? s.tapToSeeWhy,
      ),
      _ => (
        RiffIcons.shield,
        RiffArt.violin.color,
        _meta('title') ?? s.noteFromRiff,
        _meta('body') ?? '',
      ),
    };
    final muted = RiffText.s13.copyWith(color: p.muted);
    return [
      Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Center(
          child: RiffIcon(icon, size: 22.r, color: RiffPalette.ink),
        ),
      ),
      SizedBox(width: 12.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: RiffText.s14.strong.copyWith(color: p.text)),
            if (body.isNotEmpty) Text(body, style: muted),
            Text(timeAgoFrom(notification.createdAt), style: muted),
          ],
        ),
      ),
      if (_isNudge) ...[
        SizedBox(width: 10.w),
        RiffButton(
          label: s.notificationSetUpBtn,
          small: true,
          onPressed: () => _open(context),
        ),
      ],
    ];
  }

  List<Widget> _fromPerson(BuildContext context) {
    final p = RiffPalette.of(context);
    final sender = notification.sender!;
    final name = sender.fullName.isEmpty ? sender.username : sender.fullName;
    return [
      GestureDetector(
        onTap: () => _openProfile(context),
        child: RiffAvatar(
          seed: sender.id,
          imageUrl: sender.profileImageUrl,
          size: 48,
        ),
      ),
      SizedBox(width: 12.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                text: name,
                style: RiffText.s14.strong.copyWith(color: p.text),
                children: [
                  TextSpan(
                    text: ' ${_message(S.of(context))}',
                    style: RiffText.s14.copyWith(color: p.muted),
                  ),
                ],
              ),
              style: RiffText.s14,
            ),
            Text(
              timeAgoFrom(notification.createdAt),
              style: RiffText.s13.copyWith(color: p.muted),
            ),
          ],
        ),
      ),
      if (notification.type.startsWith('follow')) ...[
        SizedBox(width: 10.w),
        if (notification.type == 'follow_request')
          _Answer(notification: notification, cubit: cubit)
        else
          _FollowBack(notification: notification, cubit: cubit),
      ],
    ];
  }
}

/// Opens Profile Settings — where genres and instruments are actually edited —
/// for the "Complete your profile" nudge, then clears the nudge.
///
/// This used to push [InstrumentsScreen] with an `onFinish` that popped twice to
/// unwind the genres and instruments screens it had stacked. Profile Settings is
/// the screen those fields live on for every other entry point, so the nudge now
/// lands in the same place — scrolled straight to the two pickers it is about.
///
/// The route wants the loaded profile plus the [HomeCubit] it came from. That
/// cubit is above us whenever the notifications screen is reached from the home
/// shell — but this screen is also a push-notification destination
/// (`Routes.notifications` provides only the notifications cubit), so fall back
/// to a throwaway instance and close it again on the way out.
Future<void> _openProfileSettings(
  BuildContext context,
  NotificationsCubit notifsCubit,
  int notificationId,
) async {
  final nav = Navigator.of(context);
  final couldNotOpen = S.of(context).profileSettingsUnavailable;

  HomeCubit? shared;
  try {
    shared = context.read<HomeCubit>();
  } catch (_) {}
  final homeCubit = shared ?? getIt<HomeCubit>();

  try {
    // HomeCubit fetches the profile in its constructor, so a freshly resolved
    // one — or a shared one on a slow first load — may not have it yet.
    var profile = homeCubit.profile;
    if (profile == null) {
      await homeCubit.refreshProfile();
      profile = homeCubit.profile;
    }

    if (profile == null) {
      if (context.mounted) showRiffSnack(context, couldNotOpen);
      return;
    }

    await nav.pushNamed(
      Routes.profileSettings,
      arguments: ProfileSettingsArgs(
        profile: profile,
        homeCubit: homeCubit,
        scrollToPreferences: true,
      ),
    );

    // Acted on — the nudge has served its purpose, so it goes. Deleting rather
    // than marking read because it is a standing reminder, not an event: a read
    // copy sitting in the list is just clutter.
    //
    // Safe even if the user backed out without filling anything in. The
    // scheduler re-creates it within three days while the profile is still
    // incomplete, and upsertSystemUnique keeps that at one row.
    await notifsCubit.removeNotification(notificationId);
  } finally {
    // Only ours to dispose. Closing the shared one would tear down the home
    // shell's state along with it.
    if (shared == null) await homeCubit.close();
  }
}

class _FollowBack extends StatelessWidget {
  const _FollowBack({required this.notification, required this.cubit});

  final NotificationModel notification;
  final NotificationsCubit cubit;

  @override
  Widget build(BuildContext context) => FollowPill(
    userId: notification.sender!.id,
    status: notification.followBackStatus,
    confirmName: notification.sender!.fullName,
    onChanged: (status) =>
        cubit.updateFollowBackStatus(notification.id, status),
  );
}

/// Accept or delete a request to follow. Accepting leaves the row, to follow
/// them back from.
class _Answer extends StatefulWidget {
  const _Answer({required this.notification, required this.cubit});

  final NotificationModel notification;
  final NotificationsCubit cubit;

  @override
  State<_Answer> createState() => _AnswerState();
}

class _AnswerState extends State<_Answer> {
  bool _busy = false;
  bool _accepted = false;

  Future<void> _answer(bool accept) async {
    setState(() => _busy = true);
    final follows = getIt<FollowCubit>();
    final id = widget.notification.sender!.id;
    // Neither throws: they say whether it worked.
    final ok = await (accept
        ? follows.acceptFollow(id)
        : follows.rejectFollow(id));
    await follows.close();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _accepted = ok && accept;
    });
    if (!ok) {
      showRiffSnack(context, S.of(context).followRequestFailed);
    } else if (!accept) {
      unawaited(widget.cubit.removeNotification(widget.notification.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (_accepted) {
      return _FollowBack(
        notification: widget.notification,
        cubit: widget.cubit,
      );
    }
    if (_busy) return const RiffSpinner(size: 20);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 170.w),
      child: Wrap(
        spacing: 6.w,
        runSpacing: 6.h,
        alignment: WrapAlignment.end,
        children: [
          RiffButton(
            label: s.acceptBtn,
            small: true,
            onPressed: () => _answer(true),
          ),
          RiffButton(
            label: s.deleteBtn,
            kind: RiffButtonKind.quiet,
            small: true,
            onPressed: () => _answer(false),
          ),
        ],
      ),
    );
  }
}
