import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Full Privacy Policy screen.
/// Opened from the signup flow (TermsAndConditionsText) and from the app drawer.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: RiffPalette.of(context).background,
    appBar: RiffAppBar(title: S.of(context).privacyPolicyScreenTitle),
    body: RiffColumn(child: const PrivacyPolicyBody()),
  );
}

/// Scrollable policy content — shared by [PrivacyPolicyScreen] and
/// [PrivacyPolicyGateScreen].
class PrivacyPolicyBody extends StatelessWidget {
  const PrivacyPolicyBody({super.key});

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 32.h),
      children: [
        Text(
          s.privacyPolicyHeaderTitle,
          style: RiffText.s24.copyWith(color: p.text),
        ),
        SizedBox(height: 8.h),
        Text(
          s.privacyPolicyHeaderSubtitle,
          style: RiffText.s15.copyWith(color: p.muted),
        ),
        for (final (title, body) in [
          (s.ppSection1Title, s.ppSection1Body),
          (s.ppSection2Title, s.ppSection2Body),
          (s.ppSection3Title, s.ppSection3Body),
          (s.ppSection4Title, s.ppSection4Body),
          (s.ppSection5Title, s.ppSection5Body),
          (s.ppSection6Title, s.ppSection6Body),
          (s.ppSection7Title, s.ppSection7Body),
          (s.ppSection8Title, s.ppSection8Body),
          (s.ppSection9Title, s.ppSection9Body),
          (s.ppSection10Title, s.ppSection10Body),
          (s.ppSection11Title, s.ppSection11Body),
        ]) ...[
          SizedBox(height: 22.h),
          Semantics(
            header: true,
            child: Text(title, style: RiffText.s18.copyWith(color: p.text)),
          ),
          SizedBox(height: 6.h),
          Text(body, style: RiffText.s15.copyWith(color: p.muted, height: 1.5)),
        ],
      ],
    );
  }
}
