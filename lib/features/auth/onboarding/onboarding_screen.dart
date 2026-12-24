import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/widgets/auth_parts.dart';
import 'package:riff/generated/l10n.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    const p = RiffPalette.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Dark clock and battery: the top of the screen is always coral.
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: p.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ColoredBox(
                color: RiffArt.guitar.color,
                child: Stack(
                  children: [
                    Positioned.fill(
                      top: 70.h,
                      child: Image.asset(
                        'assets/images/bassist.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        excludeFromSemantics: true,
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 0),
                        child: const RiffLogo(dark: true),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ConstrainedBox(
              // Scrolls rather than pushing the picture out with large text.
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .7,
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 26.h, 16.w, 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.defineYourself,
                        style: RiffText.s24.copyWith(
                          color: p.text,
                          fontSize: 34,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        s.shareYourSound,
                        style: RiffText.s15.copyWith(color: p.muted),
                      ),
                      SizedBox(height: 24.h),
                      RiffButton(
                        label: s.getStarted,
                        onPressed: () =>
                            Navigator.pushNamed(context, Routes.instruments),
                      ),
                      // Someone who already has an account shouldn't have to go
                      // through choosing instruments and genres to reach it.
                      AuthLink(
                        question: s.alreadyHaveAnAccount,
                        link: s.loginLink,
                        onPressed: () =>
                            Navigator.pushNamed(context, Routes.login),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
