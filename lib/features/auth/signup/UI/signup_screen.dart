import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/login/UI/widgets/login_bloc_listener.dart';
import 'package:riff/features/auth/login/UI/widgets/social_login.dart';
import 'package:riff/features/auth/login/logic/cubit/login_cubit.dart';
import 'package:riff/features/auth/login/logic/cubit/login_state.dart' as login;
import 'package:riff/features/auth/signup/UI/widgets/signup_bloc_listener.dart';
import 'package:riff/features/auth/signup/UI/widgets/signup_form_fields.dart';
import 'package:riff/features/auth/signup/UI/widgets/terms_and_conditions_text.dart';
import 'package:riff/features/auth/signup/logic/cubit/signup_cubit.dart';
import 'package:riff/features/auth/signup/logic/cubit/signup_state.dart';
import 'package:riff/features/auth/widgets/auth_parts.dart';
import 'package:riff/generated/l10n.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key, this.onLoginSuccess});

  /// Forwarded to [LoginBlocListener] — see its doc for why this seam exists.
  final Future<void> Function()? onLoginSuccess;

  void _submit(BuildContext context) {
    final cubit = context.read<SignupCubit>();
    // The form first, so its problems are pointed out either way.
    final valid = cubit.formKey.currentState!.validate();
    if (!cubit.privacyAccepted) {
      showRiffSnack(context, S.of(context).privacyPolicyRequiredSnackbar);
      return;
    }
    if (valid) cubit.emitSignupStates();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final busy =
        context.watch<SignupCubit>().state is Loading ||
        context.watch<LoginCubit>().state is login.Loading;
    return SignupBlocListener(
      child: LoginBlocListener(
        isSignupFlow: true,
        onLoginSuccess: onLoginSuccess,
        child: AbsorbPointer(
          absorbing: busy,
          child: AuthPage(
            appBar: const RiffAppBar(titleWidget: SizedBox.shrink()),
            title: s.createAnAccount,
            subtitle: s.letsCreateYourAccount,
            footer: AuthLink(
              question: s.alreadyHaveAnAccount,
              link: s.loginLink,
              onPressed: () => Navigator.pushNamed(context, Routes.login),
            ),
            children: [
              const SignUpFormFields(),
              SizedBox(height: 12.h),
              const TermsAndConditionsText(),
              SizedBox(height: 12.h),
              RiffButton(
                label: s.createAnAccountBtn,
                loading: busy,
                onPressed: () => _submit(context),
              ),
              const OrDivider(),
              const SocialLogin(),
            ],
          ),
        ),
      ),
    );
  }
}
