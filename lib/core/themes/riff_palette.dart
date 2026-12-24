import 'package:flutter/material.dart';
import 'package:riff/core/widgets/music_icon.dart';

/// The redesign's colours, by role rather than by shade.
///
/// Read it with [RiffPalette.of]. It follows the theme's brightness rather than
/// being a `ThemeExtension`, so a widget pumped under a bare `MaterialApp` in a
/// test still gets the right colours.
///
/// The room is dark plum and the light in it is the glow of an amp: [accent] is
/// for the main action and for anything playing or live, nothing else. For
/// accent-coloured *text and icons* use [accentText], which stays readable on
/// the light background too.
class RiffPalette {
  const RiffPalette._({
    required this.background,
    required this.surface,
    required this.raised,
    required this.line,
    required this.text,
    required this.muted,
    required this.accentText,
    required this.error,
  });

  /// The screen itself.
  final Color background;

  /// Fields, sheets, dialogs and received messages.
  final Color surface;

  /// Something sitting on a [surface]: a quiet button, a chip, a skeleton.
  final Color raised;
  final Color line;
  final Color text;
  final Color muted;

  /// The accent wherever it has to be read rather than filled.
  final Color accentText;

  /// Error text and icons. Fills use [danger].
  final Color error;

  static const accent = Color(0xFFFF7033);

  /// Text and icons on [accent], [danger] and the genre colours.
  static const ink = Color(0xFF1C1119);
  static const danger = Color(0xFFFF5470);
  static const scrim = Color(0xB30C060B);

  static const dark = RiffPalette._(
    background: Color(0xFF130D12),
    surface: Color(0xFF1F171E),
    raised: Color(0xFF2E232C),
    line: Color(0xFF382B36),
    text: Color(0xFFF8F2F6),
    muted: Color(0xFFB5A5B0),
    accentText: Color(0xFFFF8A57),
    error: Color(0xFFFF7A90),
  );

  static const light = RiffPalette._(
    background: Color(0xFFF1EDF1),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFE8E0E7),
    line: Color(0xFFDCD2DA),
    text: Color(0xFF1F141C),
    muted: Color(0xFF6B5B66),
    accentText: Color(0xFFB23C05),
    error: Color(0xFFBF1B3C),
  );

  static RiffPalette of(BuildContext context) =>
      forBrightness(Theme.of(context).brightness);

  static RiffPalette forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

/// The type scale. Headings (18 and up) are Bricolage; everything read or
/// tapped is Manrope, in Medium for text and SemiBold ([strong]) for
/// anything else that has to stand out at the same size. Names and buttons are
/// Bricolage too ([label]).
abstract final class RiffText {
  static const s12 = _Text(12, 16);
  static const s13 = _Text(13, 18);
  static const s14 = _Text(14, 20);
  static const s15 = _Text(15, 22);
  static const label = _Heading(16, 20);
  static const labelSmall = _Heading(14, 18);
  static const s18 = _Heading(19, 24);
  static const s24 = _Heading(26, 30);
  static const s34 = _Heading(36, 38);
}

extension RiffStrong on TextStyle {
  TextStyle get strong => copyWith(fontWeight: FontWeight.w600);
}

class _Text extends TextStyle {
  const _Text(double size, double line)
    : super(
        fontFamily: 'Manrope',
        fontFamilyFallback: const ['Cairo'],
        fontWeight: FontWeight.w500,
        fontSize: size,
        height: line / size,
        // Otherwise the theme's own, which is looser, shows through.
        letterSpacing: -.1,
      );
}

class _Heading extends TextStyle {
  const _Heading(double size, double line)
    : super(
        fontFamily: 'Bricolage',
        fontFamilyFallback: const ['Cairo'],
        fontWeight: FontWeight.w700,
        fontSize: size,
        height: line / size,
        letterSpacing: -.3,
      );
}

/// An instrument and its colour. The colour presses the record that stands in
/// for a missing photo (see `RiffRecord`).
enum RiffArt {
  saxophone(MusicIcons.saxophone),
  guitar(MusicIcons.guitar),
  violin(MusicIcons.violin),
  drum(MusicIcons.drums),
  piano(MusicIcons.piano),
  microphone(MusicIcons.singer),
  headphones(MusicIcons.listener),
  jazz(MusicIcons.jazz),
  techno(MusicIcons.electronic),
  choir(MusicIcons.gospel),
  hang(MusicIcons.hang);

  const RiffArt(this.icon);

  final MusicIcons icon;

  Color get color => icon.color;

  static const _people = [
    saxophone,
    guitar,
    violin,
    drum,
    piano,
    microphone,
    headphones,
  ];

  /// The same person always gets the same record, on every device.
  /// `String.hashCode` is not guaranteed to be stable between runs.
  static RiffArt forPerson(String seed) {
    var hash = 0;
    for (final unit in seed.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return _people[hash % _people.length];
  }
}
