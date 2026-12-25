import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/themes/app_theme.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_record.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/widgets/auth_parts.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    const p = RiffPalette.dark;
    final wide = MediaQuery.sizeOf(context).width >= kRiffWide;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Dark clock and battery: the top of the screen is always orange.
      value: SystemUiOverlayStyle.dark,
      // This page is dark in both themes, so what is on it has to be too.
      child: Theme(
        data: darkTheme(),
        child: Scaffold(
          backgroundColor: p.background,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ColoredBox(
                  color: RiffPalette.accent,
                  child: Stack(
                    children: [
                      PositionedDirectional(
                        top: 128.h,
                        start: -70.w,
                        child: SizedBox.square(
                          dimension: 430.r,
                          child: const RiffRecord(art: RiffArt.headphones),
                        ),
                      ),
                      Positioned.fill(
                        top: 70.h,
                        child: Image.asset(
                          'assets/images/bassist.png',
                          // Filling a wide screen would crop him at the
                          // glasses.
                          fit: wide ? BoxFit.contain : BoxFit.cover,
                          alignment: wide
                              ? Alignment.bottomCenter
                              : Alignment.topCenter,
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
                  child: RiffColumn(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16.w, 26.h, 16.w, 14.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            s.defineYourself,
                            style: RiffText.s34.copyWith(
                              color: p.text,
                              fontSize: 40,
                              letterSpacing: -.8,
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
                            onPressed: () => Navigator.pushNamed(
                              context,
                              Routes.instruments,
                            ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
