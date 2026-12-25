import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_cubit.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_state.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Ends the reset once the new password is saved.
class ResetPasswordBlocListener extends StatelessWidget {
  const ResetPasswordBlocListener({
    super.key,
    this.child = const SizedBox.shrink(),
  });

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
        listener: (context, state) => state.whenOrNull(
          // Nothing to go back to: the code and its token are used up.
          resetPasswordSuccess: (_) => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const PasswordUpdatedScreen()),
            (_) => false,
          ),
          resetPasswordFailed: (error) => showRiffSnack(
            context,
            error.message ?? S.of(context).somethingWentWrong,
          ),
        ),
        child: child,
      );
}

class PasswordUpdatedScreen extends StatelessWidget {
  const PasswordUpdatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      backgroundColor: RiffPalette.of(context).background,
      body: RiffColumn(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: RiffEmptyState(
                  art: RiffArt.guitar,
                  title: s.successTitle,
                  body: s.passwordUpdatedSuccessfully,
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 14.h),
                child: SizedBox(
                  width: double.infinity,
                  child: RiffButton(
                    label: s.proceedToLogin,
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil(Routes.login, (_) => false),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
