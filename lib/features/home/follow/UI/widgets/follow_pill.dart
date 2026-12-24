import 'package:flutter/material.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/follow/logic/cubit/follow_cubit.dart';
import 'package:riff/generated/l10n.dart';

/// Follow, Following or Requested.
class FollowPill extends StatefulWidget {
  const FollowPill({
    super.key,
    required this.userId,
    this.status = 'not_following',
    this.onChanged,
    this.confirmName,
  });

  final String userId;

  /// Where things stand to begin with: `following`, `pending` or
  /// `not_following`.
  final String status;

  final ValueChanged<String>? onChanged;

  /// Set to ask "Unfollow {name}?" first, where the pill is easy to hit by
  /// accident.
  final String? confirmName;

  @override
  State<FollowPill> createState() => _FollowPillState();
}

class _FollowPillState extends State<FollowPill> {
  late String _status = widget.status;
  bool _busy = false;

  @override
  void didUpdateWidget(FollowPill old) {
    super.didUpdateWidget(old);
    if (old.status != widget.status) _status = widget.status;
  }

  Future<void> _toggle() async {
    final name = widget.confirmName;
    if (_status == 'following' && name != null) {
      final s = S.of(context);
      final sure = await showRiffConfirm(
        context,
        title: s.unfollowConfirmTitle(name),
        body: s.unfollowConfirmBody,
        cancelLabel: s.cancelBtn,
        confirmLabel: s.unfollowBtn,
      );
      if (!sure || !mounted) return;
    }
    setState(() => _busy = true);
    final before = _status;
    final cubit = getIt<FollowCubit>();
    if (_status == 'not_following') {
      await cubit.follow(widget.userId);
    } else {
      await cubit.unfollow(widget.userId);
    }
    // The cubit never throws: what it ended on says whether it worked.
    final after = cubit.state;
    await cubit.close();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (after is FollowSuccess) _status = after.status;
    });
    if (_status == before) {
      showRiffSnack(context, S.of(context).followFailed);
    } else {
      widget.onChanged?.call(_status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return RiffButton(
      small: true,
      loading: _busy,
      kind: _status == 'not_following'
          ? RiffButtonKind.primary
          : RiffButtonKind.quiet,
      label: switch (_status) {
        'following' => s.followingStatus,
        'pending' => s.requestedBtn,
        _ => s.followBtn,
      },
      onPressed: _toggle,
    );
  }
}
