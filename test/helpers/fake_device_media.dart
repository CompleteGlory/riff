import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_manager/photo_manager.dart';

/// Stands in for the phone's photo library, camera and permissions, which are
/// plugins and don't exist in a test. See fake_device_media.md.
void fakeDeviceMedia({
  PermissionState photos = PermissionState.authorized,
  int recent = 6,
  bool cameraAllowed = true,
}) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  void on(String channel, Future<Object?> Function(MethodCall) reply) {
    messenger.setMockMethodCallHandler(MethodChannel(channel), reply);
    addTearDown(
      () => messenger.setMockMethodCallHandler(MethodChannel(channel), null),
    );
  }

  on('com.fluttercandies/photo_manager', (call) async {
    switch (call.method) {
      case 'requestPermissionExtend' || 'getPermissionState':
        return photos.index;
      case 'getAssetPathList':
        return {
          'data': [
            {'id': 'all', 'name': 'Recent', 'isAll': true, 'albumType': 1},
          ],
        };
      case 'getAssetCountFromPath':
        return recent;
      case 'getAssetListPaged' || 'getAssetListRange':
        final page = (call.arguments as Map)['page'] as int? ?? 0;
        return {
          'data': [
            if (page == 0)
              for (var i = 0; i < recent; i++)
                {
                  'id': '$i',
                  // Every third one is a video.
                  'type': i % 3 == 1 ? 2 : 1,
                  'width': 100,
                  'height': 100,
                  'duration': i % 3 == 1 ? 24 : 0,
                },
          ],
        };
      case 'getThumb':
        return _dot;
    }
    return null;
  });
  on('flutter.baseflow.com/permissions/methods', (call) async {
    final answer = cameraAllowed ? 1 : 4;
    return switch (call.method) {
      'requestPermissions' => {
        for (final p in call.arguments as List) p as int: answer,
      },
      'checkPermissionStatus' => answer,
      _ => null,
    };
  });
  on('plugins.flutter.io/camera', (call) async => <Object?>[]);
}

final Uint8List _dot = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGA'
  'hKmMIQAAAABJRU5ErkJggg==',
);
