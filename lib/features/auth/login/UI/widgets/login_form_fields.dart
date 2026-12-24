import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/widgets/tff.dart';
import 'package:riff/features/auth/login/logic/cubit/login_cubit.dart';
import 'package:riff/generated/l10n.dart';

class LoginFormFields extends StatelessWidget {
  const LoginFormFields({super.key, this.onSubmitted});

  /// The keyboard's own "done" on the last field.
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final loginCubit = context.read<LoginCubit>();

    return Form(
      key: loginCubit.formKey,
      child: AutofillGroup(
        child: Column(
          children: [
            RiffFormField(
              label: s.emailOrUsername,
              hint: s.enterEmailOrUsername,
              controller: loginCubit.mailController,
              latin: true,
              keyboardType: TextInputType.emailAddress,
              autofill: const [AutofillHints.username],
              validator: (value) =>
                  value.trim().isEmpty ? s.thisFieldIsRequired : null,
            ),
            SizedBox(height: 18.h),
            RiffFormField(
              label: s.passwordLabel,
              hint: s.enterYourPassword,
              controller: loginCubit.passwordController,
              password: true,
              action: TextInputAction.done,
              autofill: const [AutofillHints.password],
              validator: (value) => value.isEmpty ? s.passwordIsRequired : null,
              onSubmitted: (_) => onSubmitted?.call(),
            ),
          ],
        ),
      ),
    );
  }
}
