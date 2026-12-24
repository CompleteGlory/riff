// ignore_for_file: unused_field

import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:riff/core/media/video_compressor.dart';
import 'package:riff/core/networks/api_constants.dart';
import 'package:riff/core/networks/api_error_handler.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/networks/api_services.dart';
import 'package:riff/core/networks/dio_factory.dart';
import 'package:riff/features/home/feed/data/models/post.dart';

class UpdatePostRepo {
  final ApiService _apiService;

  final VideoCompressor _videoCompressor;

  UpdatePostRepo(this._apiService, {VideoCompressor? videoCompressor})
      : _videoCompressor = videoCompressor ?? VideoCompressor();

  Future<ApiResult<Post>> updatePost({
    required String postId,
    required String content,
    required List<String> keepMedia,
    List<File>? newFiles,
  }) async {
    PreparedUpload? prepared;
    try {
      final dio = DioFactory.dio!;

      final Map<String, dynamic> fields = {
        'content': content,
        'keepMedia': jsonEncode(keepMedia),
      };

      if (newFiles != null && newFiles.isNotEmpty) {
        prepared = await _videoCompressor.prepare(newFiles);
        final parts = await Future.wait(
          prepared.files.map(
            (f) => MultipartFile.fromFile(
              f.path,
              filename: f.path.split('/').last,
            ),
          ),
        );
        fields['media'] = parts;
      }

      final formData = FormData.fromMap(fields);

      final response = await dio.patch(
        '${ApiConstants.apiBASEURL}/api/posts/$postId',
        data: formData,
        options: DioFactory.uploadOptions,
      );

      final post = Post.fromJson(response.data as Map<String, dynamic>);
      return ApiResult.success(post);
    } catch (e) {
      return ApiResult.failure(ApiErrorHandler.handle(e));
    } finally {
      await prepared?.dispose();
    }
  }
}
