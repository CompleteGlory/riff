import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/login/UI/widgets/login_bloc_listener.dart';
import 'package:riff/features/auth/login/UI/widgets/login_form_fields.dart';
import 'package:riff/features/auth/login/UI/widgets/social_login.dart';
import 'package:riff/features/auth/login/logic/cubit/login_cubit.dart';
import 'package:riff/features/auth/login/logic/cubit/login_state.dart';
import 'package:riff/features/auth/widgets/auth_parts.dart';
import 'package:riff/generated/l10n.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, this.onLoginSuccess});

  /// Forwarded to [LoginBlocListener] — see its doc for why this seam exists.
  final Future<void> Function()? onLoginSuccess;

  void _submit(BuildContext context) {
    final cubit = context.read<LoginCubit>();
    if (cubit.formKey.currentState!.validate()) cubit.emitLoginStates();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return LoginBlocListener(
      onLoginSuccess: onLoginSuccess,
      child: BlocBuilder<LoginCubit, LoginState>(
        builder: (context, state) {
          final busy = state is Loading;
          return AbsorbPointer(
            absorbing: busy,
            child: AuthPage(
              showLogo: true,
              title: s.loginTitle,
              subtitle: s.itsGreatToSeeYouAgain,
              footer: AuthLink(
                question: s.dontHaveAnAccount,
                link: s.joinBtn,
                onPressed: () => Navigator.pushNamed(context, Routes.signup),
              ),
              children: [
                LoginFormFields(onSubmitted: () => _submit(context)),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AuthLink(
                    link: s.forgotYourPassword,
                    onPressed: () =>
                        Navigator.pushNamed(context, Routes.forgotPassword),
                  ),
                ),
                SizedBox(height: 8.h),
                RiffButton(
                  label: s.loginBtn,
                  loading: busy,
                  onPressed: () => _submit(context),
                ),
                const OrDivider(),
                const SocialLogin(),
              ],
            ),
          );
        },
      ),
    );
  }
}
