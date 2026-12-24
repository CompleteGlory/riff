import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/networks/connectivity_service.dart';
import 'package:riff/core/routing/app_router.dart';
import 'package:riff/core/routing/navigation_service.dart';
import 'package:riff/core/routing/routes.dart';
import 'package:riff/core/widgets/riff_material_app.dart';

/// See riff_material_app_test.md.

class _Router extends AppRouter {
  @override
  Route<dynamic> generateRoute(RouteSettings settings) => MaterialPageRoute(
    settings: settings,
    builder: (_) => Scaffold(body: Text('page ${settings.name}')),
  );
}

void main() {
  setUp(ConnectivityService.resetInstanceForTest);
  tearDown(ConnectivityService.resetInstanceForTest);

  Future<void> pump(WidgetTester tester, ThemeMode mode) async {
    await tester.pumpWidget(
      RiffMaterialApp(
        themeMode: mode,
        locale: const Locale('en'),
        initialRoute: Routes.home,
        appRouter: _Router(),
        startAtHome: true,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('starts on one page, with nothing to go back to', (tester) async {
    await pump(tester, ThemeMode.dark);
    expect(find.text('page ${Routes.home}'), findsOneWidget);
    expect(NavigationService.navigatorKey.currentState!.canPop(), isFalse);
  });

  for (final (mode, icons) in [
    (ThemeMode.dark, Brightness.light),
    (ThemeMode.light, Brightness.dark),
  ]) {
    testWidgets('a page with no app bar gets readable status icons: $mode', (
      tester,
    ) async {
      await pump(tester, mode);
      expect(SystemChrome.latestStyle?.statusBarIconBrightness, icons);
    });
  }
}
