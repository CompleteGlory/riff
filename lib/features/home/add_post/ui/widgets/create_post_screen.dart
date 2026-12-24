import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/social/social_platform.dart';
import 'package:riff/core/social/social_platform_labels.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/music_icon.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/features/home/add_post/data/models/create_post_request_model.dart';
import 'package:riff/features/home/add_post/logic/cubit/create_post_cubit.dart';
import 'package:riff/features/home/add_post/logic/cubit/create_post_state.dart';
import 'package:riff/features/home/add_post/ui/widgets/post_form.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/generated/l10n.dart';

class CreatePostScreen extends StatefulWidget {
  /// Optional pre-fill when opened via the share sheet (Instagram / TikTok).
  final String? initialCaption;
  final String? sourceUrl;
  final String? sourcePlatform;

  /// Optional media files shared from another app.
  final List<String>? initialMediaPaths;

  /// Whether to `Navigator.pop` after submitting. True only when this screen is
  /// pushed as its own route (the share flows). When it's the "Create Post" tab
  /// inside HomeLayout, popping would remove HomeLayout itself and show a blank
  /// screen — instead HomeLayout switches to the feed tab on upload start.
  final bool popOnSubmit;

  const CreatePostScreen({
    super.key,
    this.initialCaption,
    this.sourceUrl,
    this.sourcePlatform,
    this.initialMediaPaths,
    this.popOnSubmit = false,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _content = TextEditingController();
  final List<File> _files = [];

  /// The platform this screen was opened from, or null for a plain post.
  SocialPlatform? get _sharedFrom =>
      SocialPlatform.maybeFromKey(widget.sourcePlatform);

  /// Audio platforms share a song's name, which is shown as what the post is
  /// about. The words are left for the user to write.
  bool get _isSong => _sharedFrom?.isAudio ?? false;

  @override
  void initState() {
    super.initState();
    if (!_isSong) _content.text = widget.initialCaption ?? '';
    for (final path in widget.initialMediaPaths ?? const <String>[]) {
      _files.add(
        path.startsWith('content://')
            ? File.fromUri(Uri.parse(path))
            : File(path),
      );
    }
  }

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<CreatePostCubit>().createPost(
      CreatePostRequestModel(
        content: _content.text.trim(),
        sourceUrl: widget.sourceUrl,
        sourcePlatform: widget.sourcePlatform,
      ),
      mediaFiles: _files.isEmpty ? null : List.of(_files),
    );

    // Only pop when this screen was pushed as its own route (share flows).
    // As the tab, popping would remove HomeLayout and leave a blank screen;
    // HomeLayout switches to the feed on upload start instead.
    if (widget.popOnSubmit && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _cancel() {
    if (widget.popOnSubmit) {
      Navigator.maybePop(context);
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<HomeCubit>().changeScreen(0);
  }

  /// The tab stays mounted behind the others, so a post that went out has to
  /// be cleared or it is still here to be posted twice. One that failed stays,
  /// to try again.
  void _onPosted() => setState(() {
    _content.clear();
    _files.clear();
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isShare = widget.sourcePlatform != null;
    return BlocConsumer<CreatePostCubit, CreatePostState>(
      listener: (_, state) => state.whenOrNull<void>(
        success: (_) => widget.popOnSubmit ? null : _onPosted(),
      ),
      builder: (context, state) => PostForm(
        title: s.newPostTitle,
        actionLabel: s.postBtn,
        content: _content,
        hint: isShare ? s.addCaptionToShare : s.shareYourMusicRiff,
        busy: state.maybeWhen(
          loading: () => true,
          uploading: (_) => true,
          orElse: () => false,
        ),
        onCancel: _cancel,
        onSubmit: _submit,
        about: isShare
            ? _SharedFrom(
                platform: _sharedFrom,
                title: _isSong ? widget.initialCaption?.trim() : null,
              )
            : null,
        media: _files,
        onAdd: (files) => setState(() => _files.addAll(files)),
        onRemove: (i) => setState(() => _files.removeAt(i)),
      ),
    );
  }
}

/// Where the link in this post came from.
class _SharedFrom extends StatelessWidget {
  const _SharedFrom({required this.platform, this.title});

  /// Null for a link Riff has no branding for.
  final SocialPlatform? platform;

  /// The song's name, for an audio platform.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final from =
        platform?.sharingFromLabel(context) ?? neutralLinkLabel(context);
    final hasTitle = title != null && title!.isNotEmpty;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Container(
            width: 64.r,
            height: 64.r,
            color: RiffArt.guitar.color,
            padding: EdgeInsets.all(10.r),
            child: MusicIcon(RiffArt.guitar.icon),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasTitle ? title! : from,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RiffText.s15.copyWith(color: p.text),
                  ),
                  if (hasTitle)
                    Text(
                      from,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RiffText.s13.copyWith(color: p.muted),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(width: 10.w),
          RiffIcon(RiffIcons.link, size: 18.r, color: p.muted),
          SizedBox(width: 14.w),
        ],
      ),
    );
  }
}
