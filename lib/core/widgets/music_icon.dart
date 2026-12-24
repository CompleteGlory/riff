import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Every instrument and genre, drawn as one set on a 48-unit grid: solid ink
/// shapes, cream details, and nothing else. Placeholders: `#I` ink, `#W` cream,
/// `#B` the colour behind, for lines cut out of a shape.
enum MusicIcons {
  // ── Instruments ───────────────────────────────────────────────────────────
  guitar(
    Color(0xFFF4606C),
    '<g transform="rotate(42 24 24)">'
        '<path d="M20.5 1.5H27.5L26.5 9H21.5Z" fill="#I"/>'
        '<path d="M22 8H26V28H22Z" fill="#I"/>'
        '<path d="M18.5 21.5C16 18.5 11.5 20 12 24.5C12.4 27.5 14.5 28.5 14 31C13.4 34 10.5 35 10.5 39.5C10.5 44.5 16 47.5 24 47.5C32 47.5 37.5 44.5 37.5 39.5C37.5 35 34.6 34 34 31C33.5 28.5 35.6 27.5 36 24.5C36.5 20 32 18.5 29.5 21.5C28 23.5 27.4 24.5 26 24.5H22C20.6 24.5 20 23.5 18.5 21.5Z" fill="#I"/>'
        '<path d="M19.5 30.5H28.5M19.5 35H28.5" stroke="#W" stroke-width="2.4" stroke-linecap="round"/>'
        '<path d="M20 41H28" stroke="#W" stroke-width="3" stroke-linecap="round"/>'
        '<path d="M22 12.5H26M22 16.5H26M22 20.5H26" stroke="#B" stroke-width="1.2"/></g>',
  ),
  piano(
    Color(0xFF63BF7A),
    '<rect x="5" y="9" width="38" height="30" rx="6" fill="#I"/>'
        '<path d="M9 16H39V33A2 2 0 0 1 37 35H11A2 2 0 0 1 9 33Z" fill="#W"/>'
        '<path d="M16.5 16V35M24 16V35M31.5 16V35" stroke="#I" stroke-width="1.8"/>'
        '<path d="M14 16H19V26A1 1 0 0 1 18 27H15A1 1 0 0 1 14 26ZM21.5 16H26.5V26A1 1 0 0 1 25.5 27H22.500A1 1 0 0 1 21.5 26ZM29 16H34V26A1 1 0 0 1 33 27H30A1 1 0 0 1 29 26Z" fill="#I"/>',
  ),
  drums(
    Color(0xFFFFB53D),
    '<path d="M7 21V35C7 39.5 14.5 43 24 43S41 39.5 41 35V21Z" fill="#I"/>'
        '<path d="M14 28.5V38M24 30V40.5M34 28.5V38" stroke="#B" stroke-width="2.4" stroke-linecap="round"/>'
        '<ellipse cx="24" cy="21" rx="17" ry="6.5" fill="#W" stroke="#I" stroke-width="3"/>'
        '<path d="M30 3.5L18 19.5M41 5.5L29 20.5" stroke="#I" stroke-width="3.4" stroke-linecap="round"/>',
  ),
  oud(
    Color(0xFFE59A3C),
    '<g transform="rotate(42 24 24)">'
        '<path d="M24 9L29.5 1.5" stroke="#I" stroke-width="5" stroke-linecap="round"/><path d="M24.5 2.500L31.5 7.5" stroke="#I" stroke-width="2.2" stroke-linecap="round"/>'
        '<path d="M21.8 7H26.200V22H21.800Z" fill="#I"/>'
        '<path d="M24 14C26 19 39 24 39 35C39 42.5 32.5 47.5 24 47.500S9 42.5 9 35C9 24 22 19 24 14Z" fill="#I"/>'
        '<circle cx="24" cy="31" r="5" fill="#W"/><circle cx="24" cy="31" r="2" fill="#I"/>'
        '<path d="M18.5 41H29.5" stroke="#W" stroke-width="3" stroke-linecap="round"/>'
        '<circle cx="16.5" cy="36" r="1.7" fill="#W"/><circle cx="31.5" cy="36" r="1.7" fill="#W"/></g>',
  ),
  percussions(
    Color(0xFFF07F55),
    '<path d="M8 11C8 21.5 18.5 23 18.5 29.500C18.5 35 14 38 13 44.500H35C34 38 29.5 35 29.5 29.500C29.5 23 40 21.5 40 11Z" fill="#I"/>'
        '<path d="M10.5 19L15 22.500L19.5 19L24 22.500L28.5 19L33 22.500L37.5 19" stroke="#B" stroke-width="1.8" fill="none" stroke-linejoin="round"/>'
        '<path d="M16 39.500H32" stroke="#B" stroke-width="2"/>'
        '<ellipse cx="24" cy="10.5" rx="16" ry="5.5" fill="#W" stroke="#I" stroke-width="3"/>',
  ),
  bass(
    Color(0xFF5B95F5),
    '<g transform="rotate(42 24 24)">'
        '<path d="M21 0H27.500V8H21Z" fill="#I"/>'
        '<path d="M19 1.500H21M19 4H21M19 6.500H21" stroke="#I" stroke-width="1.8" stroke-linecap="round"/>'
        '<path d="M22.2 7H25.800V30H22.200Z" fill="#I"/>'
        '<path d="M17 19.500C13 18.5 12 22 13.5 25C15 28 14.5 30 13 33C11 37 10.5 41.5 14 45C17.5 48.5 29 48.5 33 45C37 41.5 36.5 37 34 33.500C32.5 31.5 34 29.5 34 27.500C34 25 31 24.5 29 26C27.5 27 20.5 27 20 24C19.7 21.5 19.5 20 17 19.500Z" fill="#I"/>'
        '<rect x="18" y="33" width="12" height="4" rx="1.5" fill="#W"/>'
        '<path d="M19.5 42H28.5" stroke="#W" stroke-width="2.6" stroke-linecap="round"/></g>',
  ),
  violin(
    Color(0xFF6F86F7),
    '<g transform="rotate(42 24 24)">'
        '<circle cx="20" cy="3.5" r="3" fill="#I"/><path d="M18.5 3H21.500V20H18.500Z" fill="#I"/>'
        '<path d="M20 16.500C25.5 16.5 29.5 18.5 29.5 22.500C29.5 26 26.5 26.5 26.5 30C26.5 33.5 31 34 31 39.500C31 45 26 47.5 20 47.500S9 45 9 39.500C9 34 13.5 33.5 13.5 30C13.5 26.5 10.5 26 10.5 22.500C10.5 18.5 14.5 16.5 20 16.500Z" fill="#I"/>'
        '<path d="M15.5 33.500H24.5" stroke="#W" stroke-width="2.4" stroke-linecap="round"/>'
        '<path d="M18.3 37.500H21.700L21 45H19Z" fill="#W"/>'
        '<path d="M15 26C13.8 28 16.5 29 15.3 31M25 26C26.2 28 23.5 29 24.7 31" stroke="#B" stroke-width="1.6" fill="none" stroke-linecap="round"/>'
        '<path d="M36.5 8V42" stroke="#I" stroke-width="2.6" stroke-linecap="round"/><path d="M39.5 11V39" stroke="#W" stroke-width="1.6" stroke-linecap="round"/></g>',
  ),
  harp(
    Color(0xFFA98AF0),
    '<path d="M17.5 12V36M22.5 14V30.500M27.5 14V24.500M32.5 12V18" stroke="#W" stroke-width="2" stroke-linecap="round"/>'
        '<path d="M11.5 41V9C18 4.5 22 13.5 29 11C34 9.2 37 6.5 39 10C40 12 38.5 13.5 37 15.500L14 41" stroke="#I" stroke-width="5" fill="none" stroke-linejoin="round" stroke-linecap="round"/>'
        '<path d="M7.5 43H21" stroke="#I" stroke-width="5" stroke-linecap="round"/>',
  ),
  hang(
    Color(0xFF2FB8A6),
    '<circle cx="24" cy="24" r="20.5" fill="#I"/><circle cx="24" cy="24" r="6" fill="#W"/><circle cx="24" cy="24" r="2.6" fill="#I"/>'
        '<ellipse cx="24.0" cy="10.8" rx="3.4" ry="2.6" transform="rotate(0 24.0 10.8)" fill="#W"/><ellipse cx="34.3" cy="15.8" rx="3.4" ry="2.6" transform="rotate(51 34.3 15.8)" fill="#W"/><ellipse cx="36.9" cy="26.9" rx="3.4" ry="2.6" transform="rotate(102 36.9 26.9)" fill="#W"/><ellipse cx="29.7" cy="35.9" rx="3.4" ry="2.6" transform="rotate(154 29.7 35.9)" fill="#W"/><ellipse cx="18.3" cy="35.9" rx="3.4" ry="2.6" transform="rotate(205 18.3 35.9)" fill="#W"/><ellipse cx="11.1" cy="26.9" rx="3.4" ry="2.6" transform="rotate(257 11.1 26.9)" fill="#W"/><ellipse cx="13.7" cy="15.8" rx="3.4" ry="2.6" transform="rotate(308 13.7 15.8)" fill="#W"/>',
  ),
  saxophone(
    Color(0xFF38B9C9),
    '<path d="M7 10.500L13.5 6.500C18 4.5 21 7 21 12V31C21 42 34.5 42 34.5 31V27" stroke="#I" stroke-width="6" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
        '<path d="M31.5 31C31.5 24 29 20 25.5 16.500H45C41 20 37.5 24 37.5 31Z" fill="#I"/>'
        '<ellipse cx="35.2" cy="16.5" rx="9.7" ry="3" fill="#W" stroke="#I" stroke-width="2"/>'
        '<circle cx="21" cy="15" r="2" fill="#W"/><circle cx="21" cy="21.5" r="2" fill="#W"/><circle cx="21" cy="28" r="2" fill="#W"/>'
        '<path d="M14 18H18M14 25H18" stroke="#I" stroke-width="2.8" stroke-linecap="round"/>',
  ),
  dj(
    Color(0xFFC77DF0),
    '<rect x="3.5" y="7" width="41" height="34" rx="7" fill="#I"/>'
        '<circle cx="19" cy="24" r="12" fill="#W"/><circle cx="19" cy="24" r="7.5" fill="none" stroke="#I" stroke-width="1.4"/><circle cx="19" cy="24" r="3.2" fill="#I"/>'
        '<path d="M38 13V23L31 31" stroke="#W" stroke-width="2.8" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
        '<circle cx="38" cy="13" r="3" fill="#W"/><path d="M38.5 30V35" stroke="#B" stroke-width="3" stroke-linecap="round"/>',
  ),
  soundEngineer(
    Color(0xFF9DA3BC),
    '<rect x="5" y="5" width="38" height="38" rx="8" fill="#I"/>'
        '<path d="M14 11.500V36.500M24 11.500V36.500M34 11.500V36.5" stroke="#B" stroke-width="2.4" stroke-linecap="round"/>'
        '<rect x="9.5" y="25" width="9" height="6.5" rx="2" fill="#W"/><rect x="19.5" y="14" width="9" height="6.5" rx="2" fill="#W"/><rect x="29.5" y="21" width="9" height="6.5" rx="2" fill="#W"/>',
  ),
  singer(
    Color(0xFFF06AA6),
    '<g transform="rotate(42 24 24)">'
        '<path d="M18 23H30L27 46A1.5 1.5 0 0 1 25.5 47.300H22.500A1.5 1.5 0 0 1 21 46Z" fill="#I"/>'
        '<circle cx="24" cy="11.5" r="10.5" fill="#I"/>'
        '<path d="M17 7.500C21 10.5 27 10.5 31 7.500M15.8 13.500C21 17 27 17 32.2 13.500M24 1.500V21.5" stroke="#B" stroke-width="1.7" fill="none" stroke-linecap="round"/>'
        '<path d="M16.5 22.500H31.5" stroke="#W" stroke-width="4" stroke-linecap="round"/>'
        '<path d="M24 30V34.5" stroke="#W" stroke-width="3" stroke-linecap="round"/></g>',
  ),
  listener(
    Color(0xFFA98AF0),
    '<path d="M9 31V24A15 15 0 0 1 39 24V31" stroke="#I" stroke-width="5" fill="none"/>'
        '<rect x="4" y="25.5" width="13" height="18" rx="5" fill="#I"/><rect x="31" y="25.5" width="13" height="18" rx="5" fill="#I"/>'
        '<path d="M12.8 30.500V38.500M35.2 30.500V38.5" stroke="#W" stroke-width="3.2" stroke-linecap="round"/>',
  ),

