import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/widgets/password_meter.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/account_settings/logic/change_password_cubit.dart';
import 'package:riff/generated/l10n.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  /// Problems are only pointed out once the form has been submitted.
  bool _submitted = false;
  bool _wrongPassword = false;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _oldError(S s) => _wrongPassword
      ? s.wrongCurrentPassword
      : _old.text.isEmpty
      ? s.thisFieldIsRequired
      : null;

  String? _newError(S s) => _new.text.isEmpty
      ? s.thisFieldIsRequired
      : PasswordRules(_new.text).allMet
      ? null
      : s.passwordMinLength;

  String? _confirmError(S s) => _confirm.text.isEmpty
      ? s.thisFieldIsRequired
      : _confirm.text == _new.text
      ? null
      : s.passwordsDoNotMatch;

  void _submit() {
    final s = S.of(context);
    setState(() => _submitted = true);
    if ([_oldError(s), _newError(s), _confirmError(s)].any((e) => e != null)) {
      return;
    }
    context.read<ChangePasswordCubit>().changePassword(
      oldPassword: _old.text,
      newPassword: _new.text,
    );
  }

  void _onState(BuildContext context, ChangePasswordState state) {
    final s = S.of(context);
    if (state.status == ChangePasswordStatus.success) {
      showRiffSnack(context, s.passwordChangedSuccess, icon: RiffIcons.check);
      Navigator.pop(context);
    } else if (state.status == ChangePasswordStatus.failure) {
      if (state.errorMessage?.toLowerCase().contains('incorrect') ?? false) {
        setState(() => _wrongPassword = true);
      } else {
        showRiffSnack(context, state.errorMessage ?? s.passwordChangedFailure);
      }
      context.read<ChangePasswordCubit>().reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
      listener: _onState,
      builder: (context, state) => RiffFormPage(
        title: s.changePasswordTitle,
        action: RiffButton(
          label: s.changePasswordBtn,
          loading: state.status == ChangePasswordStatus.loading,
          onPressed: _submit,
        ),
        children: [
          RiffField(
            label: s.currentPasswordLabel,
            hint: s.currentPasswordHint,
            controller: _old,
            password: true,
            action: TextInputAction.next,
            autofill: const [AutofillHints.password],
            error: _submitted ? _oldError(s) : null,
            onChanged: (_) => setState(() => _wrongPassword = false),
          ),
          SizedBox(height: 18.h),
          RiffField(
            label: s.newPasswordLabel,
            hint: s.newPasswordHint,
            controller: _new,
            password: true,
            action: TextInputAction.next,
            autofill: const [AutofillHints.newPassword],
            error: _submitted ? _newError(s) : null,
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 12.h),
          PasswordMeter(_new.text),
          SizedBox(height: 14.h),
          RiffField(
            label: s.confirmNewPasswordLabel,
            hint: s.confirmNewPasswordHint,
            controller: _confirm,
            password: true,
            action: TextInputAction.done,
            autofill: const [AutofillHints.newPassword],
            error: _submitted ? _confirmError(s) : null,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
    );
  }
}
