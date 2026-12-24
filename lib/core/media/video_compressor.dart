import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:light_compressor_v2/light_compressor_v2.dart';
import 'package:riff/core/utils/media_limits.dart';

/// A video that is still over the upload ceiling after compression.
class VideoTooLargeException implements Exception {
  const VideoTooLargeException(this.bytes);

  final int bytes;

  @override
  String toString() => 'VideoTooLargeException: $bytes bytes after compression';
}

/// Runs one native transcode and returns the output path, or null on failure.
typedef VideoTranscode = Future<String?> Function(
  String path, {
  void Function(double fraction)? onProgress,
});

/// Shrinks a picked video on the device, before it is uploaded.
///
/// A phone's own recording is far bigger than anything Riff stores: a minute of
/// 4K is about 340 MB and three minutes of 1080p about 176 MB, both past the
/// 80 MB the API accepts for one file. The app used to refuse those outright,
/// so a long clip from the gallery could not be posted at all. The server
/// re-encodes to 2.5 Mbps anyway, so encoding to that rate here loses nothing
/// and turns the same three minutes into about 60 MB.
///
/// Uses the platform's hardware encoder. H.264 is deliberate: some Android
/// devices crash decoding HEVC.
class VideoCompressor {
  VideoCompressor({VideoTranscode? transcode})
      : _transcode = transcode ?? _nativeTranscode;

  final VideoTranscode _transcode;

  static const _videoExtensions = {'mp4', 'mov', 'm4v', 'webm', 'avi', 'mkv', '3gp'};

  static bool isVideo(String path) =>
      _videoExtensions.contains(path.split('.').last.toLowerCase());

  /// Returns [files] ready to upload, in the same order, with every large video
  /// replaced by a compressed copy.
  ///
  /// One at a time: phones have few hardware encoder sessions, and running
  /// several at once fails on some of them. Call [PreparedUpload.dispose] once
  /// the upload has finished, whichever way it went.
  Future<PreparedUpload> prepare(
    List<File> files, {
    void Function(double fraction)? onProgress,
  }) async {
    final ready = <File>[];
    final temporary = <File>[];
    final large = <int>{
      for (var i = 0; i < files.length; i++)
        if (isVideo(files[i].path) &&
            await files[i].length() > kCompressVideoAboveBytes)
          i,
    };

    try {
      var done = 0;
      for (var i = 0; i < files.length; i++) {
        if (!large.contains(i)) {
          ready.add(files[i]);
          continue;
        }
        final compressed = await _compress(
          files[i],
          onProgress: (f) => onProgress?.call((done + f) / large.length),
        );
        if (compressed != null) temporary.add(compressed);
        final chosen = compressed ?? files[i];
        final bytes = await chosen.length();
        if (bytes > kMaxVideoUploadBytes) throw VideoTooLargeException(bytes);
        ready.add(chosen);
        done++;
      }
    } catch (_) {
      await _deleteAll(temporary);
      rethrow;
    }
    return PreparedUpload._(ready, temporary, didCompress: large.isNotEmpty);
  }

  /// Null when compression failed or did not help, meaning "use the original".
  Future<File?> _compress(
    File source, {
    void Function(double fraction)? onProgress,
  }) async {
    try {
      final path = await _transcode(source.path, onProgress: onProgress);
      if (path == null || path == source.path) return null;
      final output = File(path);
      if (!await output.exists()) return null;
      final bytes = await output.length();
      if (bytes == 0 || bytes >= await source.length()) {
        await _deleteAll([output]);
        return null;
      }
      return output;
    } catch (e) {
      debugPrint('VideoCompressor: keeping the original — $e');
      return null;
    }
  }

  static Future<String?> _nativeTranscode(
    String path, {
    void Function(double fraction)? onProgress,
  }) async {
    final compressor = LightCompressor();
    final progress = compressor.onProgressUpdated.listen(
      (percent) => onProgress?.call((percent / 100).clamp(0.0, 1.0)),
      onError: (_) {},
    );
    try {
      final result = await compressor.compressVideo(
        path: path,
        videoQuality: VideoQuality.medium,
        isMinBitrateCheckEnabled: false,
        video: Video(
          videoName: 'riff_${DateTime.now().microsecondsSinceEpoch}.mp4',
          videoBitrateInMbps: kUploadVideoBitrateMbps,
        ),
        // Private to the app on both platforms: this is a temporary upload
        // copy, and must not appear in the user's gallery.
        android: AndroidConfig(isSharedStorage: false),
        ios: IOSConfig(saveInGallery: false),
      );
      if (result is OnSuccess) return result.destinationPath;
      if (result is OnFailure) {
        debugPrint('VideoCompressor: ${result.message}');
      }
      return null;
    } finally {
      await progress.cancel();
    }
  }
}

/// Files ready to send, plus the temporary copies made along the way.
class PreparedUpload {
  PreparedUpload._(this.files, this._temporary, {required this.didCompress});

  final List<File> files;
  final List<File> _temporary;

  /// Whether time was spent compressing, so a progress bar can reserve room.
  final bool didCompress;

  /// Deletes the compressed copies. Never touches the user's originals.
  Future<void> dispose() => _deleteAll(_temporary);
}

Future<void> _deleteAll(List<File> files) async {
  for (final file in files) {
    try {
      if (await file.exists()) await file.delete();
    } catch (e) {
      debugPrint('VideoCompressor: could not delete a temporary file — $e');
    }
  }
}