  // ── Genres ────────────────────────────────────────────────────────────────
  /// A plectrum with a bolt through it.
  rock(
    Color(0xFFF4606C),
    '<path d="M24 45C17 45 4.5 22.5 4.5 14C4.5 6.5 14 4 24 4S43.5 6.5 43.5 14C43.5 22.5 31 45 24 45Z" fill="#I"/>'
        '<path d="M27 8.500L14.5 25H22.500L20 38L33.5 20H25Z" fill="#W"/>',
  ),

  /// A trumpet.
  jazz(
    Color(0xFF2FB8A6),
    '<rect x="11" y="21.5" width="21" height="14" rx="7" fill="none" stroke="#I" stroke-width="4"/>'
        '<path d="M4 21.500H34" stroke="#I" stroke-width="4.5"/><path d="M3.5 17.500V25.5" stroke="#I" stroke-width="3.5" stroke-linecap="round"/>'
        '<path d="M31 19C37 19 40 15 42 9.500H45V33.500H42C40 28 37 24 31 24Z" fill="#I"/>'
        '<path d="M16 13V30M21.5 13V30M27 13V30" stroke="#I" stroke-width="4"/>'
        '<path d="M14.5 11.500H17.500M20 11.500H23M25.5 11.500H28.5" stroke="#W" stroke-width="3.4" stroke-linecap="round"/>',
  ),

