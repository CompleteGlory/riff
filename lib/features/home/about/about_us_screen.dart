import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/music_icon.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/generated/l10n.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class AboutUsScreen extends StatefulWidget {
  const AboutUsScreen({super.key});

  @override
  State<AboutUsScreen> createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _version = '${info.version} (${info.buildNumber})');
    } catch (_) {
      // The row stays without a number; nothing else depends on it.
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    Widget section(String title, String body) => Padding(
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: RiffText.s18.copyWith(color: p.text)),
          SizedBox(height: 6.h),
          Text(body, style: RiffText.s15.copyWith(color: p.muted, height: 1.5)),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: p.background,
      appBar: RiffAppBar(title: s.aboutUsTitle),
      body: RiffColumn(
        child: ListView(
          padding: EdgeInsets.only(bottom: 32.h),
          children: [
            Container(
              constraints: BoxConstraints(minHeight: 200.h),
              margin: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: RiffArt.headphones.color,
                borderRadius: BorderRadius.circular(28.r),
              ),
              padding: EdgeInsets.all(20.r),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      s.aboutUsTagline.replaceFirst('. ', '.\n'),
                      style: RiffText.s24.copyWith(
                        color: RiffPalette.ink,
                        fontSize: 30,
                        height: 1.05,
                      ),
                    ),
                  ),
                  MusicIcon(RiffArt.headphones.icon, size: 120.r),
                ],
              ),
            ),
            section(s.aboutUsTitle, s.aboutUsDescription),
            section(s.aboutUsMission, s.aboutUsMissionBody),
            section(s.aboutUsDeveloperTitle, s.aboutUsDeveloperBio),
            SizedBox(height: 14.h),
            RiffPersonRow(
              seed: s.aboutUsDeveloperName,
              name: s.aboutUsDeveloperName,
              subtitle: s.aboutUsDeveloperRole,
            ),
            RiffTile(
              icon: RiffIcons.chat,
              title: s.aboutUsContactLabel,
              subtitle: s.sendUsAnEmail,
              onTap: () =>
                  launchUrl(Uri.parse('mailto:${s.aboutUsContactEmail}')),
            ),
            RiffTile(
              icon: RiffIcons.info,
              title: s.aboutUsVersion,
              subtitle: _version.isEmpty ? null : _version,
            ),
            SizedBox(height: 20.h),
            Text(
              s.aboutUsMadeWith,
              textAlign: TextAlign.center,
              style: RiffText.s13.copyWith(color: p.muted),
            ),
          ],
        ),
      ),
    );
  }
}
