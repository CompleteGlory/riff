import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/helpers/app_regex.dart';
import 'package:riff/core/widgets/password_meter.dart';
import 'package:riff/core/widgets/tff.dart';
import 'package:riff/features/auth/signup/logic/cubit/signup_cubit.dart';
import 'package:riff/generated/l10n.dart';

class SignUpFormFields extends StatelessWidget {
  const SignUpFormFields({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SignupCubit>();
    final s = S.of(context);
    final gap = SizedBox(height: 18.h);

    return Form(
      key: cubit.formKey,
      child: Column(
        children: [
          RiffFormField(
            label: s.fullName,
            hint: s.enterYourFullName,
            controller: cubit.fullNameController,
            capitalization: TextCapitalization.words,
            keyboardType: TextInputType.name,
            autofill: const [AutofillHints.name],
            validator: (v) => v.trim().isEmpty ? s.thisFieldIsRequired : null,
          ),
          gap,
          RiffFormField(
            label: s.userName,
            hint: s.enterYourUserName,
            controller: cubit.usernameController,
            latin: true,
            autofill: const [AutofillHints.newUsername],
            validator: (v) => v.isEmpty
                ? s.thisFieldIsRequired
                : RegExp(r'^[a-zA-Z0-9_.]+$').hasMatch(v)
                ? null
                : s.usernameEnglishOnly,
          ),
          gap,
          RiffFormField(
            label: s.emailLabel,
            hint: s.enterYourEmailAddress,
            controller: cubit.mailController,
            latin: true,
            keyboardType: TextInputType.emailAddress,
            autofill: const [AutofillHints.email],
            validator: (v) =>
                AppRegex.isEmailValid(v) ? null : s.pleaseEnterValidEmail,
          ),
          gap,
          RiffFormField(
            label: s.passwordLabel,
            hint: s.enterYourPassword,
            controller: cubit.passwordController,
            password: true,
            autofill: const [AutofillHints.newPassword],
            validator: (v) => v.isEmpty
                ? s.passwordIsRequired
                : PasswordRules(v).allMet
                ? null
                : s.passwordMinLength,
          ),
          SizedBox(height: 12.h),
          ValueListenableBuilder(
            valueListenable: cubit.passwordController,
            builder: (_, value, _) => PasswordMeter(value.text),
          ),
          SizedBox(height: 14.h),
          RiffFormField(
            label: s.confirmPassword,
            hint: s.enterConfirmPassword,
            controller: cubit.confirmPasswordController,
            password: true,
            action: TextInputAction.done,
            autofill: const [AutofillHints.newPassword],
            validator: (v) => v.isEmpty
                ? s.thisFieldIsRequired
                : v == cubit.passwordController.text
                ? null
                : s.passwordsDoNotMatch,
          ),
        ],
      ),
    );
  }
}
