import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:riff/core/camera/camera_capture.dart';
import 'package:riff/core/camera/device_gallery.dart';
import 'package:riff/core/camera/gallery_panel.dart';
import 'package:riff/core/camera/riff_camera_screen.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/utils/media_limits.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_media.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// How many photos and videos one post holds.
const kMaxPostMedia = 10;

/// Writing a post, whether new or being edited: the words, the photos and
/// videos, and the phone's recent ones along the bottom.
class PostForm extends StatefulWidget {
  const PostForm({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.content,
    required this.hint,
    required this.onCancel,
    required this.onSubmit,
    this.busy = false,
    this.about,
    this.media = const [],
    this.onAdd,
    this.onRemove,
  });

  final String title;
  final String actionLabel;
  final TextEditingController content;
  final String hint;
  final VoidCallback onCancel;

  /// Called only once something has been written.
  final VoidCallback onSubmit;
  final bool busy;

  /// What the post is about, such as the song or post being shared.
  final Widget? about;

  /// A [File] still on the phone, or the address of one already posted.
  final List<Object> media;

  /// Null when this post can't carry media of its own.
  final ValueChanged<List<File>>? onAdd;
  final ValueChanged<int>? onRemove;

  @override
  State<PostForm> createState() => _PostFormState();
}

class _PostFormState extends State<PostForm> {
  String _myId = '';
  String? _myPhoto;

  @override
  void initState() {
    super.initState();
    _loadMe();
  }

  Future<void> _loadMe() async {
    final id = await SharedPrefHelper.getString(SharedPrefKeys.userId);
    final photo = await SharedPrefHelper.getString(
      SharedPrefKeys.userProfileImage,
    );
    if (!mounted) return;
    setState(() {
      _myId = id ?? '';
      _myPhoto = photo;
    });
  }

  int get _room => kMaxPostMedia - widget.media.length;

  bool _hasRoom() {
    if (_room > 0) return true;
    showRiffSnack(context, S.of(context).maximumFilesAllowed(kMaxPostMedia));
    return false;
  }

  Future<void> _openCamera() async {
    if (!_hasRoom()) return;
    final shots = await RiffCameraScreen.open(
      context,
      maxVideoDuration: kMaxPostVideoDuration,
      maxSelection: _room,
    );
    if (shots != null) _add(shots);
  }

  Future<void> _pick(AssetEntity asset) async {
    if (!_hasRoom()) return;
    final picked = await DeviceGallery.materialize(asset);
    if (!mounted) return;
    if (picked == null) {
      showRiffSnack(context, S.of(context).galleryItemUnavailable);
    } else {
      _add([picked]);
    }
  }

  void _add(List<CameraCapture> shots) {
    if (!mounted) return;
    if (shots.any((shot) => shot.isTooLong)) {
      showRiffSnack(context, S.of(context).videoTooLarge);
    }
    final files = [
      for (final shot in shots)
        if (!shot.isTooLong) shot.file,
    ].take(_room).toList();
    if (files.isNotEmpty) widget.onAdd!(files);
  }

  void _submit() {
    if (widget.content.text.trim().isEmpty) {
      showRiffSnack(context, S.of(context).pleaseEnterContentBeforePosting);
      return;
    }
    FocusScope.of(context).unfocus();
    widget.onSubmit();
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final takesMedia = widget.onAdd != null;
    return Scaffold(
      backgroundColor: p.background,
      body: RiffColumn(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                height: 60,
                padding: EdgeInsetsDirectional.only(start: 8.w, end: 16.w),
                child: NavigationToolbar(
                  leading: Center(
                    widthFactor: 1,
                    child: TextButton(
                      onPressed: widget.onCancel,
                      child: Text(
                        s.cancelBtn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RiffText.s15.copyWith(color: p.muted),
                      ),
                    ),
                  ),
                  middle: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RiffText.s18.copyWith(color: p.text),
                  ),
                  trailing: ValueListenableBuilder(
                    valueListenable: widget.content,
                    builder: (_, value, _) => RiffButton(
                      label: widget.actionLabel,
                      small: true,
                      loading: widget.busy,
                      onPressed:
                          value.text.trim().isEmpty && widget.media.isEmpty
                          ? null
                          : _submit,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.all(16.r),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RiffAvatar(seed: _myId, imageUrl: _myPhoto),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: TextField(
                            controller: widget.content,
                            minLines: 2,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            textCapitalization: TextCapitalization.sentences,
                            style: RiffText.s18.copyWith(color: p.text),
                            cursorColor: p.accentText,
                            decoration: InputDecoration(
                              hintText: widget.hint,
                              hintMaxLines: 3,
                              hintStyle: RiffText.s18.copyWith(color: p.muted),
                              isDense: true,
                              filled: false,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 8.h,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (widget.about != null) ...[
                      SizedBox(height: 14.h),
                      widget.about!,
                    ],
                    if (widget.media.isNotEmpty) ...[
                      SizedBox(height: 14.h),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        crossAxisCount: 3,
                        mainAxisSpacing: 8.r,
                        crossAxisSpacing: 8.r,
                        children: [
                          for (final (i, item) in widget.media.indexed)
                            _MediaCell(
                              key: ValueKey(item is File ? item.path : item),
                              item: item,
                              onRemove: () => widget.onRemove!(i),
                            ),
                          if (takesMedia && _room > 0)
                            _AddMore(onTap: () => unawaited(_openCamera())),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (takesMedia) ...[
                SizedBox(height: 8.h),
                GalleryStrip(
                  allowVideo: true,
                  onPicked: _pick,
                  leading: StripTile(
                    label: s.openCameraLabel,
                    color: RiffPalette.accent,
                    onTap: () => unawaited(_openCamera()),
                    child: RiffIcon(
                      RiffIcons.camera,
                      size: 24.r,
                      color: RiffPalette.ink,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      s.videosUpToMinutes(
                        '${kMaxGalleryVideoDuration.inMinutes}',
                      ),
                      style: RiffText.s12.copyWith(color: p.muted),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaCell extends StatelessWidget {
  const _MediaCell({super.key, required this.item, required this.onRemove});

  final Object item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final file = item is File ? item as File : null;
    final isVideo = isVideoUrl(file?.path ?? item as String);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // What shows while a large photo is still being read.
          ColoredBox(color: RiffPalette.of(context).surface),
          if (file == null)
            PostMedia(item as String)
          else if (isVideo)
            ColoredBox(color: RiffPalette.dark.surface)
          else
            // A photo from the phone is some twelve megapixels, and ten of
            // them at full size is more memory than some phones will give.
            Image.file(
              file,
              fit: BoxFit.cover,
              cacheWidth: 400,
              errorBuilder: (context, _, _) =>
                  ColoredBox(color: RiffPalette.of(context).surface),
            ),
          if (isVideo) const PlayMark(size: 36),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Semantics(
              button: true,
              label: S.of(context).removeMediaLabel,
              child: GestureDetector(
                onTap: onRemove,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.all(6.r),
                  child: Container(
                    width: 28.r,
                    height: 28.r,
                    decoration: const BoxDecoration(
                      color: RiffPalette.ink,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: RiffIcon(
                        RiffIcons.close,
                        size: 16.r,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddMore extends StatelessWidget {
  const _AddMore({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.all(6.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: p.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RiffIcon(RiffIcons.plus, size: 22.r, color: p.muted),
              Flexible(
                child: Text(
                  S.of(context).addMore,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: RiffText.s13.copyWith(color: p.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
