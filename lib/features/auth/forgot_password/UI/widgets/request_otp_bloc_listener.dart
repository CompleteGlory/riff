import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_cubit.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_state.dart';
import 'package:riff/generated/l10n.dart';

/// Goes on to choosing a password once the code is accepted.
class VerifyOTPBlocListener extends StatelessWidget {
  const VerifyOTPBlocListener({
    super.key,
    this.child = const SizedBox.shrink(),
  });

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
        listener: (context, state) => state.whenOrNull(
          // The token goes with the navigation, the same way the email
          // does one screen earlier. Each route builds its own cubit, so
          // anything left on this one does not survive the push.
          otpVerified: (_) => Navigator.of(context).pushReplacementNamed(
            Routes.resetPassword,
            arguments: context.read<ForgotPasswordCubit>().resetToken,
          ),
          otpVerificationFailed: (error) => showRiffSnack(
            context,
            error.message ?? S.of(context).somethingWentWrong,
          ),
        ),
        child: child,
      );
}
