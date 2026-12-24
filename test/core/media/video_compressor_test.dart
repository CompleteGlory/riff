import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:riff/core/camera/camera_capture.dart';
import 'package:riff/core/media/video_compressor.dart';
import 'package:riff/core/networks/api_error_handler.dart';
import 'package:riff/core/utils/media_limits.dart';

/// See video_compressor_test.md for what this covers and why.

void main() {
  late Directory dir;

  /// A sparse file: the size is real to `length()`, but costs no disk.
  File sized(String name, int bytes) {
    final file = File('${dir.path}/$name')..createSync();
    file.openSync(mode: FileMode.write)
      ..truncateSync(bytes)
      ..closeSync();
    return file;
  }

  setUp(() => dir = Directory.systemTemp.createTempSync('riff_vc_'));
  tearDown(() => dir.deleteSync(recursive: true));

  const mb = 1024 * 1024;

  test('a 340 MB clip is compressed instead of refused', () async {
    final source = sized('long.mov', 340 * mb);
    final compressor = VideoCompressor(
      transcode: (path, {onProgress}) async => sized('out.mp4', 19 * mb).path,
    );

    final prepared = await compressor.prepare([source]);

    expect(prepared.didCompress, isTrue);
    expect(prepared.files.single.path, endsWith('out.mp4'));

    await prepared.dispose();
    expect(File('${dir.path}/out.mp4').existsSync(), isFalse);
    expect(source.existsSync(), isTrue, reason: 'the original is the user\'s');
  });

  test('photos and small videos are sent untouched, in order', () async {
    var calls = 0;
    final photo = sized('a.jpg', 30 * mb);
    final small = sized('b.mp4', 5 * mb);
    final compressor = VideoCompressor(transcode: (path, {onProgress}) async {
      calls++;
      return null;
    });

    final prepared = await compressor.prepare([photo, small]);

    expect(calls, 0);
    expect(prepared.didCompress, isFalse);
    expect(prepared.files.map((f) => f.path), [photo.path, small.path]);
  });

  test('falls back to the original when compression fails but it fits', () async {
    final source = sized('a.mp4', 60 * mb);
    final compressor = VideoCompressor(
      transcode: (path, {onProgress}) async => throw StateError('no encoder'),
    );

    final prepared = await compressor.prepare([source]);

    expect(prepared.files.single.path, source.path);
  });

  test('refuses a file still over the limit, as a 413', () async {
    final first = sized('a.mp4', 100 * mb);
    final second = sized('b.mp4', 200 * mb);
    final compressor = VideoCompressor(
      transcode: (path, {onProgress}) async =>
          path == first.path ? sized('a_out.mp4', 10 * mb).path : null,
    );

    Object? error;
    try {
      await compressor.prepare([first, second]);
    } catch (e) {
      error = e;
    }

    expect(error, isA<VideoTooLargeException>());
    expect(ApiErrorHandler.handle(error).isTooLarge, isTrue);
    expect(File('${dir.path}/a_out.mp4').existsSync(), isFalse,
        reason: 'copies already made are cleaned up');
  });

  test('progress runs across all the large videos', () async {
    final seen = <double>[];
    final files = [sized('a.mp4', 50 * mb), sized('b.mp4', 50 * mb)];
    var n = 0;
    final compressor = VideoCompressor(transcode: (path, {onProgress}) async {
      onProgress?.call(0.5);
      onProgress?.call(1);
      return sized('out${n++}.mp4', 1 * mb).path;
    });

    await compressor.prepare(files, onProgress: seen.add);

    expect(seen, [0.25, 0.5, 0.75, 1.0]);
  });

  test('only gallery clips past the length cap are too long', () {
    CameraCapture clip(Duration? d) =>
        CameraCapture(file: File('x.mp4'), isVideo: true, duration: d);

    expect(clip(null).isTooLong, isFalse);
    expect(clip(kMaxGalleryVideoDuration).isTooLong, isFalse);
    expect(clip(kMaxGalleryVideoDuration + const Duration(seconds: 1)).isTooLong,
        isTrue);
  });
}