  /// A lyre.
  classical(
    Color(0xFF5B95F5),
    '<path d="M20 13V34M24 13V34M28 13V34" stroke="#W" stroke-width="1.9"/>'
        '<path d="M11 5.500C17 9 7.5 16 8.5 24C9.5 32 16 35.5 24 35.500S38.5 32 39.5 24C40.5 16 31 9 37 5.5" stroke="#I" stroke-width="5" fill="none" stroke-linecap="round"/>'
        '<path d="M11 13H37" stroke="#I" stroke-width="4"/>'
        '<path d="M24 35V42M15.5 43.500H32.5" stroke="#I" stroke-width="4.5" stroke-linecap="round"/>',
  ),

  /// A boombox.
  hipHop(
    Color(0xFFFFB53D),
    '<path d="M12 14V9.500A2.5 2.5 0 0 1 14.5 7H33.500A2.5 2.5 0 0 1 36 9.500V14" stroke="#I" stroke-width="3.6" fill="none"/>'
        '<rect x="3" y="13" width="42" height="28" rx="6" fill="#I"/>'
        '<circle cx="13.5" cy="29" r="7" fill="#W"/><circle cx="13.5" cy="29" r="3" fill="#I"/><circle cx="34.5" cy="29" r="7" fill="#W"/><circle cx="34.5" cy="29" r="3" fill="#I"/>'
        '<path d="M9 18H18" stroke="#B" stroke-width="2.4" stroke-linecap="round"/><path d="M31 18H31.100M35 18H35.100M39 18H39.1" stroke="#B" stroke-width="3" stroke-linecap="round"/><rect x="21.8" y="25" width="4.4" height="8" rx="1.2" fill="#B"/>',
  ),

