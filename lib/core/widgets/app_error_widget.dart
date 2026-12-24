import 'package:flutter/material.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/generated/l10n.dart';

/// A whole screen that failed to load.
///
/// Detects connection vs server errors from [message] automatically,
/// or override with [isConnectionError].
class AppErrorWidget extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;
  final bool? isConnectionError; // null = auto-detect from message

  const AppErrorWidget({
    super.key,
    this.message,
    this.onRetry,
    this.isConnectionError,
  });

  bool get _isConnErr {
    if (isConnectionError != null) return isConnectionError!;
    final msg = (message ?? '').toLowerCase();
    return msg.contains('connection') ||
        msg.contains('network') ||
        msg.contains('socket') ||
        msg.contains('host') ||
        msg.contains('timeout') ||
        msg.contains('unreachable');
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return RiffEmptyState(
      art: RiffArt.techno,
      title: s.somethingWentWrong,
      body: _isConnErr ? s.checkConnectionTryAgain : s.serverProblemTryAgain,
      actionLabel: onRetry == null ? null : s.retryBtn,
      onAction: onRetry,
    );
  }
}
