import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:riff/core/media/video_compressor.dart';
import 'package:riff/core/networks/dio_factory.dart';
import 'package:riff/core/utils/media_limits.dart';

/// See video_compressor_test.md for how to run this.

const _videos = String.fromEnvironment('TEST_VIDEOS');
const _uploadUrl = String.fromEnvironment('TEST_UPLOAD_URL');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final path in _videos.split(',').where((p) => p.isNotEmpty)) {
    test('compresses and uploads ${path.split('/').last}', () async {
      final source = File(path);
      final before = await source.length();
      var progress = 0.0;

      final watch = Stopwatch()..start();
      final prepared = await VideoCompressor()
          .prepare([source], onProgress: (p) => progress = p);
      final after = await prepared.files.single.length();
      debugPrint('RESULT ${path.split('/').last}: ${before ~/ 1000000} MB -> '
          '${after ~/ 1000000} MB in ${watch.elapsed.inSeconds}s, '
          'progress $progress, ${prepared.files.single.path}');

      expect(prepared.files.single.path, isNot(path));
      expect(after, lessThanOrEqualTo(kMaxVideoUploadBytes));

      if (_uploadUrl.isNotEmpty) {
        final response = await Dio().post<dynamic>(
          _uploadUrl,
          data: FormData.fromMap({
            'media': await MultipartFile.fromFile(
              prepared.files.single.path,
              filename: 'clip.mp4',
              contentType: DioMediaType('video', 'mp4'),
            ),
          }),
          options: DioFactory.uploadOptions,
        );
        debugPrint('UPLOADED ${response.statusCode}: ${response.data}');
        expect(response.statusCode, 201);
      }

      await prepared.dispose();
      expect(source.existsSync(), isTrue);
    }, timeout: const Timeout(Duration(minutes: 8)));
  }
}
