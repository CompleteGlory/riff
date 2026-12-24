import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/generated/l10n.dart';

/// Stands in for the quoted post inside a share whose original has been
/// deleted.
///
/// Deliberately quiet: the share itself is still the user's post and stays the
/// focus, so this is one line saying what happened plus a smaller line about
/// why it might have.
class UnavailablePostCard extends StatelessWidget {
  const UnavailablePostCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        children: [
          RiffIcon(RiffIcons.eyeOff, size: 24.r, color: p.muted),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.postUnavailableTitle,
                  style: RiffText.s14.copyWith(color: p.text),
                ),
                SizedBox(height: 3.h),
                Text(
                  s.postUnavailableReason,
                  style: RiffText.s13.copyWith(color: p.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
