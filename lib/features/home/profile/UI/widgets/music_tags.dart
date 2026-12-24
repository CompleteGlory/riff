import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/music_icon.dart';
import 'package:riff/core/widgets/riff_icon.dart';

/// What someone plays and listens to, as a row of small labels.
class MusicTags extends StatelessWidget {
  const MusicTags(this.labels, {super.key});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (final label in labels)
          Container(
            padding: EdgeInsetsDirectional.fromSTEB(5.r, 5.r, 13.w, 5.r),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TagArt(label),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    label,
                    style: RiffText.s14.strong.copyWith(color: p.text),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Every genre or instrument, to pick any number from.
class MusicPicker extends StatelessWidget {
  const MusicPicker({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final List<String> options;
  final List<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (final option in options)
          Semantics(
            button: true,
            selected: selected.contains(option),
            child: Material(
              color: selected.contains(option) ? RiffPalette.accent : p.surface,
              borderRadius: BorderRadius.circular(24.r),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onToggle(option),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(7.r, 7.r, 14.w, 7.r),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TagArt(option),
                      SizedBox(width: 8.w),
                      Flexible(
                        child: Text(
                          option,
                          style: RiffText.s14.strong.copyWith(
                            color: selected.contains(option)
                                ? RiffPalette.ink
                                : p.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TagArt extends StatelessWidget {
  const _TagArt(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final art = MusicIcons.byName(label);
    return Container(
      width: 30.r,
      height: 30.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: art?.color ?? RiffPalette.of(context).raised,
        shape: BoxShape.circle,
      ),
      child: art == null
          ? RiffIcon(
              RiffIcons.note,
              size: 16.r,
              color: RiffPalette.of(context).text,
            )
          : MusicIcon(art, size: 20.r),
    );
  }
}
