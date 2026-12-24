import 'package:flutter/material.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/add_post/logic/cubit/delete_post_cubit.dart';
import 'package:riff/generated/l10n.dart';

/// Asks first, then deletes the post. Every list holding it drops it by itself
/// (see `PostEvents`).
Future<void> confirmDeletePost(BuildContext context, String postId) async {
  final s = S.of(context);
  final confirmed = await showRiffConfirm(
    context,
    title: s.deletePostDialogTitle,
    body: s.deletePostDialogContent,
    cancelLabel: s.cancelBtn,
    confirmLabel: s.deleteBtn,
  );
  if (!confirmed || !context.mounted) return;
  // Deleting removes the post from under this context, so the message goes to
  // whatever screen is showing by then.
  final screen = Navigator.of(context, rootNavigator: true).context;
  final deleted = await getIt<DeletePostCubit>().deletePost(postId);
  if (!screen.mounted) return;
  showRiffSnack(
    screen,
    deleted ? s.postDeletedSuccessfully : s.failedToDeletePost,
    icon: deleted ? RiffIcons.check : RiffIcons.warn,
  );
}
