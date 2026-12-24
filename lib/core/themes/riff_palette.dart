import 'package:flutter/material.dart';

/// The redesign's colours, by role rather than by shade.
///
/// Read it with [RiffPalette.of]. It follows the theme's brightness rather than
/// being a `ThemeExtension`, so a widget pumped under a bare `MaterialApp` in a
/// test still gets the right colours.
///
/// [lime] is for the main action and for anything playing or live, nothing
/// else. For lime-coloured *text and icons* use [accentText]: lime on the light
/// background is about 1.3:1, which is not readable.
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

  /// Riff's lime wherever it has to be read rather than filled.
  final Color accentText;

  /// Error text and icons. Fills use [danger].
  final Color error;

  static const lime = Color(0xFFC6FF00);

  /// Text and icons on [lime], [danger] and the genre colours.
  static const ink = Color(0xFF1A1A1A);
  static const danger = Color(0xFFFF4D4D);
  static const scrim = Color(0xB30D0D0D);

  static const dark = RiffPalette._(
    background: Color(0xFF0D0D0D),
    surface: Color(0xFF1A1A1A),
    raised: Color(0xFF252525),
    line: Color(0xFF2E2E2E),
    text: Color(0xFFF6F4F0),
    muted: Color(0xFFA3A19C),
    accentText: lime,
    error: Color(0xFFFF6B6B),
  );

  static const light = RiffPalette._(
    background: Color(0xFFF6F4F0),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFEBE8E1),
    line: Color(0xFFDEDAD1),
    text: Color(0xFF1A1A1A),
    muted: Color(0xFF66635C),
    accentText: Color(0xFF5B7300),
    error: Color(0xFFC42121),
  );

  static RiffPalette of(BuildContext context) =>
      forBrightness(Theme.of(context).brightness);

  static RiffPalette forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

/// The redesign's type scale. One weight: hierarchy comes from size and colour,
/// and Medium is the only weight the app bundles, so anything heavier would be
/// a synthesised bold.
abstract final class RiffText {
  static const s12 = _Riff(12, 16);
  static const s13 = _Riff(13, 18);
  static const s14 = _Riff(14, 18);
  static const s15 = _Riff(15, 21);
  static const s18 = _Riff(18, 24);
  static const s24 = _Riff(24, 28, letterSpacing: -.4);
}

class _Riff extends TextStyle {
  const _Riff(double size, double line, {super.letterSpacing})
    : super(
        fontFamily: 'GeneralSans',
        fontWeight: FontWeight.w500,
        fontSize: size,
        height: line / size,
      );
}

/// An instrument on its genre's colour: the redesign's stand-in wherever there
/// is no photo.
enum RiffArt {
  saxophone('saxophone', Color(0xFF26A69A)),
  guitar('electric-guitar', Color(0xFFFF6B6B)),
  violin('violin', Color(0xFF42A5F5)),
  drum('drum', Color(0xFFFFCA28)),
  piano('piano', Color(0xFF66BB6A)),
  microphone('microphone', Color(0xFFEC407A)),
  headphones('headphones', Color(0xFF9E7BE0)),
  jazz('jazz', Color(0xFF66BB6A)),
  techno('techno', Color(0xFFFF6B6B)),
  choir('choir', Color(0xFF42A5F5)),
  hang('hang', Color(0xFF26A69A));

  const RiffArt(this._file, this.color);

  final String _file;
  final Color color;

  String get asset => 'assets/images/$_file.png';

  static const _people = [
    saxophone,
    guitar,
    violin,
    drum,
    piano,
    microphone,
    headphones,
  ];

  /// The same person always gets the same instrument, on every device.
  /// `String.hashCode` is not guaranteed to be stable between runs.
  static RiffArt forPerson(String seed) {
    var hash = 0;
    for (final unit in seed.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return _people[hash % _people.length];
  }
}
