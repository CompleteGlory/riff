import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/services/session_manager.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/account_settings/logic/delete_account_cubit.dart';
import 'package:riff/generated/l10n.dart';

/// Permanent account deletion, reached from Account settings.
///
/// App Store guideline 5.1.1(v) requires this to exist inside the app for any
/// app that lets people create an account — a support email or a web page does
/// not satisfy it.
class DeleteAccountScreen extends StatefulWidget {
  /// The signed-in user's username, typed back as confirmation by accounts
  /// that have no password.
  final String username;

  /// The auth provider from `GET /users/me` — null for email/password
  /// accounts, `google` for accounts created through Google sign-in.
  final String? provider;

  const DeleteAccountScreen({super.key, required this.username, this.provider});

  /// Whether this account confirms with a password or by typing its username.
  /// Accounts created through an OAuth provider never had a password to check.
  bool get usesPassword => provider == null || provider!.isEmpty;

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _controller = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _problem(S s) {
    final text = _controller.text.trim();
    if (widget.usesPassword) {
      return text.isEmpty ? s.deleteAccountPasswordRequired : null;
    }
    // Checked here for a quick answer and again on the server, which is the
    // one that decides.
    return text.toLowerCase() == widget.username.trim().toLowerCase()
        ? null
        : s.deleteAccountUsernameMismatch;
  }

  Future<void> _submit() async {
    final s = S.of(context);
    setState(() => _submitted = true);
    if (_problem(s) != null) return;

    // Last chance to back out. Deliberately a second, explicit step: the form
    // alone is too easy to submit by reflex for something irreversible.
    final confirmed = await showRiffConfirm(
      context,
      title: s.deleteAccountConfirmTitle,
      body: s.deleteAccountConfirmBody,
      cancelLabel: s.deleteAccountCancel,
      confirmLabel: s.deleteAccountConfirmAction,
    );
    if (!confirmed || !mounted) return;

    final value = _controller.text.trim();
    await context.read<DeleteAccountCubit>().deleteAccount(
      password: widget.usesPassword ? value : null,
      confirmUsername: widget.usesPassword ? null : value,
    );
  }

  Future<void> _onDeleted() async {
    final s = S.of(context);
    showRiffSnack(context, s.deleteAccountSuccess, icon: RiffIcons.check);
    // The same teardown as a manual sign-out: clears stored credentials, runs
    // the hooks that reset the app-lifetime singletons and wipe the per-user
    // offline cache, and lands on login with an empty stack. Leaving any of
    // that behind would show the next person the deleted account's cached feed.
    await SessionManager.instance.endSession();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    return BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listener: (context, state) {
        if (state.status == DeleteAccountStatus.success) {
          _onDeleted();
        } else if (state.status == DeleteAccountStatus.failure &&
            !state.wrongCredential) {
          showRiffSnack(context, s.deleteAccountFailed);
        }
      },
      builder: (context, state) {
        final busy = state.status == DeleteAccountStatus.loading;
        final rejected = state.wrongCredential
            ? (widget.usesPassword
                  ? s.deleteAccountWrongPassword
                  : s.deleteAccountUsernameMismatch)
            : null;
        return AbsorbPointer(
          absorbing: busy,
          child: RiffFormPage(
            title: s.deleteAccountTitle,
            action: RiffButton(
              label: s.deleteAccountButton,
              kind: RiffButtonKind.danger,
              loading: busy,
              onPressed: _submit,
            ),
            children: [
              Text(
                s.deleteAccountHeadline,
                style: RiffText.s24.copyWith(color: p.text),
              ),
              SizedBox(height: 8.h),
              Text(
                s.deleteAccountWarning,
                style: RiffText.s15.copyWith(color: p.muted),
              ),
              SizedBox(height: 18.h),
              Text(
                s.deleteAccountRemovedIntro,
                style: RiffText.s15.copyWith(color: p.text),
              ),
              SizedBox(height: 10.h),
              for (final item in [
                s.deleteAccountRemovedProfile,
                s.deleteAccountRemovedContent,
                s.deleteAccountRemovedMessages,
                s.deleteAccountRemovedSocial,
              ])
                Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RiffIcon(RiffIcons.close, size: 18.r, color: p.error),
                      SizedBox(width: 11.w),
                      Expanded(
                        child: Text(
                          item,
                          style: RiffText.s14.copyWith(color: p.text),
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: 14.h),
              RiffField(
                label: widget.usesPassword
                    ? s.deleteAccountPasswordLabel
                    : s.deleteAccountUsernameLabel(widget.username),
                controller: _controller,
                password: widget.usesPassword,
                latin: true,
                action: TextInputAction.done,
                error: (_submitted ? _problem(s) : null) ?? rejected,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        );
      },
    );
  }
}
