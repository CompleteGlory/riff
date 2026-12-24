import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/forgot_password/UI/forgot_password_screen.dart';
import 'package:riff/features/auth/forgot_password/UI/widgets/reset_password_bloc_listener.dart';
import 'package:riff/features/auth/forgot_password/UI/widgets/reset_password_form_fields.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_cubit.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_state.dart';
import 'package:riff/generated/l10n.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  void _submit(BuildContext context) {
    final cubit = context.read<ForgotPasswordCubit>();
    if (cubit.resetFormKey.currentState!.validate()) {
      cubit.emitResetPasswordState();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ResetPasswordBlocListener(
      child: BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
        builder: (context, state) => RiffFormPage(
          title: s.resetPasswordTitle,
          action: RiffButton(
            label: s.resetPasswordBtn,
            loading: state is ResetPasswordLoading,
            onPressed: () => _submit(context),
          ),
          children: [
            ResetIntro(s.resetPasswordSubtitle),
            const ResetPasswordFormFields(),
          ],
        ),
      ),
    );
  }
}
