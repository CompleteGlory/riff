import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/account_settings/logic/privacy_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  /// The delete screen needs the username to confirm against and the provider
  /// to know whether this account has a password at all, both of which the
  /// signed-in profile already carries.
  void _openDeleteAccount(BuildContext context) {
    final profile = getIt<HomeCubit>().profile;
    Navigator.pushNamed(
      context,
      Routes.deleteAccount,
      arguments: {
        'username': profile?.username ?? '',
        'provider': profile?.provider,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: RiffAppBar(title: s.accountSettingsTitle),
      body: RiffColumn(
        child: ListView(
          padding: EdgeInsets.only(bottom: 24.h),
          children: [
            RiffSectionLabel(s.privacySection),
            BlocConsumer<PrivacyCubit, PrivacyState>(
              listener: (context, state) {
                if (state.status == PrivacyStatus.saveFailed) {
                  showRiffSnack(context, s.failedToUpdatePrivacy);
                }
              },
              builder: (context, state) {
                final cubit = context.read<PrivacyCubit>();
                final busy =
                    state.status == PrivacyStatus.loading ||
                    state.status == PrivacyStatus.saving;
                final failed = state.status == PrivacyStatus.loadFailed;
                return RiffTile(
                  icon: RiffIcons.lock,
                  title: s.privateAccount,
                  subtitle: switch (state.status) {
                    PrivacyStatus.loading => null,
                    PrivacyStatus.loadFailed => s.privacyLoadFailed,
                    _ when state.isPrivate => s.onlyApprovedFollowers,
                    _ => s.anyoneCanFollow,
                  },
                  trailing: busy
                      ? RiffSpinner(size: 24, color: p.accentText)
                      : failed
                      ? RiffIcon(RiffIcons.retry, size: 20.r, color: p.muted)
                      : RiffSwitch(
                          value: state.isPrivate,
                          onChanged: (_) => cubit.toggle(),
                        ),
                  onTap: busy
                      ? null
                      : failed
                      ? cubit.load
                      : cubit.toggle,
                );
              },
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: Text(
                s.privateAccountDisclaimer,
                style: RiffText.s13.copyWith(color: p.muted),
              ),
            ),
            RiffSectionLabel(s.changePasswordTitle),
            RiffTile(
              icon: RiffIcons.key,
              title: s.changePasswordTile,
              subtitle: s.changePasswordSub,
              onTap: () => Navigator.pushNamed(context, Routes.changePassword),
            ),
            // App Store guideline 5.1.1(v): an app that lets people create an
            // account must let them delete it from inside the app.
            RiffSectionLabel(s.deleteAccountTitle),
            RiffTile(
              icon: RiffIcons.trash,
              title: s.deleteAccountMenuItem,
              subtitle: s.deleteAccountWarning,
              destructive: true,
              onTap: () => _openDeleteAccount(context),
            ),
          ],
        ),
      ),
    );
  }
}
