import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:riff/core/camera/device_gallery.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/generated/l10n.dart';

/// The strip of recent photos that sits inside the camera, above the shutter,
/// and along the bottom of a new post.
///
/// There is no chooser before the camera: opening the camera *is* opening the
/// picker, and this is the half of it that shows what is already on the phone.
/// Tapping a thumbnail returns it; "All" opens the full grid.
class GalleryStrip extends StatefulWidget {
  const GalleryStrip({
    super.key,
    required this.allowVideo,
    required this.onPicked,
    this.leading,
    this.onExpand,
  });

  final bool allowVideo;
  final ValueChanged<AssetEntity> onPicked;

  /// A tile before the photos, which stays in place while they scroll.
  final Widget? leading;

  /// Opens the whole library. Null hides the "All" tile.
  final VoidCallback? onExpand;

  @override
  State<GalleryStrip> createState() => _GalleryStripState();
}

class _GalleryStripState extends State<GalleryStrip>
    with WidgetsBindingObserver {
  List<AssetEntity> _assets = const [];
  GalleryAccess _access = GalleryAccess.denied;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load(DeviceGallery.requestAccess);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back from Settings with access granted, or with a photo just taken.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_loading) {
      _load(DeviceGallery.currentAccess);
    }
  }

  Future<void> _load(Future<GalleryAccess> Function() check) async {
    var access = GalleryAccess.denied;
    var assets = const <AssetEntity>[];
    try {
      access = await check();
      if (access != GalleryAccess.denied) {
        // A new reader each time: it remembers the album, and a remembered
        // album does not know about photos taken since.
        assets = await DeviceGallery(
          pageSize: 24,
        ).load(page: 0, allowVideo: widget.allowVideo);
      }
    } catch (_) {
      // A library that can't be read is offered the way a refused one is.
    }
    if (!mounted) return;
    setState(() {
      _access = access;
      _assets = assets;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    // A fixed height whatever the state, so the shutter never moves as the
    // library finishes loading. Controls that shift under a thumb are how a
    // tap lands on the wrong thing.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_access == GalleryAccess.limited)
          _Notice(
            text: s.limitedPhotosNotice,
            action: s.changeSelection,
            onTap: () async {
              await DeviceGallery.presentLimitedSelection();
              if (mounted) await _load(DeviceGallery.currentAccess);
            },
          ),
        SizedBox(
          height: 64.r,
          child: Row(
            children: [
              if (widget.leading != null) ...[
                SizedBox(width: 16.w),
                widget.leading!,
              ],
              Expanded(
                child: _loading
                    ? const Center(child: RiffSpinner(size: 20))
                    : _access == GalleryAccess.denied
                    ? _Notice(
                        text: s.galleryPermissionNeeded,
                        action: s.openSettings,
                        onTap: openAppSettings,
                      )
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsetsDirectional.only(
                          start: widget.leading == null ? 16.w : 6.w,
                          end: 6.w,
                        ),
                        itemCount: _assets.length,
                        separatorBuilder: (_, _) => SizedBox(width: 6.w),
                        itemBuilder: (_, i) => GalleryThumb(
                          key: ValueKey(_assets[i].id),
                          asset: _assets[i],
                          edge: 64.r,
                          onTap: () => widget.onPicked(_assets[i]),
                        ),
                      ),
              ),
              if (widget.onExpand != null &&
                  _access != GalleryAccess.denied) ...[
                StripTile(
                  label: s.allPhotos,
                  color: p.raised,
                  onTap: widget.onExpand!,
                  child: Text(
                    s.allPhotos,
                    style: RiffText.s14.copyWith(color: p.text),
                  ),
                ),
                SizedBox(width: 16.w),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A square button the size of the strip's photos.
class StripTile extends StatelessWidget {
  const StripTile({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    required this.child,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: color,
      borderRadius: BorderRadius.circular(14.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 64.r,
          child: Center(child: child),
        ),
      ),
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.text,
    required this.action,
    required this.onTap,
  });

  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: RiffText.s13.copyWith(color: RiffPalette.of(context).muted),
          ),
        ),
        SizedBox(width: 10.w),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 150.w),
          child: RiffButton(
            label: action,
            kind: RiffButtonKind.quiet,
            small: true,
            onPressed: onTap,
          ),
        ),
      ],
    ),
  );
}

/// One gallery cell: the thumbnail, a video's length, and in a multi-select
/// its place in the selection.
class GalleryThumb extends StatefulWidget {
  const GalleryThumb({
    super.key,
    required this.asset,
    required this.edge,
    required this.onTap,
    this.selectable = false,
    this.selectionIndex,
    this.radius = 14,
  });

  final AssetEntity asset;
  final double edge;
  final VoidCallback onTap;
  final bool selectable;
  final double radius;

  /// 1-based position in the current selection, or null when unselected.
  final int? selectionIndex;

  @override
  State<GalleryThumb> createState() => _GalleryThumbState();
}

class _GalleryThumbState extends State<GalleryThumb> {
  // Held here so that selecting something does not read every picture again.
  late final Future<Uint8List?> _picture = DeviceGallery.thumbnail(
    widget.asset,
    200,
  );

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final seconds = widget.asset.duration;
    final isVideo = widget.asset.type == AssetType.video;
    final index = widget.selectionIndex;
    final length =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

