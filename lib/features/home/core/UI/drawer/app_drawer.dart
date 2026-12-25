import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/services/session_manager.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/block/UI/blocked_users_screen.dart';
import 'package:riff/features/home/block/data/repos/block_repo.dart';
import 'package:riff/features/home/block/logic/cubit/block_cubit.dart';
import 'package:riff/features/home/core/UI/bug_report/bug_report_screen.dart';
import 'package:riff/features/home/core/UI/feature_request/feature_request_screen.dart';
import 'package:riff/features/home/core/data/repos/feedback_repo.dart';
import 'package:riff/features/home/core/logic/bug_report/bug_report_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_state.dart';
import 'package:riff/features/home/core/logic/feature_request/feature_request_cubit.dart';
import 'package:riff/features/home/profile_settings/UI/profile_settings_screen.dart'
    show ProfileSettingsArgs;
import 'package:riff/features/home/settings/UI/settings_screen.dart';
import 'package:riff/generated/l10n.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  /// Closes the drawer first, so going back lands on the tab and not on it.
  void _open(BuildContext context, WidgetBuilder screen) {
    final navigator = Navigator.of(context)..pop();
    navigator.push(MaterialPageRoute(builder: screen));
  }

  void _openNamed(BuildContext context, String route, [Object? arguments]) {
    final navigator = Navigator.of(context)..pop();
    navigator.pushNamed(route, arguments: arguments);
  }

  Future<void> _logOut(BuildContext context) async {
    final s = S.of(context);
    final confirmed = await showRiffConfirm(
      context,
      title: s.logOutTitle,
      body: s.logOutBody,
      cancelLabel: s.cancelBtn,
      confirmLabel: s.logOut,
    );
    if (!confirmed) return;
    // One code path for every sign-out (manual here, forced on an expired
    // refresh token): clears the stored credentials, runs the teardown
    // hooks that reset the app-lifetime singletons, and lands on login with
    // an empty stack. Theme and locale preferences are deliberately kept.
    await SessionManager.instance.endSession();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);

    final safe = MediaQuery.paddingOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Drawer(
      backgroundColor: p.background,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      // The menu only meets the edge it slides in from. An iPhone Duo keeps its
      // camera on the right, which the menu reaches in Arabic alone.
      width: 320.w + (rtl ? safe.right : safe.left),
      child: SafeArea(
        left: !rtl,
        right: rtl,
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, _) {
            final home = context.read<HomeCubit>();
            final profile = home.profile;
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    children: [
                      if (profile != null)
                        RiffPersonRow(
                          seed: profile.id,
                          name: profile.fullName,
                          subtitle: '@${profile.username}',
                          imageUrl: profile.profileImageUrl,
                        ),
                      RiffTile(
                        icon: RiffIcons.profile,
                        title: s.profileSettingsDrawer,
                        subtitle: s.editYourProfile,
                        // Not loaded yet: nothing to edit.
                        onTap: profile == null
                            ? null
                            : () => _openNamed(
                                context,
                                Routes.profileSettings,
                                ProfileSettingsArgs(
                                  profile: profile,
                                  homeCubit: home,
                                ),
                              ),
                      ),
                      RiffTile(
                        icon: RiffIcons.gear,
                        title: s.settingsDrawer,
                        subtitle: s.privacyAppearance,
                        onTap: () =>
                            _open(context, (_) => const SettingsScreen()),
                      ),
                      RiffTile(
                        icon: RiffIcons.key,
                        title: s.accountSettingsDrawer,
                        subtitle: s.accountSettingsSub,
                        onTap: () =>
                            _openNamed(context, Routes.accountSettings),
                      ),
                      RiffTile(
                        icon: RiffIcons.bug,
                        title: s.reportABugDrawer,
                        subtitle: s.helpUsFixIssues,
                        onTap: () => _open(
                          context,
                          (_) => BlocProvider(
                            create: (_) =>
                                BugReportCubit(getIt<FeedbackRepo>()),
                            child: const BugReportScreen(),
                          ),
                        ),
                      ),
                      RiffTile(
                        icon: RiffIcons.bulb,
                        title: s.requestAFeatureDrawer,
                        subtitle: s.shareYourIdeas,
                        onTap: () => _open(
                          context,
                          (_) => BlocProvider(
                            create: (_) =>
                                FeatureRequestCubit(getIt<FeedbackRepo>()),
                            child: const FeatureRequestScreen(),
                          ),
                        ),
                      ),
                      RiffTile(
                        icon: RiffIcons.block,
                        title: s.blockedUsersDrawer,
                        subtitle: s.manageBlockedUsers,
                        onTap: () => _open(
                          context,
                          (_) => BlocProvider(
                            create: (_) => BlockCubit(getIt<BlockRepo>()),
                            child: const BlockedUsersScreen(),
                          ),
                        ),
                      ),
                      RiffTile(
                        icon: RiffIcons.shield,
                        title: s.privacyPolicyDrawer,
                        subtitle: s.howWeHandleData,
                        onTap: () => _openNamed(context, Routes.privacyPolicy),
                      ),
                      RiffTile(
                        icon: RiffIcons.info,
                        title: s.aboutUsDrawer,
                        subtitle: s.aboutUsDrawerSubtitle,
                        onTap: () => _openNamed(context, Routes.aboutUs),
                      ),
                    ],
                  ),
                ),
                RiffSheetOption(
                  icon: RiffIcons.logout,
                  label: s.logOut,
                  destructive: true,
                  onTap: () => _logOut(context),
                ),
                SizedBox(height: 8.h),
              ],
            );
          },
        ),
      ),
    );
  }
}
