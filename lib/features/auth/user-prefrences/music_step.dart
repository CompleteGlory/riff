import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/auth/widgets/auth_parts.dart';
import 'package:riff/features/home/profile/UI/widgets/music_tags.dart';
import 'package:riff/generated/l10n.dart';

/// Picking instruments, or genres, before signing up.
class MusicStep extends StatefulWidget {
  const MusicStep({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.options,
    required this.onDone,
  });

  final int step;
  final String title;
  final String subtitle;
  final List<String> options;

  /// What was picked, in the order shown. Empty when skipped.
  final ValueChanged<List<String>> onDone;

  @override
  State<MusicStep> createState() => _MusicStepState();
}

class _MusicStepState extends State<MusicStep> {
  final _picked = <String>{};

  @override
  Widget build(BuildContext context) => SetupStep(
    step: widget.step,
    title: widget.title,
    subtitle: widget.subtitle,
    onSkip: () => widget.onDone([]),
    action: RiffButton(
      label: S.of(context).continueBtn,
      onPressed: _picked.isEmpty
          ? null
          : () =>
                widget.onDone(widget.options.where(_picked.contains).toList()),
    ),
    sliver: SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
      sliver: SliverGrid.extent(
        maxCrossAxisExtent: 130.w,
        crossAxisSpacing: 8.w,
        mainAxisSpacing: 8.h,
        children: [
          for (final option in widget.options)
            _Option(
              option,
              selected: _picked.contains(option),
              onTap: () => setState(() {
                if (!_picked.remove(option)) _picked.add(option);
              }),
            ),
        ],
      ),
    ),
  );
}

class _Option extends StatelessWidget {
  const _Option(this.name, {required this.selected, required this.onTap});

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final (asset, color) = musicArt[name]!;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? color : p.surface,
        borderRadius: BorderRadius.circular(18.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          // The circle gives way to the whole tile.
                          child: Container(
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                            padding: EdgeInsets.all(selected ? 0 : 11.r),
                            child: Image.asset(
                              'assets/images/$asset.png',
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          name,
                          style: RiffText.s14.copyWith(
                            color: selected ? RiffPalette.ink : p.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (selected)
                PositionedDirectional(
                  top: 8.r,
                  end: 8.r,
                  child: Container(
                    width: 22.r,
                    height: 22.r,
                    decoration: const BoxDecoration(
                      color: RiffPalette.ink,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: RiffIcon(
                        RiffIcons.check,
                        size: 14.r,
                        color: RiffPalette.lime,
                      ),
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
