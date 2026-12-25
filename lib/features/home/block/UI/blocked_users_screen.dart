import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/app_error_widget.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/block/data/models/blocked_user.dart';
import 'package:riff/features/home/block/logic/cubit/block_cubit.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BlockCubit>().loadBlockedUsers();
  }

  Future<void> _unblock(BlockedUser user) async {
    final s = S.of(context);
    final confirmed = await showRiffConfirm(
      context,
      title: s.unblockTitle,
      body: s.unblockBody(user.username),
      cancelLabel: s.cancelBtn,
      confirmLabel: s.unblockBtn,
      destructive: false,
    );
    if (!confirmed || !mounted) return;
    final done = await context.read<BlockCubit>().unblockUser(user.id);
    if (!done && mounted) showRiffSnack(context, s.unblockFailed);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      backgroundColor: RiffPalette.of(context).background,
      appBar: RiffAppBar(title: s.blockedUsersDrawer),
      body: RiffColumn(
        child: BlocBuilder<BlockCubit, BlockState>(
          builder: (context, state) => switch (state) {
            BlockError(:final message) => AppErrorWidget(
              message: message,
              onRetry: context.read<BlockCubit>().loadBlockedUsers,
            ),
            BlockLoaded(blockedUsers: []) => RiffEmptyState(
              art: RiffArt.hang,
              title: s.noBlockedUsers,
              body: s.noBlockedUsersBody,
            ),
            BlockLoaded(:final blockedUsers) => ListView.builder(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              itemCount: blockedUsers.length,
              itemBuilder: (_, i) => RiffPersonRow(
                seed: blockedUsers[i].id,
                name: blockedUsers[i].fullName,
                subtitle: '@${blockedUsers[i].username}',
                imageUrl: blockedUsers[i].profileImageUrl,
                trailing: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 150.w),
                  child: RiffButton(
                    label: s.unblockBtn,
                    kind: RiffButtonKind.quiet,
                    small: true,
                    onPressed: () => _unblock(blockedUsers[i]),
                  ),
                ),
              ),
            ),
            _ => ListView.builder(
              itemCount: 4,
              itemBuilder: (_, __) => Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: const RiffPersonSkeleton(),
              ),
            ),
          },
        ),
      ),
    );
  }
}
