import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/forgot_password/UI/forgot_password_screen.dart';
import 'package:riff/features/auth/forgot_password/UI/widgets/email_not_recieved_text.dart';
import 'package:riff/features/auth/forgot_password/UI/widgets/enter_code_form_field.dart';
import 'package:riff/features/auth/forgot_password/UI/widgets/request_otp_bloc_listener.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_cubit.dart';
import 'package:riff/features/auth/forgot_password/logic/cubit/forgot_password_state.dart';
import 'package:riff/generated/l10n.dart';

class EnterCodeScreen extends StatefulWidget {
  final String? email;

  const EnterCodeScreen({super.key, this.email});

  @override
  State<EnterCodeScreen> createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends State<EnterCodeScreen> {
  @override
  void initState() {
    super.initState();
    // The email comes from the previous screen, whose cubit is not this one.
    final cubit = context.read<ForgotPasswordCubit>();
    if (widget.email?.isNotEmpty ?? false) {
      cubit.email = widget.email!;
      cubit.mailController.text = widget.email!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cubit = context.read<ForgotPasswordCubit>();
    return VerifyOTPBlocListener(
      child: BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
        builder: (context, state) => RiffFormPage(
          title: s.enterCodeTitle,
          action: RiffButton(
            label: s.continueBtn,
            loading: state is OtpVerificationLoading,
            onPressed: cubit.otp.length == EnterCodeFormField.length
                ? cubit.emitVerifyOtpState
                : null,
          ),
          children: [
            ResetIntro(s.enterCodeSubtitle),
            EnterCodeFormField(
              wrong: state is OtpVerificationFailed,
              onChanged: (code) => setState(() => cubit.otp = code),
            ),
            SizedBox(height: 14.h),
            const EmailNotRecievedText(),
          ],
        ),
      ),
    );
  }
}