    return Semantics(
      button: true,
      selected: index != null,
      label: isVideo ? s.galleryVideoItem(length) : s.galleryPhotoItem,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: widget.onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius.r),
          child: SizedBox.square(
            dimension: widget.edge,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FutureBuilder<Uint8List?>(
                  future: _picture,
                  builder: (_, snapshot) => snapshot.data == null
                      ? ColoredBox(color: p.raised)
                      : Image.memory(snapshot.data!, fit: BoxFit.cover),
                ),
                if (index != null) const ColoredBox(color: Color(0x59000000)),
                if (isVideo)
                  PositionedDirectional(
                    start: 5,
                    bottom: 5,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xB3000000),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        length,
                        style: RiffText.s12.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                if (widget.selectable)
                  PositionedDirectional(
                    end: 5,
                    top: 5,
                    child: Container(
                      width: 24.r,
                      height: 24.r,
                      decoration: BoxDecoration(
                        color: index == null
                            ? const Color(0x59000000)
                            : RiffPalette.accent,
                        shape: BoxShape.circle,
                        border: index == null
                            ? Border.all(color: Colors.white, width: 1.5)
                            : null,
                      ),
                      child: Center(
                        // A number, not just a tint: colour alone must not be
                        // the only thing carrying "selected", and the order
                        // is the order they will be posted in.
                        child: index == null
                            ? null
                            : Text(
                                '$index',
                                textScaler: TextScaler.noScaling,
                                style: RiffText.s13.copyWith(
                                  color: RiffPalette.ink,
                                ),
                              ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The full-library grid, shown when the strip's "All" tile is tapped.
///
/// Returns the chosen assets, or null when dismissed. With [maxSelection] of 1
/// a tap returns immediately; above that, taps accumulate and a confirm button
/// appears. A post takes up to ten images, and asking for them one at a time
/// would be worse than the picker this replaced.
class GalleryGridSheet extends StatefulWidget {
  const GalleryGridSheet({
    super.key,
    required this.allowVideo,
    required this.maxSelection,
  });

  final bool allowVideo;
  final int maxSelection;

  static Future<List<AssetEntity>?> show(
    BuildContext context, {
    required bool allowVideo,
    required int maxSelection,
  }) {
    return showModalBottomSheet<List<AssetEntity>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: RiffPalette.of(context).surface,
      barrierColor: RiffPalette.scrim,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) =>
          GalleryGridSheet(allowVideo: allowVideo, maxSelection: maxSelection),
    );
  }

  @override
  State<GalleryGridSheet> createState() => _GalleryGridSheetState();
}

class _GalleryGridSheetState extends State<GalleryGridSheet> {
  final _gallery = DeviceGallery();
  final List<AssetEntity> _assets = [];
  final List<AssetEntity> _selected = [];

  int _page = 0;
  bool _loading = true;
  bool _exhausted = false;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  // Listens to the grid itself: it is driven by the sheet's own controller, so
  // a listener on a controller of ours never fired and the grid stopped at
  // page 0.
  bool _onScroll(ScrollNotification n) {
    if (_loading || _exhausted) return false;
    // Fetch the next page before the user reaches the end, so scrolling does
    // not stall on a library of thousands.
    if (n.metrics.extentAfter < 600) _loadMore();
    return false;
  }

  Future<void> _loadMore() async {
    setState(() => _loading = true);
    final page = await _gallery.load(
      page: _page,
      allowVideo: widget.allowVideo,
    );
    if (!mounted) return;
    setState(() {
      _assets.addAll(page);
      _exhausted = page.isEmpty;
      _page++;
      _loading = false;
    });
  }

  void _toggle(AssetEntity asset) {
    if (widget.maxSelection <= 1) {
      Navigator.pop(context, [asset]);
      return;
    }
    setState(() {
      if (_selected.contains(asset)) {
        _selected.remove(asset);
      } else if (_selected.length < widget.maxSelection) {
        _selected.add(asset);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final multi = widget.maxSelection > 1;
    final p = RiffPalette.of(context);
    final s = S.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, sheetScroll) => Column(
        children: [
          Container(
            width: 38.w,
            height: 4,
            margin: EdgeInsets.only(top: 10.h),
            decoration: BoxDecoration(
              color: p.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(
            constraints: BoxConstraints(minHeight: 60.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.allPhotos,
                    style: RiffText.s18.copyWith(color: p.text),
                  ),
                ),
                if (multi && _selected.isNotEmpty)
                  RiffButton(
                    label: s.addSelected(_selected.length),
                    small: true,
                    onPressed: () => Navigator.pop(context, _selected),
                  ),
              ],
            ),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: GridView.builder(
                controller: sheetScroll,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                ),
                itemCount: _assets.length,
                itemBuilder: (context, i) {
                  final asset = _assets[i];
                  final index = _selected.indexOf(asset);
                  return GalleryThumb(
                    key: ValueKey(asset.id),
                    asset: asset,
                    edge: 120.w,
                    radius: 0,
                    selectable: multi,
                    selectionIndex: multi && index >= 0 ? index + 1 : null,
                    onTap: () => _toggle(asset),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