  /// A waveform on a scope.
  electronic(
    Color(0xFFA98AF0),
    '<rect x="3" y="7" width="42" height="34" rx="8" fill="#I"/>'
        '<path d="M9 21C11 11.5 16 11.5 18.5 20S26 28.5 28.5 20S36 11.5 39 21" stroke="#W" stroke-width="3.4" fill="none" stroke-linecap="round"/>'
        '<circle cx="13" cy="34" r="2.8" fill="#B"/><circle cx="24" cy="34" r="2.8" fill="#B"/><circle cx="35" cy="34" r="2.8" fill="#B"/>',
  ),

  /// Organ pipes.
  gospel(
    Color(0xFF63BF7A),
    '<path d="M5 20A3 3 0 0 1 11 20V38H5ZM13 13A3 3 0 0 1 19 13V38H13ZM21 6A3 3 0 0 1 27 6V38H21ZM29 13A3 3 0 0 1 35 13V38H29ZM37 20A3 3 0 0 1 43 20V38H37Z" fill="#I"/>'
        '<path d="M6.8 29.500H9.200M14.8 26.500H17.200M22.8 23.500H25.200M30.8 26.500H33.200M38.8 29.500H41.2" stroke="#W" stroke-width="3" stroke-linecap="round"/>'
        '<path d="M4 42H44" stroke="#I" stroke-width="5" stroke-linecap="round"/>',
  ),

