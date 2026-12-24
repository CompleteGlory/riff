import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/add_post/logic/cubit/update_post_cubit.dart';
import 'package:riff/features/home/add_post/ui/widgets/delete_post_confirm_dialog.dart';
import 'package:riff/features/home/add_post/ui/widgets/update_post_listener.dart';
import 'package:riff/features/home/add_post/ui/widgets/update_post_screen.dart';
import 'package:riff/features/home/feed/Ui/widgets/report_sheet.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/generated/l10n.dart';

/// Edit and delete on your own post, report on anyone else's.
void showPostOptions({
  required bool isMine,
  required BuildContext context,
  required Post post,
}) {
  final s = S.of(context);
  showRiffSheet<void>(
    context,
    children: (sheet) {
      Widget option(
        RiffIcons icon,
        String label,
        VoidCallback action, {
        bool destructive = false,
      }) => RiffSheetOption(
        icon: icon,
        label: label,
        destructive: destructive,
        onTap: () {
          Navigator.pop(sheet);
          // The post may have left the screen while its menu was open.
          if (context.mounted) action();
        },
      );
      return [
        if (isMine) ...[
          option(
            RiffIcons.edit,
            s.editPostOption,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: getIt<UpdatePostCubit>(),
                  child: UpdatePostListener(
                    child: UpdatePostScreen(post: post),
                  ),
                ),
              ),
            ),
          ),
          option(
            RiffIcons.trash,
            s.deletePostOption,
            () => confirmDeletePost(context, post.id.toString()),
            destructive: true,
          ),
        ] else
          option(
            RiffIcons.flag,
            s.reportPostOption,
            () => showReportSheet(
              context,
              target: ReportTarget.post,
              id: post.id.toString(),
            ),
          ),
      ];
    },
  );
}
