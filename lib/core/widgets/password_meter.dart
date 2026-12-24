import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/generated/l10n.dart';

/// What a new password has to contain, for sign-up and changing it.
class PasswordRules {
  PasswordRules(String password)
    : hasLength = password.length >= 8,
      hasUpper = password.contains(RegExp('[A-Z]')),
      hasLower = password.contains(RegExp('[a-z]')),
      hasNumber = password.contains(RegExp('[0-9]')),
      hasSpecial = password.contains(
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;~/`]'),
      );

  final bool hasLength;
  final bool hasUpper;
  final bool hasLower;
  final bool hasNumber;
  final bool hasSpecial;

  int get score => [
    hasLength,
    hasUpper,
    hasLower,
    hasNumber,
    hasSpecial,
  ].where((met) => met).length;

  bool get allMet => score == 5;
}

/// How strong a new password is, and which rules it still misses.
class PasswordMeter extends StatelessWidget {
  const PasswordMeter(this.password, {super.key});

  final String password;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final rules = PasswordRules(password);
    final (label, color) = switch (rules.score) {
      <= 1 => (s.passwordStrengthWeak, RiffPalette.danger),
      2 => (s.passwordStrengthFair, const Color(0xFFFFCA28)),
      3 || 4 => (s.passwordStrengthGood, const Color(0xFFFFCA28)),
      _ => (s.passwordStrengthStrong, p.accentText),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (password.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Row(
              children: [
                for (var i = 0; i < 5; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsetsDirectional.only(end: 5.w),
                      decoration: BoxDecoration(
                        color: i < rules.score ? color : p.raised,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                SizedBox(width: 5.w),
                Text(label, style: RiffText.s12.copyWith(color: p.text)),
              ],
            ),
          ),
        for (final (met, rule) in [
          (rules.hasLength, s.passwordReqLength),
          (rules.hasUpper, s.passwordReqUppercase),
          (rules.hasLower, s.passwordReqLowercase),
          (rules.hasNumber, s.passwordReqNumber),
          (rules.hasSpecial, s.passwordReqSpecial),
        ])
          Semantics(
            checked: met,
            child: Padding(
              padding: EdgeInsets.only(bottom: 5.h),
              child: Row(
                children: [
                  RiffIcon(
                    met ? RiffIcons.check : RiffIcons.dot,
                    size: 14.r,
                    color: met ? p.accentText : p.muted,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      rule,
                      style: RiffText.s13.copyWith(
                        color: met ? p.text : p.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
