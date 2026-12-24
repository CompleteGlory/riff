import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Riff's icon set: a 24-unit grid, 1.75 strokes, round caps.
///
/// Drawn from the redesign boards in `docs/design/riff-redesign`. Kept as path
/// data rather than asset files so an icon is a compile-time name, and so a
/// screen never shows a gap while an asset loads.
enum RiffIcons {
  addPhoto(
    '<path d="M4 8.5A2 2 0 0 1 6 6.5H8L9.5 4.5H14.5L16 6.5H18A2 2 0 0 1 20 8.5V17A2 2 0 0 1 18 19H6A2 2 0 0 1 4 17Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M12 9.5V15.5M9 12.5H15" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  back(
    '<path d="M15 5L8 12L15 19" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
    directional: true,
  ),
  bell(
    '<path d="M6 16.5V11A6 6 0 0 1 18 11V16.5L19.5 18H4.5Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M10 20.5H14" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  block(
    '<circle cx="12" cy="12" r="8.75" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M6 6L18 18" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  bug(
    '<rect x="7.5" y="8" width="9" height="12" rx="4.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M9 8A3 3 0 0 1 15 8M3.5 14H7.5M16.5 14H20.5M4.5 8L7.8 10M19.5 8L16.2 10M4.5 20L7.8 18M19.5 20L16.2 18" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  bulb(
    '<path d="M9 17.5C9 15 6 13.5 6 9.75A6 6 0 0 1 18 9.75C18 13.5 15 15 15 17.5ZM10 21H14" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  camera(
    '<path d="M4 8.5A2 2 0 0 1 6 6.5H8L9.5 4.5H14.5L16 6.5H18A2 2 0 0 1 20 8.5V17A2 2 0 0 1 18 19H6A2 2 0 0 1 4 17Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><circle cx="12" cy="12.5" r="3.25" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  chat(
    '<path d="M20.25 11.5C20.25 15.64 16.56 19 12 19C10.86 19 9.78 18.79 8.79 18.41L4.75 20L5.87 16.42C4.6 15.23 3.75 13.46 3.75 11.5C3.75 7.36 7.44 4 12 4C16.56 4 20.25 7.36 20.25 11.5Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  check(
    '<path d="M5 12.5L10 17.5L19 7.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  checkDouble(
    '<path d="M2 12.5L7 17.5L16 7.5M11 16.5L12 17.5L21 7.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  close(
    '<path d="M6 6L18 18M18 6L6 18" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  cloudOff(
    '<path d="M4 4L20 20M8 8.2A5.5 5.5 0 0 0 7 18H17M19.8 16.6A4 4 0 0 0 17.5 10A6 6 0 0 0 11.5 6" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  dot(
    '<circle cx="12" cy="12" r="6" fill="#000"/>',
  ),
  down(
    '<path d="M5 9L12 16L19 9" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  edit(
    '<path d="M4.5 19.5L5.5 15.5L16 5L19 8L8.5 18.5ZM13.5 7.5L16.5 10.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  eye(
    '<path d="M2.5 12C2.5 12 6 6 12 6C18 6 21.5 12 21.5 12C21.5 12 18 18 12 18C6 18 2.5 12 2.5 12Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><circle cx="12" cy="12" r="2.75" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  eyeOff(
    '<path d="M4 4L20 20M9.9 6.3A9 9 0 0 1 12 6C18 6 21.5 12 21.5 12A16 16 0 0 1 18.6 15.4M6 8A16 16 0 0 0 2.5 12C2.5 12 6 18 12 18A9 9 0 0 0 15.5 17.2" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  file(
    '<path d="M6 3.5H14L18.5 8V20.5H6ZM14 3.5V8H18.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  flag(
    '<path d="M5.5 21V4H18L15.5 8.5L18 13H5.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  flash(
    '<path d="M13 3L5.5 13.5H11.5L10.5 21L18.5 10.5H12.5Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  flip(
    '<path d="M4 11A8 8 0 0 1 18.5 7.5M18.5 3.5V7.5H14.5M20 13A8 8 0 0 1 5.5 16.5M5.5 20.5V16.5H9.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  gear(
    '<circle cx="12" cy="12" r="3" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M12 3V5.5M12 18.5V21M3 12H5.5M18.5 12H21M5.6 5.6L7.4 7.4M16.6 16.6L18.4 18.4M18.4 5.6L16.6 7.4M7.4 16.6L5.6 18.4" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  globe(
    '<circle cx="12" cy="12" r="8.75" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M3.5 12H20.5M12 3.25C8 8 8 16 12 20.75C16 16 16 8 12 3.25" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  group(
    '<circle cx="9" cy="8.5" r="3.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M2.5 19.5C2.5 16 5.5 14 9 14C12.5 14 15.5 16 15.5 19.5M15.5 5.2A3.5 3.5 0 0 1 15.5 11.8M18 14.6C20.2 15.4 21.5 17.2 21.5 19.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  heart(
    '<path d="M8.5 5C5.46 5 3.25 7.38 3.25 10.12C3.25 15.72 11.5 20.75 12 20.75C12.5 20.75 20.75 15.72 20.75 10.12C20.75 7.38 18.54 5 15.5 5C13.87 5 12.57 5.82 12 6.98C11.43 5.82 10.13 5 8.5 5Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  heartFilled(
    '<path d="M8.5 5C5.46 5 3.25 7.38 3.25 10.12C3.25 15.72 11.5 20.75 12 20.75C12.5 20.75 20.75 15.72 20.75 10.12C20.75 7.38 18.54 5 15.5 5C13.87 5 12.57 5.82 12 6.98C11.43 5.82 10.13 5 8.5 5Z" fill="#000"/>',
  ),
  home(
    '<path d="M3 10.5L12 3L21 10.5V21A1 1 0 0 1 20 22H15V17H9V22H4A1 1 0 0 1 3 21V10.5Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  image(
    '<rect x="3.5" y="4.5" width="17" height="15" rx="3" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><circle cx="8.5" cy="9.5" r="1.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M4 17L9.5 12.5L13 15.5L16 13L20 16.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  info(
    '<circle cx="12" cy="12" r="8.75" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M12 11V16.5M12 7.5V7.6" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  key(
    '<circle cx="8" cy="15" r="4" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M11 12L20 3M16 7L19 10" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  link(
    '<path d="M10 14A4 4 0 0 0 15.7 14L18.5 11.2A4 4 0 0 0 12.8 5.5L11.8 6.5M14 10A4 4 0 0 0 8.3 10L5.5 12.8A4 4 0 0 0 11.2 18.5L12.2 17.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  lock(
    '<rect x="5" y="10.5" width="14" height="10" rx="2.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M8 10.5V7.5A4 4 0 0 1 16 7.5V10.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  logout(
    '<path d="M10 4H5.5V20H10M15 8L19 12L15 16M19 12H9.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
    directional: true,
  ),
  menu(
    '<path d="M4 7H20M4 12H20M4 17H20" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  mic(
    '<rect x="9" y="3" width="6" height="11" rx="3" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M5.5 11.5A6.5 6.5 0 0 0 18.5 11.5M12 18V21" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  moon(
    '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4A7 7 0 0 0 20 14.5Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  more(
    '<circle cx="5.5" cy="12" r="1.4" fill="#000"/><circle cx="12" cy="12" r="1.4" fill="#000"/><circle cx="18.5" cy="12" r="1.4" fill="#000"/>',
  ),
  next(
    '<path d="M9 5L16 12L9 19" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
    directional: true,
  ),
  note(
    '<circle cx="7.5" cy="17.5" r="3" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><circle cx="17" cy="15.5" r="3" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M10.5 17.5V6L20 4V15.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  checkSingle(
    '<path d="M4 12.5L9 17.5L18 7.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  pause(
    '<path d="M8 5.5V18.5M16 5.5V18.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  play(
    '<path d="M7.5 5.5L18.5 12L7.5 18.5V5.5Z" fill="#000"/>',
  ),
  plus(
    '<path d="M12 5V19M5 12H19" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  profile(
    '<circle cx="12" cy="8" r="4" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M4 20C4 16 7.6 13 12 13C16.4 13 20 16 20 20" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  reels(
    '<rect x="2" y="2" width="20" height="20" rx="4" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M9.5 8.5L16.5 12L9.5 15.5V8.5Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  repeat(
    '<path d="M5 11V9A2.5 2.5 0 0 1 7.5 6.5H18M15 3.5L18 6.5L15 9.5M19 13V15A2.5 2.5 0 0 1 16.5 17.5H6M9 14.5L6 17.5L9 20.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  reply(
    '<path d="M9.5 6L4 11.5L9.5 17M4 11.5H14A6 6 0 0 1 20 17.5V19" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
    directional: true,
  ),
  retry(
    '<path d="M19 12A7 7 0 1 1 16.5 6.6M17 3V7H13" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  search(
    '<circle cx="10.5" cy="10.5" r="6.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M15.5 15.5L21 21" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  send(
    '<path d="M21.5 2.5L10.5 13.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M21.5 2.5L14.5 21.5L10.5 13.5L2.5 9.5L21.5 2.5Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
    directional: true,
  ),
  share(
    '<circle cx="18" cy="5.5" r="2" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><circle cx="6" cy="12" r="2" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><circle cx="18" cy="18.5" r="2" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M7.84 10.97L16.16 6.6M7.84 13.03L16.16 17.4" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  shield(
    '<path d="M12 3L19.5 6V11.5C19.5 16 16.5 19.5 12 21C7.5 19.5 4.5 16 4.5 11.5V6Z" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  spin(
    '<path d="M12 4A8 8 0 1 1 4 12" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  trash(
    '<path d="M4.5 6.5H19.5M9.5 6.5V4H14.5V6.5M6.5 6.5L7.5 20H16.5L17.5 6.5M10.5 10.5V16M13.5 10.5V16" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  up(
    '<path d="M12 19V5M5.5 11.5L12 5L18.5 11.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  ),
  warn(
    '<circle cx="12" cy="12" r="8.75" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M12 7.5V13M12 16.4V16.5" stroke="#000" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/>',
  );

  const RiffIcons(this._body, {this.directional = false});

  final String _body;

  /// Points somewhere, so it is mirrored in right-to-left languages.
  final bool directional;

  String get _svg =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none">'
      '$_body</svg>';
}

/// One icon from [RiffIcons], coloured like a Material [Icon]: from [color], or
/// the surrounding [IconTheme].
class RiffIcon extends StatelessWidget {
  const RiffIcon(this.icon, {super.key, this.size = 24, this.color, this.label});

  final RiffIcons icon;
  final double size;
  final Color? color;

  /// Read out by screen readers. Leave null when text beside it says the same.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tint = color ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;
    return SvgPicture.string(
      icon._svg,
      width: size,
      height: size,
      matchTextDirection: icon.directional,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
      semanticsLabel: label,
      excludeFromSemantics: label == null,
    );
  }
}
