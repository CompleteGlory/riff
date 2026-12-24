import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// See ios_permissions_test.md.
void main() {
  test('every permission the app asks for is compiled into the iOS build', () {
    final asked = <String>{
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final match in RegExp(
            r'\bPermission\.([a-z]\w*)',
          ).allMatches(file.readAsStringSync()))
            match[1]!,
    };
    const flags = {
      'camera': 'PERMISSION_CAMERA',
      'microphone': 'PERMISSION_MICROPHONE',
      'notification': 'PERMISSION_NOTIFICATIONS',
    };
    expect(
      flags.keys,
      containsAll(asked),
      reason: 'add its flag here and in ios/Podfile',
    );

    final podfile = File('ios/Podfile').readAsStringSync();
    for (final name in asked) {
      expect(podfile, contains("'${flags[name]}=1'"));
    }
  });
}
