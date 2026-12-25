import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Log in and sign up: a big title, the form, and a line held at the bottom.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    required this.footer,
    this.appBar,
    this.showLogo = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final Widget footer;
  final PreferredSizeWidget? appBar;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: appBar,
      body: RiffColumn(
        child: SafeArea(
          // Not SliverFillRemaining: it asks the form for its intrinsic height,
          // which text fields overstate, and the footer landed below the screen.
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 14.h),
                        if (showLogo) ...[
                          const Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: RiffLogo(),
                          ),
                          SizedBox(height: 26.h),
                        ],
                        Text(
                          title,
                          style: RiffText.s34.copyWith(color: p.text),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          subtitle,
                          style: RiffText.s15.copyWith(color: p.muted),
                        ),
                        SizedBox(height: 28.h),
                        ...children,
                        SizedBox(height: 20.h),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: footer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RiffLogo extends StatelessWidget {
  const RiffLogo({super.key, this.dark});

  /// Dark lettering. Follows the theme when null.
  final bool? dark;

  @override
  Widget build(BuildContext context) => Image.asset(
    dark ?? Theme.of(context).brightness == Brightness.light
        ? 'assets/images/logo_dark.png'
        : 'assets/images/logo_light.png',
    width: 92.w,
    semanticLabel: 'Riff',
  );
}

/// A question, and the link that answers it.
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    this.question,
    required this.link,
    required this.onPressed,
  });

  final String? question;
  final String link;

  /// Null while the link can't be used.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (question != null)
          Text(question!, style: RiffText.s14.copyWith(color: p.muted)),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: p.accentText,
            disabledForegroundColor: p.muted,
            textStyle: RiffText.s14.strong,
            padding: EdgeInsets.symmetric(horizontal: 6.w),
          ),
          child: Text(link),
        ),
      ],
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final line = Expanded(child: Divider(color: p.line, height: 1));
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 18.h),
      child: Row(
        children: [
          line,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Text(
              S.of(context).orDivider,
              style: RiffText.s13.copyWith(color: p.muted),
            ),
          ),
          line,
        ],
      ),
    );
  }
}

/// "I have read and agree to the Privacy Policy", with a tick box.
class PolicyCheckbox extends StatelessWidget {
  const PolicyCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onOpenPolicy,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpenPolicy;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return Row(
      children: [
        Semantics(
          label: '${s.privacyPolicyConsentPrefix}${s.privacyPolicyLinkText}',
          child: Checkbox(
            value: value,
            onChanged: (value) => onChanged(value ?? false),
            activeColor: RiffPalette.accent,
            checkColor: RiffPalette.ink,
            side: BorderSide(color: p.muted, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7.r),
            ),
          ),
        ),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: () => onChanged(!value),
                child: Text(
                  s.privacyPolicyConsentPrefix,
                  style: RiffText.s14.copyWith(color: p.text),
                ),
              ),
              InkWell(
                onTap: onOpenPolicy,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Text(
                    s.privacyPolicyLinkText,
                    style: RiffText.s14.copyWith(color: p.accentText),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One step of a short setup: how far along it is, a title, then [sliver].
class SetupStep extends StatelessWidget {
  const SetupStep({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.sliver,
    required this.action,
    this.onSkip,
  });

  /// 1 or 2, of 2.
  final int step;
  final String title;
  final String subtitle;
  final Widget sliver;
  final Widget action;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return Scaffold(
      backgroundColor: p.background,
      body: RiffColumn(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                child: Row(
                  children: [
                    for (var i = 1; i <= 2; i++) ...[
                      if (i > 1) SizedBox(width: 6.w),
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: i <= step ? p.accentText : p.raised,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(start: 16.w, end: 8.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        step == 1 ? s.step1Of2 : s.step2Of2,
                        style: RiffText.s13.copyWith(color: p.muted),
                      ),
                    ),
                    if (onSkip != null)
                      TextButton(
                        onPressed: onSkip,
                        style: TextButton.styleFrom(
                          foregroundColor: p.text,
                          textStyle: RiffText.s14.strong,
                        ),
                        child: Text(s.skipBtn),
                      )
                    else
                      SizedBox(height: 48.h),
                  ],
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 18.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: RiffText.s34.copyWith(
                                color: p.text,
                                fontSize: 32,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              subtitle,
                              style: RiffText.s15.copyWith(color: p.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                    sliver,
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 14.h),
                child: action,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
