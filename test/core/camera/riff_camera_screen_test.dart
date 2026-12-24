import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:riff/core/camera/gallery_panel.dart';
import 'package:riff/core/camera/riff_camera_screen.dart';
import 'package:riff/core/widgets/riff_ui.dart';

import '../../helpers/fake_device_media.dart';
import '../../helpers/pump_screen.dart';

/// See riff_camera_screen_test.md.
void main() {
  const camera = RiffCameraScreen(
    maxVideoDuration: Duration(minutes: 1),
    maxSelection: 3,
  );

  testWidgets('a refused camera still offers the photos', (t) async {
    fakeDeviceMedia(cameraAllowed: false);
    await pumpScreen(t, camera);
    expect(find.text('Camera is off'), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);
    expect(find.byType(GalleryThumb), findsWidgets);
  });

  testWidgets('a phone with no camera says so, and still offers the photos', (
    t,
  ) async {
    fakeDeviceMedia();
    await pumpScreen(t, camera);
    expect(find.text('No camera found'), findsOneWidget);
    expect(find.byType(GalleryThumb), findsWidgets);
  });

  testWidgets('limited photo access shows what was allowed, and a way to '
      'change it', (t) async {
    fakeDeviceMedia(photos: PermissionState.limited);
    await pumpScreen(t, camera);
    expect(
      find.text('Riff can only see the photos you picked'),
      findsOneWidget,
    );
    expect(find.text('Change'), findsOneWidget);
    expect(find.byType(GalleryThumb), findsWidgets);
  });

  testWidgets('refused photo access offers Settings and no "All"', (t) async {
    fakeDeviceMedia(photos: PermissionState.denied);
    await pumpScreen(t, camera);
    expect(
      find.text('Allow photo access to pick from your gallery'),
      findsOneWidget,
    );
    expect(find.text('All'), findsNothing);
  });

  testWidgets(
    'the full gallery numbers what is picked and stops at the limit',
    (t) async {
      fakeDeviceMedia();
      await pumpScreen(t, camera);
      await t.tap(find.text('All'));
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      final cells = find.descendant(
        of: find.byType(GridView),
        matching: find.byType(GalleryThumb),
      );
      expect(cells, findsNWidgets(6));
      for (var i = 0; i < 4; i++) {
        await t.tap(cells.at(i));
        await t.pump();
      }
      // Four tapped, three allowed.
      expect(find.widgetWithText(RiffButton, 'Add 3'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsNothing);

      await t.tap(cells.first);
      await t.pump();
      expect(find.widgetWithText(RiffButton, 'Add 2'), findsOneWidget);
    },
  );

  testNothingOverflows('the camera, refused and limited', (
    t, {
    required brightness,
    required language,
    required textScale,
    required size,
  }) {
    fakeDeviceMedia(cameraAllowed: false, photos: PermissionState.limited);
    return pumpScreen(
      t,
      camera,
      brightness: brightness,
      language: language,
      textScale: textScale,
      size: size,
    );
  });
}
