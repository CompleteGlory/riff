import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/networks/api_error_handler.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/add_post/logic/cubit/update_post_cubit.dart';
import 'package:riff/features/home/add_post/logic/cubit/update_post_state.dart';
import 'package:riff/features/home/add_post/ui/widgets/post_form.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/shared_post_card.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/features/home/feed/logic/cubit/feed/feed_cubit.dart';
import 'package:riff/generated/l10n.dart';

/// Editing a post's words, photos and videos.
class UpdatePostScreen extends StatefulWidget {
  const UpdatePostScreen({super.key, required this.post});

  final Post post;

  @override
  State<UpdatePostScreen> createState() => _UpdatePostScreenState();
}

class _UpdatePostScreenState extends State<UpdatePostScreen> {
  late final _content = TextEditingController(text: widget.post.content);

  /// What the post already has, as addresses, then anything added, as files.
  late final List<Object> _media = [...?widget.post.media];

  /// A share only has a caption: the photos belong to the post it quotes.
  bool get _isShare =>
      widget.post.originalPost != null ||
      widget.post.originalPostDeleted == true;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  void _submit() {
    final files = _media.whereType<File>().toList();
    context.read<UpdatePostCubit>().updatePost(
      postId: widget.post.id.toString(),
      content: _content.text.trim(),
      keepMedia: _media.whereType<String>().toList(),
      newFiles: files.isEmpty ? null : files,
    );
  }

  void _onState(BuildContext context, UpdatePostState state) {
    final s = S.of(context);
    state.whenOrNull<void>(
      success: (_) {
        // The mounted feed has its own cubit, so it is told rather than
        // resolved: resolving one builds a new one that nobody is showing.
        FeedCubit.requestRefresh();
        showRiffSnack(
          context,
          s.postUpdatedSuccessfully,
          icon: RiffIcons.check,
        );
        Navigator.pop(context);
      },
      failure: (error) => showRiffSnack(
        context,
        error.isTooLarge
            ? s.videoTooLarge
            : error.errors?.firstOrNull?.message ?? s.failedToUpdatePost,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final original = widget.post.originalPost;
    return BlocConsumer<UpdatePostCubit, UpdatePostState>(
      listener: _onState,
      builder: (context, state) => PostForm(
        title: s.editPostOption,
        actionLabel: s.updateBtn,
        content: _content,
        hint: _isShare ? s.addCaptionToShare : s.shareYourMusicRiff,
        busy: state.maybeWhen(loading: () => true, orElse: () => false),
        onCancel: () => Navigator.pop(context),
        onSubmit: _submit,
        about: original == null ? null : SharedPostCard(originalPost: original),
        media: _isShare ? const [] : _media,
        onAdd: _isShare
            ? null
            : (files) => setState(() => _media.addAll(files)),
        onRemove: (i) => setState(() => _media.removeAt(i)),
      ),
    );
  }
}
