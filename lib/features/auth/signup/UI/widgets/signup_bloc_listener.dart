import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/signup/logic/cubit/signup_cubit.dart';
import 'package:riff/features/auth/signup/logic/cubit/signup_state.dart';
import 'package:riff/generated/l10n.dart';

/// Goes on to setup on success and says what went wrong otherwise.
class SignupBlocListener extends StatelessWidget {
  const SignupBlocListener({super.key, this.child = const SizedBox.shrink()});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<SignupCubit, SignupState>(
    listener: (context, state) => state.whenOrNull(
      success: (_) => Navigator.of(context).pushNamedAndRemoveUntil(
        Routes.newUserOnboarding,
        ModalRoute.withName(Routes.login),
      ),
      failure: (error) => showRiffSnack(
        context,
        error.message ?? S.of(context).somethingWentWrong,
      ),
    ),
    child: child,
  );
}
