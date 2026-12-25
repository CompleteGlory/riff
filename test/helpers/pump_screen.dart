import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:riff/core/widgets/riff_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/themes/app_theme.dart';
import 'package:riff/generated/l10n.dart';

/// The iPhone Duo's screens in points: the small outer one, and the large inner
/// one both ways round.
const duoClosed = Size(466, 678);
const duoOpen = Size(951, 669);
const duoUpright = Size(669, 951);

/// Gives the test window [size], and on an iPhone Duo the strip it keeps down
/// the right for its camera, clock and signal.
void useWindow(WidgetTester tester, Size size) {
  final isDuo = size == duoClosed || size == duoOpen || size == duoUpright;
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = isDuo
        ? const FakeViewPadding(right: 84, bottom: 34)
        : FakeViewPadding.zero;
  addTearDown(tester.view.reset);
}

/// Pumps a redesigned screen at a phone's size, in any theme, language and text
/// size. See pump_screen.md.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Widget Function(Widget app)? wrap,
  Brightness brightness = Brightness.dark,
  String language = 'en',
  double textScale = 1,
  Size size = const Size(393, 852),
  RouteFactory? onGenerateRoute,
}) async {
  useWindow(tester, size);
  final app = MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: brightness == Brightness.dark ? darkTheme() : lightTheme(),
    locale: Locale(language),
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    onGenerateRoute: onGenerateRoute,
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      minScaleFactor: textScale,
      maxScaleFactor: textScale,
      child: child!,
    ),
    home: screen,
  );
  await tester.pumpWidget(
    RiffScale(builder: (_) => wrap == null ? app : wrap(app)),
  );
  // Not pumpAndSettle: a spinner never settles.
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// Declares one "nothing overflows" test per screen, theme, language and a
/// small phone with large text. An overflow throws, which fails the test.
void testNothingOverflows(
  String name,
  Future<void> Function(
    WidgetTester tester, {
    required Brightness brightness,
    required String language,
    required double textScale,
    required Size size,
  })
  pump,
) {
  for (final (label, brightness, language, scale, size) in [
    ('dark', Brightness.dark, 'en', 1.0, const Size(393, 852)),
    ('small, large text', Brightness.light, 'en', 1.6, const Size(320, 568)),
    ('Arabic', Brightness.light, 'ar', 1.0, const Size(393, 852)),
    ('iPhone Duo closed', Brightness.dark, 'en', 1.0, duoClosed),
    ('iPhone Duo open', Brightness.dark, 'en', 1.0, duoOpen),
    ('iPhone Duo open, upright', Brightness.light, 'ar', 1.3, duoUpright),
  ]) {
    testWidgets('$name fits: $label', (tester) async {
      await pump(
        tester,
        brightness: brightness,
        language: language,
        textScale: scale,
        size: size,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
