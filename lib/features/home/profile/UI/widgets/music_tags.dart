import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';

/// The artwork and colour of each genre and instrument the API knows.
const musicArt = <String, (String, Color)>{
  'Rock': ('rock-and-roll', Color(0xFFFF6B6B)),
  'Jazz': ('jazz', Color(0xFF26A69A)),
  'Classical': ('conductor', Color(0xFF42A5F5)),
  'Hip-Hop': ('poster', Color(0xFFFFCA28)),
  'Electronic': ('techno', Color(0xFF9E7BE0)),
  'Gospel': ('choir', Color(0xFF66BB6A)),
  'Pop': ('kpop', Color(0xFFEC407A)),
  'Metal': ('rock', Color(0xFF90A4AE)),
  'Guitar': ('electric-guitar', Color(0xFFFF6B6B)),
  'Piano': ('piano', Color(0xFF66BB6A)),
  'Drums': ('drum', Color(0xFFFFCA28)),
  'Oud': ('saz', Color(0xFFFFCA28)),
  'Percussions': ('dholak', Color(0xFFFF6B6B)),
  'Bass': ('electric-guitar (1)', Color(0xFF42A5F5)),
  'Violin': ('violin', Color(0xFF42A5F5)),
  'Harp': ('harp', Color(0xFF9E7BE0)),
  'Hang': ('hang', Color(0xFF26A69A)),
  'Saxophone': ('saxophone', Color(0xFF26A69A)),
  'DJ': ('sound-mixer', Color(0xFF9E7BE0)),
  'Sound Engineer': ('sound-mixer', Color(0xFF90A4AE)),
  'Singer': ('microphone', Color(0xFFEC407A)),
  'Listener': ('headphones', Color(0xFF9E7BE0)),
};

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
                    style: RiffText.s14.copyWith(color: p.text),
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
              color: selected.contains(option)
                  ? RiffPalette.lime
                  : p.surface,
              borderRadius: BorderRadius.circular(22.r),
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
                          style: RiffText.s14.copyWith(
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
    final art = musicArt[label];
    return Container(
      width: 26.r,
      height: 26.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: art?.$2 ?? RiffPalette.of(context).raised,
        shape: BoxShape.circle,
      ),
      child: art == null
          ? RiffIcon(
              RiffIcons.note,
              size: 16.r,
              color: RiffPalette.of(context).text,
            )
          : Image.asset(
              'assets/images/${art.$1}.png',
              width: 17.r,
              height: 17.r,
              excludeFromSemantics: true,
            ),
    );
  }
}
