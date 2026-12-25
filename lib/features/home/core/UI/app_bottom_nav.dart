import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// The five tabs. The middle one starts a post, so it is the accent action.
class AppBottomNav extends StatelessWidget {
  final HomeCubit cubit;
  const AppBottomNav({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    // Reels are always on black, whatever the theme.
    final p = cubit.currentIndex == 3
        ? RiffPalette.dark
        : RiffPalette.of(context);
    final s = S.of(context);
    Widget tab(int index, RiffIcons icon, String label) => Expanded(
      child: _Tab(
        icon: icon,
        label: label,
        palette: p,
        active: cubit.currentIndex == index,
        onTap: () => cubit.changeScreen(index),
      ),
    );

    return DecoratedBox(
      // The page fades out under the bar instead of being cut off by it.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.background.withValues(alpha: 0), p.background],
          stops: const [0, .75],
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: 12.h),
        child: RiffColumn(
          maxWidth: 480,
          child: Container(
            height: 64.h,
            margin: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 0),
            padding: EdgeInsets.all(7.r),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(32.h),
              border: Border.all(color: p.line),
            ),
            child: Row(
              children: [
                tab(0, RiffIcons.home, s.tabHome),
                tab(1, RiffIcons.search, s.searchTitle),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: s.tabPost,
                    child: InkResponse(
                      onTap: () => cubit.changeScreen(2),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              color: RiffPalette.accent,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: RiffIcon(
                                RiffIcons.plus,
                                size: 24.r,
                                color: RiffPalette.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                tab(3, RiffIcons.reels, s.reelsTitle),
                tab(4, RiffIcons.profile, s.tabProfile),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.palette,
    required this.active,
    required this.onTap,
  });

  final RiffIcons icon;
  final String label;
  final RiffPalette palette;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: active,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutQuart,
          width: active ? 58.w : 44.w,
          height: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? palette.raised
                : palette.raised.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(26.h),
          ),
          child: RiffIcon(
            icon,
            size: 24.r,
            color: active ? palette.accentText : palette.muted,
          ),
        ),
      ),
    ),
  );
}
