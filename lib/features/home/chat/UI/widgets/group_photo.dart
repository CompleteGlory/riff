import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/generated/l10n.dart';

/// A group's photo at the top of the new-group and group-info screens.
class GroupPhoto extends StatelessWidget {
  const GroupPhoto({
    super.key,
    this.image,
    this.imageUrl,
    this.exists = false,
    this.isUploading = false,
    this.onTap,
  });

  /// A photo picked on this device, shown before the server has it.
  final ImageProvider? image;
  final String? imageUrl;

  /// Whether the group has been created. Until then an empty photo is an
  /// invitation to add one rather than the group's stand-in picture.
  final bool exists;
  final bool isUploading;

  /// Changes the photo. Null for someone who may only look.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final isEmpty = image == null && !exists;
    return Semantics(
      button: onTap != null,
      label: onTap == null ? null : S.of(context).changePhoto,
      child: GestureDetector(
        onTap: isUploading ? null : onTap,
        child: SizedBox.square(
          dimension: 104.r,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (isEmpty)
                Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.surface,
                    shape: BoxShape.circle,
                  ),
                  child: RiffIcon(
                    RiffIcons.addPhoto,
                    size: 34.r,
                    color: p.text,
                  ),
                )
              else
                RiffAvatar(
                  seed: '',
                  image: image,
                  imageUrl: imageUrl,
                  isGroup: true,
                  size: 104,
                ),
              if (isUploading)
                Container(
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: RiffPalette.scrim,
                    shape: BoxShape.circle,
                  ),
                  child: const RiffSpinner(size: 30, color: RiffPalette.accent),
                )
              else if (onTap != null)
                PositionedDirectional(
                  end: -2,
                  bottom: -2,
                  child: Container(
                    width: 36.r,
                    height: 36.r,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: RiffPalette.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: p.background, width: 3),
                    ),
                    child: RiffIcon(
                      isEmpty ? RiffIcons.plus : RiffIcons.camera,
                      size: 18.r,
                      color: RiffPalette.ink,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