  /// A star with a note in it.
  pop(
    Color(0xFFF06AA6),
    '<path d="M24 4.500L30 16.500L43.5 18.500L33.7 28L36 41.500L24 35L12 41.500L14.3 28L4.5 18.500L18 16.500Z" fill="#I" stroke="#I" stroke-width="4" stroke-linejoin="round"/>'
        '<ellipse cx="21.3" cy="29.8" rx="3.9" ry="3.2" fill="#W"/><path d="M24 29.500V15.500C25 19 30 19 29.5 23.5" stroke="#W" stroke-width="2.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/>',
  ),

  /// The horns.
  metal(
    Color(0xFF9DA3BC),
    '<path d="M10 7.500A3.7 3.7 0 0 1 17.4 7.500V22H30.600V11.500A3.7 3.7 0 0 1 38 11.500V32C38 40 32 45 24 45S10 40 10 32Z" fill="#I"/>'
        '<rect x="17.9" y="17" width="6" height="13" rx="3" fill="#W" stroke="#I" stroke-width="1.7"/><rect x="24.3" y="17" width="6" height="13" rx="3" fill="#W" stroke="#I" stroke-width="1.7"/>'
        '<path d="M7.5 27C10 33 16 34.5 26 32.5" stroke="#B" stroke-width="8.5" fill="none" stroke-linecap="round"/><path d="M7.5 27C10 33 16 34.5 26 32.5" stroke="#I" stroke-width="5.5" fill="none" stroke-linecap="round"/>',
  );

  const MusicIcons(this.color, this._body);

  /// What it sits on. Every one carries ink at 4.5:1 or better.
  final Color color;
  final String _body;

  /// By the name the API and the pickers use. Null for one this build does not
  /// know.
  static MusicIcons? byName(String name) => _byName[name];

  static const _byName = <String, MusicIcons>{
    'Guitar': guitar,
    'Piano': piano,
    'Drums': drums,
    'Oud': oud,
    'Percussions': percussions,
    'Bass': bass,
    'Violin': violin,
    'Harp': harp,
    'Hang': hang,
    'Saxophone': saxophone,
    'DJ': dj,
    'Sound Engineer': soundEngineer,
    'Singer': singer,
    'Listener': listener,
    'Rock': rock,
    'Jazz': jazz,
    'Classical': classical,
    'Hip-Hop': hipHop,
    'Electronic': electronic,
    'Gospel': gospel,
    'Pop': pop,
    'Metal': metal,
  };
}

/// One drawing from [MusicIcons]. It has no background of its own: put it on
/// [MusicIcons.color], or say what is [behind] it.
class MusicIcon extends StatelessWidget {
  const MusicIcon(this.icon, {super.key, this.size, this.behind});

  final MusicIcons icon;

  /// Fills the space it is given when null.
  final double? size;
  final Color? behind;

  static String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">'
    '${icon._body.replaceAll('#I', '#1c1119').replaceAll('#W', '#fff4ec').replaceAll('#B', _hex(behind ?? icon.color))}'
    '</svg>',
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}
