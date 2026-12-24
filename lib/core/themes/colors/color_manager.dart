import 'package:flutter/material.dart';
import 'package:material_color_gen/material_color_gen.dart';

class ColorManager {
  static final MaterialColor primaryBlack = const Color(
    0xFF1A1A1A,
  ).toMaterialColor();
  static const Color black = Color(0xFF1A1A1A);
  static const Color blackDeep = Color(0xFF0D0D0D);
  static const Color blackCard = Color(0xFF252525);
  static const Color accent = Color(0xFFFF7033);
  static const Color surface = Color(0xFFF1EDF1);
  static const Color lightBlack = Color(0xFF333333);
  static const Color darkGrey = Color(0xFF4D4D4D);
  static const Color normalGrey = Color(0xFF808080);
  static const Color lightGrey = Color(0xFFB3B3B3);
  static const Color lighterGrey = Color(0xFFE6E6E6);
  static const Color white = Color(0xFFFFFFFF);
  static const Color green = Color(0xFF0C9409);
  static const Color red = Color(0xFFED1010);

  /// A pressable link inside body text. [accent] is too light to read on the
  /// light theme, so that one is the same hue, darkened.
  static const Color linkOnDark = Color(0xFFFF8A57);
  static const Color linkOnLight = Color(0xFFB23C05);

  static Color link(Brightness brightness) =>
      brightness == Brightness.dark ? linkOnDark : linkOnLight;
}
