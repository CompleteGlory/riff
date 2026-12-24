// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/user-prefrences/genres_screen.dart'
    show genres, instruments;
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/profile/UI/profile_screen.dart';
import 'package:riff/features/home/profile/UI/widgets/music_tags.dart';
import 'package:riff/features/home/profile_settings/logic/profile_settings_cubit.dart';
import 'package:riff/generated/l10n.dart';

/// Arguments for [Routes.profileSettings].
///
/// [homeCubit] is the one the caller is already using, not a fresh instance:
/// the screen calls `refreshProfile()` on it after saving so the change shows
/// up in the profile tab straight away. Handing it a new cubit would navigate
/// and save perfectly well, and silently leave the home shell showing stale
/// data.
class ProfileSettingsArgs {
  final UserProfile profile;
  final HomeCubit homeCubit;

  /// Open scrolled down to the genres and instruments pickers.
  ///
  /// Set by the "Complete your profile" notification, whose entire subject is
  /// those two fields — landing at the top of the form and asking the user to
  /// go hunting for them would be a worse answer to the nudge they just tapped.
  final bool scrollToPreferences;

  const ProfileSettingsArgs({
    required this.profile,
    required this.homeCubit,
    this.scrollToPreferences = false,
  });
}

class ProfileSettingsScreen extends StatefulWidget {
  final UserProfile profile;

  /// See [ProfileSettingsArgs.scrollToPreferences].
  final bool scrollToPreferences;

  const ProfileSettingsScreen({
    super.key,
    required this.profile,
    this.scrollToPreferences = false,
  });

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late final TextEditingController _fullNameCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _emailCtrl;
  bool _submitted = false;

  /// Anchor for [widget.scrollToPreferences] — the start of the genres section.
  final _preferencesKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _fullNameCtrl = TextEditingController(text: widget.profile.fullName);
    _usernameCtrl = TextEditingController(text: widget.profile.username);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    context.read<ProfileSettingsCubit>().init(widget.profile);

    if (widget.scrollToPreferences) {
      // The anchor doesn't exist until the first build has laid the form out.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToPreferences();
      });
    }
  }

  /// Animates rather than jumps: arriving mid-form with no idea how you got
  /// there is disorienting, and the scroll doubles as the explanation.
  void _scrollToPreferences() {
    final anchor = _preferencesKey.currentContext;
    if (!mounted || anchor == null) return;
    Scrollable.ensureVisible(
      anchor,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  String? _nameError(S s) =>
      _fullNameCtrl.text.trim().isEmpty ? s.fullNameRequired : null;

  String? _usernameError(S s, UsernameStatus status) =>
      _usernameCtrl.text.trim().isEmpty
      ? s.usernameRequired
      : status == UsernameStatus.taken
      ? s.usernameTaken
      : null;

  String? _emailError(S s) {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) return s.emailRequired;
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)
        ? null
        : s.emailInvalid;
  }

  void _save(UsernameStatus status) {
    final s = S.of(context);
    setState(() => _submitted = true);
    if (_nameError(s) != null ||
        _usernameError(s, status) != null ||
        _emailError(s) != null) {
      return;
    }
    context.read<ProfileSettingsCubit>().save();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    final isGoogle = widget.profile.provider == 'google';

    return BlocConsumer<ProfileSettingsCubit, ProfileSettingsState>(
      listenWhen: (p, c) => p.saveSuccess != c.saveSuccess,
      listener: (context, state) {
        if (state.saveSuccess == true) {
          // Refresh the profile in HomeCubit so changes appear immediately
          // without restarting the app.
          try {
            context.read<HomeCubit>().refreshProfile();
          } catch (_) {
            // HomeCubit may not be in tree if navigated from outside home
          }
          showRiffSnack(context, s.profileSavedSuccess, icon: RiffIcons.check);
          Navigator.pop(context, true);
        } else if (state.saveSuccess == false) {
          showRiffSnack(context, state.errorMessage ?? s.profileSavedFailure);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProfileSettingsCubit>();
        final username = state.usernameStatus;
        return RiffFormPage(
          title: s.profileSettingsTitle,
          action: RiffButton(
            label: s.saveProfileBtn,
            loading: state.isSaving,
            onPressed:
                username == UsernameStatus.checking ||
                    username == UsernameStatus.taken
                ? null
                : () => _save(username),
          ),
          children: [
            RiffField(
              label: s.fullName,
              hint: s.fullNameExample,
              controller: _fullNameCtrl,
              capitalization: TextCapitalization.words,
              action: TextInputAction.next,
              error: _submitted ? _nameError(s) : null,
              onChanged: cubit.onFullNameChanged,
            ),
            SizedBox(height: 18.h),
            RiffField(
              label: s.usernameLabel,
              hint: s.usernameHint,
              controller: _usernameCtrl,
              latin: true,
              action: TextInputAction.next,
              error: _submitted || username == UsernameStatus.taken
                  ? _usernameError(s, username)
                  : null,
              note: switch (username) {
                UsernameStatus.checking => s.usernameChecking,
                UsernameStatus.available => s.usernameAvailable,
                UsernameStatus.unchanged => s.usernameUnchanged,
                _ => null,
              },
              success: username == UsernameStatus.available,
              suffix: username == UsernameStatus.checking
                  ? RiffSpinner(size: 20, color: p.accentText)
                  : null,
              onChanged: cubit.onUsernameChanged,
            ),
            SizedBox(height: 18.h),
            RiffField(
              label: s.emailSettingsLabel,
              hint: s.emailSettingsHint,
              controller: _emailCtrl,
              latin: true,
              keyboardType: TextInputType.emailAddress,
              action: TextInputAction.done,
              enabled: !isGoogle,
              suffix: isGoogle
                  ? RiffIcon(RiffIcons.lock, size: 18.r, color: p.muted)
                  : null,
              error: _submitted ? _emailError(s) : null,
              note: isGoogle ? s.googleAccountEmailNote : null,
              onChanged: cubit.onEmailChanged,
            ),
            SizedBox(height: 22.h),
            _PickerTitle(
              s.genresSettingsLabel,
              s.genresSettingsSubtitle,
              key: _preferencesKey,
            ),
            MusicPicker(
              options: [for (final genre in genres) genre.name],
              selected: state.genres,
              onToggle: cubit.toggleGenre,
            ),
            SizedBox(height: 22.h),
            _PickerTitle(s.instrumentsLabel, s.instrumentsSubtitle),
            MusicPicker(
              options: [for (final instrument in instruments) instrument.name],
              selected: state.instruments,
              onToggle: cubit.toggleInstrument,
            ),
          ],
        );
      },
    );
  }
}

class _PickerTitle extends StatelessWidget {
  const _PickerTitle(this.title, this.subtitle, {super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: RiffText.s14.copyWith(color: p.text)),
          SizedBox(height: 2.h),
          Text(subtitle, style: RiffText.s13.copyWith(color: p.muted)),
        ],
      ),
    );
  }
}
