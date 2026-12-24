import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/helpers/app_regex.dart';
import 'package:riff/core/widgets/tff.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_cubit.dart';
import 'package:riff/generated/l10n.dart';

class ForgotPasswordFormField extends StatelessWidget {
  const ForgotPasswordFormField({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ForgotPasswordCubit>();
    final s = S.of(context);
    return Form(
      key: cubit.formKey,
      child: RiffFormField(
        label: s.emailLabel,
        hint: s.enterYourEmailAddress,
        controller: cubit.mailController,
        latin: true,
        keyboardType: TextInputType.emailAddress,
        action: TextInputAction.done,
        autofill: const [AutofillHints.email],
        validator: (value) =>
            AppRegex.isEmailValid(value) ? null : s.pleaseEnterValidEmail,
      ),
    );
  }
}
