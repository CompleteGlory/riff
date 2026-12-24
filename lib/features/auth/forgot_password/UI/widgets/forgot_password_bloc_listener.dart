import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_cubit.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_state.dart';
import 'package:riff/generated/l10n.dart';

/// Goes on to entering the code once it has been sent.
class ForgotPasswordBlocListener extends StatelessWidget {
  const ForgotPasswordBlocListener({
    super.key,
    this.child = const SizedBox.shrink(),
  });

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
        listener: (context, state) => state.whenOrNull(
          success: (_) => Navigator.of(context).pushReplacementNamed(
            Routes.enterCode,
            // Each screen of the reset has its own cubit, so the email goes
            // along with the navigation.
            arguments: context.read<ForgotPasswordCubit>().mailController.text,
          ),
          failure: (error) => showRiffSnack(
            context,
            error.message ?? S.of(context).somethingWentWrong,
          ),
        ),
        child: child,
      );
}
