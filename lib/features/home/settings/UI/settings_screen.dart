import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/logic/cubit/theme_cubit.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/settings/logic/cubit/language_cubit.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    void toggleTheme() => context.read<ThemeCubit>().toggleTheme(dark);

    return Scaffold(
      backgroundColor: RiffPalette.of(context).background,
      appBar: RiffAppBar(title: s.appSettingsTitle),
      body: RiffColumn(
        child: ListView(
          padding: EdgeInsets.only(bottom: 24.h),
          children: [
            RiffSectionLabel(s.appearanceSection),
            RiffTile(
              icon: RiffIcons.moon,
              title: s.darkMode,
              subtitle: dark ? s.darkModeOn : s.darkModeOff,
              trailing: RiffSwitch(
                value: dark,
                onChanged: (_) => toggleTheme(),
              ),
              onTap: toggleTheme,
            ),
            RiffSectionLabel(s.languageSection),
            RiffTile(icon: RiffIcons.globe, title: s.appLanguage),
            // Under the title, not beside it: the names don't fit there with
            // large text.
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(54.w, 2.h, 16.w, 0),
              child: const _LanguageSwitch(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    // Each language is named in itself, so either reader can find theirs.
    return Wrap(
      spacing: 6.w,
      runSpacing: 6.h,
      children: [
        for (final (code, name) in const [('en', 'English'), ('ar', 'العربية')])
          RiffChip(
            label: name,
            selected: code == current,
            onTap: () => context.read<LanguageCubit>().setLocale(Locale(code)),
          ),
      ],
    );
  }
}
