import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/widgets/tff.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_cubit.dart';
import 'package:riff/generated/l10n.dart';

class ResetPasswordFormFields extends StatelessWidget {
  const ResetPasswordFormFields({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ForgotPasswordCubit>();
    final s = S.of(context);
    return Form(
      key: cubit.resetFormKey,
      child: Column(
        children: [
          RiffFormField(
            label: s.passwordLabel,
            hint: s.enterNewPassword,
            controller: cubit.newPasswordController,
            password: true,
            autofill: const [AutofillHints.newPassword],
            validator: (value) => value.isEmpty
                ? s.pleaseEnterPassword
                : value.length < 8
                ? s.passwordMinLength
                : null,
          ),
          SizedBox(height: 18.h),
          RiffFormField(
            label: s.confirmPassword,
            hint: s.confirmNewPassword,
            controller: cubit.confirmPasswordController,
            password: true,
            action: TextInputAction.done,
            autofill: const [AutofillHints.newPassword],
            validator: (value) => value.isEmpty
                ? s.pleaseConfirmPassword
                : value == cubit.newPasswordController.text
                ? null
                : s.passwordsDoNotMatch,
          ),
        ],
      ),
    );
  }
}
