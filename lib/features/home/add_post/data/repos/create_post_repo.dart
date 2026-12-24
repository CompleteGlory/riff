import 'dart:io';
import 'package:dio/dio.dart';
import 'package:riff/core/media/video_compressor.dart';
import 'package:riff/core/networks/api_constants.dart';
import 'package:riff/core/networks/api_error_handler.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/networks/api_services.dart';
import 'package:riff/core/networks/dio_factory.dart';
import 'package:riff/features/home/add_post/data/models/create_post_request_model.dart';
import 'package:riff/features/home/feed/data/models/post.dart';

class CreatePostRepo {
  final ApiService _apiService;
  final VideoCompressor _videoCompressor;

  CreatePostRepo(this._apiService, {VideoCompressor? videoCompressor})
      : _videoCompressor = videoCompressor ?? VideoCompressor();

  /// Share of the progress bar given to compressing, when there is any to do.
  static const _compressShare = 0.4;

  Future<ApiResult<Post>> createPost(
    CreatePostRequestModel requestModel, {
    List<File>? mediaFiles,
    void Function(double progress)? onProgress,
  }) async {
    PreparedUpload? prepared;
    try {
      if (mediaFiles != null && mediaFiles.isNotEmpty) {
        final dio = DioFactory.dio!;
        prepared = await _videoCompressor.prepare(
          mediaFiles,
          onProgress: (f) => onProgress?.call(f * _compressShare),
        );
        final offset = prepared.didCompress ? _compressShare : 0.0;
        final parts = await Future.wait(
          prepared.files.map(
            (f) => MultipartFile.fromFile(
              f.path,
              filename: f.path.split('/').last,
            ),
          ),
        );
        final formData = FormData.fromMap({
          'content': requestModel.content,
          'media': parts,
          if (requestModel.sourceUrl != null) 'source_url': requestModel.sourceUrl,
          if (requestModel.sourcePlatform != null) 'source_platform': requestModel.sourcePlatform,
        });
        final response = await dio.post(
          '${ApiConstants.apiBASEURL}/api/posts',
          data: formData,
          options: DioFactory.uploadOptions,
          onSendProgress: (sent, total) {
            if (total > 0) {
              onProgress?.call(offset + (1 - offset) * sent / total);
            }
          },
        );
        final post = Post.fromJson(response.data as Map<String, dynamic>);
        return ApiResult.success(post);
      } else {
        final response = await _apiService.createPost(requestModel);
        return ApiResult.success(response);
      }
    } catch (e) {
      return ApiResult.failure(ApiErrorHandler.handle(e));
    } finally {
      await prepared?.dispose();
    }
  }
}
