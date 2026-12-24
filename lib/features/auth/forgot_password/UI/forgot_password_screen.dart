import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/forgot_password/UI/widgets/forgot_password_form_field.dart';
import 'package:riff/features/auth/forgot_password/UI/widgets/forgot_password_bloc_listener.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_cubit.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_state.dart';
import 'package:riff/generated/l10n.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  void _submit(BuildContext context) {
    final cubit = context.read<ForgotPasswordCubit>();
    if (cubit.formKey.currentState!.validate()) {
      cubit.emitForgotPasswordStates();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ForgotPasswordBlocListener(
      child: BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
        builder: (context, state) => RiffFormPage(
          title: s.forgotPasswordTitle,
          action: RiffButton(
            label: s.sendCodeBtn,
            loading: state is Loading,
            onPressed: () => _submit(context),
          ),
          children: [
            ResetIntro(s.forgotPasswordSubtitle),
            const ForgotPasswordFormField(),
          ],
        ),
      ),
    );
  }
}

/// What this step of the reset asks for.
class ResetIntro extends StatelessWidget {
  const ResetIntro(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 24.h),
    child: Text(
      text,
      style: RiffText.s15.copyWith(color: RiffPalette.of(context).muted),
    ),
  );
}
