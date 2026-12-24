import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';

/// Says what was reported, above the thing itself.
class FlagBanner extends StatelessWidget {
  const FlagBanner({super.key, required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: RiffArt.drum.color,
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RiffIcon(RiffIcons.flag, size: 22.r, color: RiffPalette.ink),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: RiffText.s15.copyWith(color: RiffPalette.ink)),
              if (body?.isNotEmpty ?? false) ...[
                SizedBox(height: 2.h),
                Text(
                  body!,
                  style: RiffText.s13.copyWith(color: RiffPalette.ink),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
