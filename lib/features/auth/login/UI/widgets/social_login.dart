// ignore_for_file: duplicate_ignore, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/login/logic/cubit/login_cubit.dart';
import 'apple_sign_in_helper.dart';
import 'google_sign_in_helper.dart';
import 'package:riff/generated/l10n.dart';

class SocialLogin extends StatefulWidget {
  const SocialLogin({super.key, this.googleAuthService, this.appleAuthService});

  /// Injectable seam for the Google sign-in call — defaults to the real
  /// plugin-backed implementation; tests can supply a fake instead.
  final GoogleAuthService? googleAuthService;

  /// Same seam for Sign in with Apple.
  final AppleAuthService? appleAuthService;

  @override
  State<SocialLogin> createState() => _SocialLoginState();
}

class _SocialLoginState extends State<SocialLogin> {
  bool _isLoading = false;
  bool _appleLoading = false;

  /// Sign in with Apple exists on iOS only here, and the check is async, so
  /// the button is absent until it answers rather than flashing in and out.
  bool _appleAvailable = false;

  late final GoogleAuthService _authService;
  late final AppleAuthService _appleService;

  @override
  void initState() {
    super.initState();
    _authService = widget.googleAuthService ?? GoogleSignInAuthService();
    _appleService = widget.appleAuthService ?? SignInWithAppleService();
    _checkAppleAvailability();
  }

  Future<void> _checkAppleAvailability() async {
    final available = await _appleService.isAvailable();
    if (mounted) setState(() => _appleAvailable = available);
  }

  Future<void> _handleAppleSignIn(BuildContext context) async {
    if (_appleLoading || _isLoading) return;
    setState(() => _appleLoading = true);

    try {
      final result = await _appleService.signIn();
      if (result.isSuccess) {
        final credential = result.credential!;
        if (mounted) {
          context.read<LoginCubit>().loginWithApple(
            credential.identityToken,
            fullName: credential.fullName,
          );
        }
        return;
      }
      // Cancelling is deliberate and needs no message; a real failure does.
      if (mounted && result.status == AppleSignInStatus.failed) {
        final l10n = S.of(context);
        showRiffSnack(
          context,
          result.detail == null
              ? l10n.appleSignInFailed
              : l10n.signInFailedWithReason(result.detail!),
        );
      }
    } finally {
      if (mounted) setState(() => _appleLoading = false);
    }
  }

  Future<void> _handleGoogleSignIn(BuildContext context) async {
    if (_isLoading || _appleLoading) return;
    setState(() => _isLoading = true);

    try {
      final result = await _authService.signIn();
      if (result.isSuccess) {
        if (mounted) {
          context.read<LoginCubit>().loginWithGoogle(result.idToken!);
        }
        return;
      }
      if (mounted) _reportGoogleFailure(result);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Says what actually went wrong.
  ///
  /// These three used to collapse into one "cancelled or failed" message, so a
  /// configuration outage affecting every user looked exactly like a single
  /// person tapping Cancel — which is precisely how one went unnoticed.
  void _reportGoogleFailure(GoogleSignInResult result) {
    final l10n = S.of(context);
    final String message;
    switch (result.status) {
      case GoogleSignInStatus.success:
      case GoogleSignInStatus.cancelled:
        return; // Nothing to say.
      case GoogleSignInStatus.noIdToken:
        message = l10n.googleSignInNoToken;
      case GoogleSignInStatus.failed:
        message = result.detail == null
            ? l10n.googleSignInFailed
            : l10n.signInFailedWithReason(result.detail!);
    }

    showRiffSnack(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);

    final googleButton = _ProviderButton(
      mark: SvgPicture.string(_googleGSvg, width: 20.r, height: 20.r),
      label: s.continueWithGoogle,
      loading: _isLoading,
      background: p.raised,
      foreground: p.text,
      onTap: () => _handleGoogleSignIn(context),
    );

    // Sign in with Apple sits above Google: App Store guideline 4.8 requires
    // an equivalent privacy-preserving option, and Apple's Human Interface
    // Guidelines ask for it to be at least as prominent as the alternatives.
    if (!_appleAvailable) return googleButton;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ProviderButton(
          // Apple's guidelines allow black or white, so it flips by theme to
          // keep its contrast either way.
          mark: Icon(Icons.apple, color: p.background, size: 24.r),
          label: s.continueWithApple,
          loading: _appleLoading,
          background: p.text,
          foreground: p.background,
          onTap: () => _handleAppleSignIn(context),
        ),
        SizedBox(height: 10.h),
        googleButton,
      ],
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.mark,
    required this.label,
    required this.loading,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final Widget mark;
  final String label;
  final bool loading;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: background,
      borderRadius: BorderRadius.circular(25.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: loading ? null : onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: 50.r),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              loading ? RiffSpinner(size: 20, color: foreground) : mark,
              SizedBox(width: 10.w),
              Flexible(
                child: Text(
                  loading ? S.of(context).signingIn : label,
                  style: RiffText.label.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// Official Google "G" mark — four-color SVG
const String _googleGSvg = '''
<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
  <path d="M23.745 12.27c0-.79-.07-1.54-.19-2.27H12v4.51h6.59c-.29 1.48-1.14 2.73-2.44 3.57v2.97h3.96c2.31-2.13 3.64-5.28 3.64-8.78z" fill="#4285F4"/>
  <path d="M12 24c3.24 0 5.95-1.07 7.93-2.91l-3.96-2.97c-1.08.72-2.45 1.14-3.97 1.14-3.06 0-5.65-2.06-6.57-4.83H1.39v3.07C3.36 21.44 7.39 24 12 24z" fill="#34A853"/>
  <path d="M5.43 14.43A7.19 7.19 0 0 1 5 12c0-.84.15-1.66.43-2.43V6.5H1.39A11.97 11.97 0 0 0 0 12c0 1.93.46 3.76 1.39 5.5l4.04-3.07z" fill="#FBBC05"/>
  <path d="M12 4.75c1.73 0 3.29.6 4.51 1.77l3.38-3.38C17.94 1.19 15.23 0 12 0 7.39 0 3.36 2.56 1.39 6.5L5.43 9.57C6.35 6.8 8.94 4.75 12 4.75z" fill="#EA4335"/>
</svg>
''';
