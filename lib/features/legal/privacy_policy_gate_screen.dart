import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/widgets/auth_parts.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Shown on first launch (or after an app reinstall) before the user can
/// proceed.  Accepts [startAtHome] so it knows where to navigate after
/// the user accepts.
class PrivacyPolicyGateScreen extends StatefulWidget {
  final bool startAtHome;
  const PrivacyPolicyGateScreen({super.key, required this.startAtHome});

  @override
  State<PrivacyPolicyGateScreen> createState() =>
      _PrivacyPolicyGateScreenState();
}

class _PrivacyPolicyGateScreenState extends State<PrivacyPolicyGateScreen> {
  bool _agreed = false;
  bool _accepting = false;

  void _readPolicy() => Navigator.pushNamed(context, Routes.privacyPolicy);

  Future<void> _accept() async {
    setState(() => _accepting = true);
    await SharedPrefHelper.setData(SharedPrefKeys.privacyPolicyAccepted, true);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      widget.startAtHome ? Routes.home : Routes.onBoarding,
      (_) => false,
    );
  }

  Future<void> _decline() async {
    // Tell the user why we need acceptance and give them a chance to reconsider.
    final s = S.of(context);
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      // iOS does not let an app close itself.
      showRiffSnack(context, s.gateDeclinedBody);
      return;
    }
    final close = await showRiffConfirm(
      context,
      title: s.gateDeclinedTitle,
      body: s.gateDeclinedBody,
      cancelLabel: s.gateGoBack,
      confirmLabel: s.gateCloseApp,
    );
    if (close) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return Scaffold(
      backgroundColor: p.background,
      body: RiffColumn(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          width: 56.r,
                          height: 56.r,
                          decoration: BoxDecoration(
                            color: p.surface,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: RiffIcon(
                              RiffIcons.shield,
                              size: 26.r,
                              color: p.text,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        s.gateTitle,
                        style: RiffText.s24.copyWith(
                          color: p.text,
                          fontSize: 34,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        s.gateBody,
                        style: RiffText.s15.copyWith(color: p.muted),
                      ),
                      SizedBox(height: 20.h),
                      Material(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(14.r),
                        clipBehavior: Clip.antiAlias,
                        child: RiffTile(
                          icon: RiffIcons.file,
                          title: s.gateRead,
                          onTap: _readPolicy,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      const Spacer(),
                      PolicyCheckbox(
                        value: _agreed,
                        onChanged: (value) => setState(() => _agreed = value),
                        onOpenPolicy: _readPolicy,
                      ),
                      SizedBox(height: 10.h),
                      RiffButton(
                        label: s.continueBtn,
                        loading: _accepting,
                        onPressed: _agreed ? _accept : null,
                      ),
                      AuthLink(
                        link: s.gateDecline,
                        onPressed: _accepting ? null : _decline,
                      ),
                    ],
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
