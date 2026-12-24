import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/generated/l10n.dart';

/// The five tabs. The middle one starts a post, so it is the lime action.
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
      decoration: BoxDecoration(
        color: p.background,
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60.h,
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
                      child: Container(
                        width: 48.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          color: RiffPalette.lime,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        alignment: Alignment.center,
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
              tab(3, RiffIcons.reels, s.reelsTitle),
              tab(4, RiffIcons.profile, s.tabProfile),
            ],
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
    child: InkResponse(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: RiffIcon(
              icon,
              size: 25.r,
              color: active ? palette.text : palette.muted,
            ),
          ),
          if (active)
            Align(
              alignment: const Alignment(0, .8),
              child: Container(
                width: 16.w,
                height: 3.h,
                decoration: BoxDecoration(
                  color: palette.accentText,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
