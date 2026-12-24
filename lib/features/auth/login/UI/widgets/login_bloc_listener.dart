import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/services/push_notification_service.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/login/data/models/login_response.dart';
import 'package:riff/features/auth/login/logic/cubit/login_cubit.dart';
import 'package:riff/features/auth/login/logic/cubit/login_state.dart';
import 'package:riff/generated/l10n.dart';

/// Goes home on success and says what went wrong otherwise. Progress is shown
/// by the button that was pressed.
class LoginBlocListener extends StatelessWidget {
  const LoginBlocListener({
    super.key,
    this.isSignupFlow = false,
    this.onLoginSuccess,
    this.child = const SizedBox.shrink(),
  });

  /// When true, says so if the Google account already existed (i.e. the user
  /// tried to sign UP with an existing Gmail).
  final bool isSignupFlow;

  /// Injectable seam for the post-login side effect (FCM registration) —
  /// defaults to the real singleton; tests can supply a no-op fake to avoid
  /// touching real platform channels.
  final Future<void> Function()? onLoginSuccess;

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<LoginCubit, LoginState>(
    listener: (context, state) => state.whenOrNull<void>(
      success: (response) {
        final s = S.of(context);
        // The message outlives this screen: it is drawn by the app, not by it.
        if (isSignupFlow && !(response as LoginResponse).isNewUser) {
          showRiffSnack(context, s.gmailAlreadyLinked);
        }
        // Register FCM token now that the user is authenticated
        (onLoginSuccess ?? PushNotificationService.instance.init).call();
        // Clear the stack so the user can't go back to signing in.
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(Routes.home, (route) => false);
      },
      failure: (error) {
        final s = S.of(context);
        final message = error.message ?? s.somethingWentWrong;
        final lower = message.toLowerCase();
        showRiffSnack(
          context,
          lower.contains('google') || lower.contains('linked to a')
              ? s.linkedToGoogleAccount
              : message,
        );
      },
    ),
    child: child,
  );
}
