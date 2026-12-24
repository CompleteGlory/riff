import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:photo_manager/photo_manager.dart';

import 'package:riff/core/camera/camera_capture.dart';
import 'package:riff/core/camera/device_gallery.dart';
import 'package:riff/core/camera/gallery_panel.dart';
import 'package:riff/core/themes/app_theme.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/generated/l10n.dart';

/// The in-app camera: live preview, stills, and video with a hard duration cap.
///
/// Replaces handing the user off to the system camera app through
/// `image_picker`, which gave no control over how long a video could be, no
/// way to show the limit while recording, and a different look on every
/// device. Recording here stops itself at [maxVideoDuration], so a clip that
/// the server would reject can no longer be produced in the first place.
///
/// It is also the picker. There is no chooser before it: recent photos sit in
/// a strip above the shutter and "All" opens the full library, so reaching
/// something already on the phone costs one tap rather than a sheet, a
/// decision and then a system picker.
///
/// Push it and await the result:
/// ```dart
/// final shots = await RiffCameraScreen.open(context, maxVideoDuration: ...);
/// ```
/// Returns null when the user backs out or denies permission, and otherwise a
/// non-empty list — one item for a capture, up to [maxSelection] from the
/// gallery.
class RiffCameraScreen extends StatefulWidget {
  const RiffCameraScreen({
    super.key,
    required this.maxVideoDuration,
    this.allowVideo = true,
    this.maxSelection = 1,
  });

  /// Recording stops itself here. Callers pass their own ceiling — a chat clip
  /// is shorter than a post's — so the limit shown on screen is always the one
  /// that will actually be enforced.
  final Duration maxVideoDuration;

  /// False for surfaces that only accept a still, such as a profile or group
  /// photo. The mode switch is then hidden rather than shown-and-rejected.
  final bool allowVideo;

  /// How many gallery items may be taken at once. A post accepts up to ten,
  /// so asking for them one at a time would be worse than the multi-select
  /// picker this replaced. A capture is always a single item.
  final int maxSelection;

  static Future<List<CameraCapture>?> open(
    BuildContext context, {
    required Duration maxVideoDuration,
    bool allowVideo = true,
    int maxSelection = 1,
  }) {
    return Navigator.of(context).push<List<CameraCapture>>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => RiffCameraScreen(
          maxVideoDuration: maxVideoDuration,
          allowVideo: allowVideo,
          maxSelection: maxSelection,
        ),
      ),
    );
  }

  @override
  State<RiffCameraScreen> createState() => _RiffCameraScreenState();
}

class _RiffCameraScreenState extends State<RiffCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;

  /// Null until we know; distinguishes "still asking" from "denied".
  bool? _permitted;
  String? _fatalError;

  CameraMode _mode = CameraMode.photo;
  FlashMode _flash = FlashMode.off;
  bool _isRecording = false;
  bool _isBusy = false;
  bool _isStarting = false;

  /// Whether clips can have sound. Refusing the microphone costs the sound,
  /// not the whole camera.
  bool _canHear = false;

  /// Elapsed recording time, published on its own so the timer and the
  /// progress ring can repaint without rebuilding the preview underneath
  /// them. Rebuilding the whole tree ten times a second to move a countdown
  /// is the standard way a camera preview starts dropping frames.
  final ValueNotifier<Duration> _elapsed = ValueNotifier(Duration.zero);
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _elapsed.dispose();
    _controller?.dispose();
    super.dispose();
  }

  /// The camera is an exclusive resource: holding it while backgrounded keeps
  /// it from other apps and, on Android, the OS may revoke it and leave the
  /// controller pointing at nothing. Release on pause, rebuild on resume.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final controller = _controller;
      if (controller == null) return;
      if (_isRecording) {
        // Hands the clip back and closes the screen, which releases it.
        unawaited(_stopRecording());
        return;
      }
      setState(() => _controller = null);
      unawaited(controller.dispose());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_resume());
    }
  }

  Future<void> _resume() async {
    // Asked for again after a refusal too: the way back from Settings, where
    // the user has just turned it on.
    if (_permitted == false && await Permission.camera.isGranted && mounted) {
      _canHear = await Permission.microphone.isGranted;
      if (mounted) setState(() => _permitted = true);
    }
    if (mounted && _permitted == true && _controller == null) {
      await _initController();
    }
  }

  // ── Setup ────────────────────────────────────────────────────────────────

  Future<void> _start() async {
    // Video needs the microphone too, and asking for both at once means one
    // interruption rather than two. A still-only camera never asks for audio
    // it will not record.
    final wanted = <Permission>[
      Permission.camera,
      if (widget.allowVideo) Permission.microphone,
    ];
    final results = await wanted.request();
    if (!mounted) return;
    final camera = results[Permission.camera];
    if (camera?.isGranted != true) {
      setState(() => _permitted = false);
      return;
    }
    _canHear = results[Permission.microphone]?.isGranted ?? false;
    setState(() => _permitted = true);
    await _initController();
  }

  Future<void> _initController() async {
    // A permission prompt pauses and resumes the app, so the resume would
    // otherwise start a second camera on top of the first.
    if (_isStarting) return;
    _isStarting = true;
    try {
      if (_cameras.isEmpty) _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) {
          setState(() => _fatalError = S.of(context).cameraUnavailable);
        }
        return;
      }

      final controller = CameraController(
        _cameras[_cameraIndex],
        // High rather than max: a 4K still from a modern sensor is tens of
        // megabytes, and everything here is bound for a 1080-wide feed.
        ResolutionPreset.high,
        enableAudio: widget.allowVideo && _canHear,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await controller.initialize();
      await controller.setFlashMode(_flash);

      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _fatalError = null;
      });
    } on CameraException catch (e) {
      if (mounted) {
        setState(
          () => _fatalError = e.description ?? S.of(context).cameraUnavailable,
        );
      }
    } finally {
      _isStarting = false;
    }
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<void> _flip() async {
    if (_cameras.length < 2 || _isRecording || _isBusy) return;
    setState(() {
      _cameraIndex = (_cameraIndex + 1) % _cameras.length;
      _controller = null;
    });
    await _initController();
  }

  Future<void> _cycleFlash() async {
    final controller = _controller;
    if (controller == null) return;
    const order = [FlashMode.off, FlashMode.auto, FlashMode.torch];
    final next = order[(order.indexOf(_flash) + 1) % order.length];
    try {
      await controller.setFlashMode(next);
      if (mounted) setState(() => _flash = next);
    } on CameraException {
      // Front cameras frequently have no flash. Saying nothing is right: the
      // control simply does not change, and an error toast for a hardware
      // feature the user did not ask about is noise.
    }
  }

  Future<void> _takePhoto() async {
    final controller = _controller;
    if (controller == null || _isBusy || _isRecording) return;
    setState(() => _isBusy = true);
    try {
      final shot = await controller.takePicture();
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      Navigator.of(
        context,
      ).pop([CameraCapture(file: File(shot.path), isVideo: false)]);
    } on CameraException catch (e) {
      if (mounted) {
        setState(() => _isBusy = false);
        _complain(e.description ?? S.of(context).cameraCaptureFailed);
      }
    }
  }

  Future<void> _startRecording() async {
    final controller = _controller;
    if (controller == null || _isBusy || _isRecording || !widget.allowVideo) {
      return;
    }
    try {
      await controller.startVideoRecording();
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _elapsed.value = Duration.zero;
      setState(() => _isRecording = true);

      _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
        _elapsed.value += const Duration(milliseconds: 100);
        // The cap enforces itself. Leaving it to the user to stop in time is
        // what produced clips the server then refused.
        if (_elapsed.value >= widget.maxVideoDuration) {
          unawaited(_stopRecording());
        }
      });
    } on CameraException catch (e) {
      if (mounted) {
        _complain(e.description ?? S.of(context).cameraCaptureFailed);
      }
    }
  }

  Future<void> _stopRecording() async {
    final controller = _controller;
    if (controller == null || !_isRecording) return;
    _ticker?.cancel();
    _ticker = null;
    setState(() {
      _isRecording = false;
      _isBusy = true;
    });
    try {
      final clip = await controller.stopVideoRecording();
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      Navigator.of(
        context,
      ).pop([CameraCapture(file: File(clip.path), isVideo: true)]);
    } on CameraException catch (e) {
      if (mounted) {
        setState(() => _isBusy = false);
        _complain(e.description ?? S.of(context).cameraCaptureFailed);
      }
    }
  }

  /// Tap behaviour depends on the selected mode; holding always records, which
  /// is the gesture people arrive expecting.
  void _onShutterTap() {
    if (_isRecording) {
      unawaited(_stopRecording());
    } else if (_mode == CameraMode.video && widget.allowVideo) {
      unawaited(_startRecording());
    } else {
      unawaited(_takePhoto());
    }
  }

  /// Turns picked assets into files and returns them.
  ///
  /// An asset is not necessarily a file yet: an iCloud photo has to be
  /// downloaded first, and one can fail. Anything that cannot be resolved is
  /// dropped rather than returned as a broken path, and if nothing survives
  /// the user is told instead of being returned to an unchanged screen.
  Future<void> _useAssets(List<AssetEntity> assets) async {
    if (assets.isEmpty) return;
    setState(() => _isBusy = true);

    final resolved = <CameraCapture>[];
    for (final asset in assets) {
      final capture = await DeviceGallery.materialize(asset);
      if (capture != null) resolved.add(capture);
    }

    if (!mounted) return;
    if (resolved.isEmpty) {
      setState(() => _isBusy = false);
      _complain(S.of(context).galleryItemUnavailable);
      return;
    }
    Navigator.of(context).pop(resolved);
  }

  /// [context] is the dark one, so that the sheet is dark too.
  Future<void> _openFullGallery(BuildContext context) async {
    final picked = await GalleryGridSheet.show(
      context,
      allowVideo: widget.allowVideo,
      maxSelection: widget.maxSelection,
    );
    if (picked != null && picked.isNotEmpty) await _useAssets(picked);
  }

  void _complain(String message) => showRiffSnack(context, message);

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Dark in both themes: it sits around a live preview whose colours are
    // unknown, and a pale frame would tint how the shot looks.
    return Theme(
      data: darkTheme(),
      child: Scaffold(
        backgroundColor: RiffPalette.dark.background,
        body: Builder(
          builder: (context) => SafeArea(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(child: _buildPreview(context)),
                SizedBox(height: 14.h),
                // Kept in place while recording, so the preview and the
                // shutter do not move under the thumb.
                Visibility(
                  visible: !_isRecording,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: GalleryStrip(
                    allowVideo: widget.allowVideo,
                    onPicked: (asset) => _useAssets([asset]),
                    onExpand: () => _openFullGallery(context),
                  ),
                ),
                if (_hasCamera) _buildControls(context),
                SizedBox(height: 14.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _hasCamera => _permitted == true && _fatalError == null;

  Widget _buildPreview(BuildContext context) {
    final s = S.of(context);
    if (_permitted == false) {
      return Center(
        child: SingleChildScrollView(
          child: RiffEmptyState(
            art: RiffArt.guitar,
            title: s.cameraOffTitle,
            body: s.cameraPermissionNeeded,
            // Denied twice on Android means the OS will not ask again, so the
            // only way forward is Settings.
            actionLabel: s.openSettings,
            onAction: openAppSettings,
          ),
        ),
      );
    }
    if (_fatalError != null) {
      return Center(
        child: SingleChildScrollView(
          child: RiffEmptyState(
            art: RiffArt.techno,
            title: s.noCameraTitle,
            body: _fatalError!,
          ),
        ),
      );
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: RiffSpinner());
    }

    // Fill the space without distorting: the sensor's aspect ratio rarely
    // matches it, and letting the preview stretch is the single most obvious
    // sign of a camera built in a hurry.
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.previewSize?.height ?? 1,
            height: controller.value.previewSize?.width ?? 1,
            child: CameraPreview(controller),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final s = S.of(context);
    const p = RiffPalette.dark;
    const blank = SizedBox(width: 48);
    return SizedBox(
      height: 52,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: s.cancelBtn,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: RiffIcon(RiffIcons.close, color: p.text),
          ),
          if (_isRecording)
            _RecordingPill(elapsed: _elapsed)
          else if (_hasCamera)
            IconButton(
              tooltip: _flashLabel,
              onPressed: _cycleFlash,
              icon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RiffIcon(
                    RiffIcons.flash,
                    color: _flash == FlashMode.off
                        ? p.muted
                        : RiffPalette.accent,
                  ),
                  // Three states and one icon: colour alone would not say
                  // which of them is on.
                  if (_flash == FlashMode.auto)
                    Text(
                      'A',
                      style: RiffText.s13.copyWith(color: RiffPalette.accent),
                    ),
                ],
              ),
            ),
          if (_hasCamera && _cameras.length > 1 && !_isRecording)
            IconButton(
              tooltip: s.switchCamera,
              onPressed: _flip,
              icon: RiffIcon(RiffIcons.flip, color: p.text),
            )
          else
            blank,
        ],
      ),
    );
  }

  String get _flashLabel => switch (_flash) {
    FlashMode.off => S.of(context).flashOff,
    FlashMode.auto => S.of(context).flashAuto,
    _ => S.of(context).flashOn,
  };

  Widget _buildControls(BuildContext context) {
    final s = S.of(context);
    return Column(
      children: [
        SizedBox(height: 14.h),
        _Shutter(
          isRecording: _isRecording,
          isBusy: _isBusy,
          mode: _mode,
          elapsed: _elapsed,
          maxDuration: widget.maxVideoDuration,
          label: _isRecording
              ? s.stopRecording
              : _mode == CameraMode.video
              ? s.recordVideo
              : s.takePhoto,
          onTap: _isBusy ? null : _onShutterTap,
          onHoldStart: widget.allowVideo && !_isBusy
              ? () {
                  if (!_isRecording) unawaited(_startRecording());
                }
              : null,
          onHoldEnd: () {
            if (_isRecording) unawaited(_stopRecording());
          },
        ),
        SizedBox(height: 12.h),
        if (widget.allowVideo)
          // Photo or video as an explicit choice. Holding the shutter records
          // too, but a sustained press must not be the only way to.
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: 40.h),
            child: _isRecording
                ? Center(
                    child: Text(
                      s.releaseToStop,
                      style: RiffText.s13.copyWith(
                        color: RiffPalette.dark.muted,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final (mode, label) in [
                        (CameraMode.photo, s.photoMode),
                        (CameraMode.video, s.videoMode),
                      ])
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: RiffChip(
                            label: label,
                            selected: _mode == mode,
                            onTap: () => setState(() => _mode = mode),
                          ),
                        ),
                    ],
                  ),
          ),
      ],
    );
  }
}

// ── Pieces ─────────────────────────────────────────────────────────────────

/// The shutter, with a ring that fills as the recording approaches its limit.
class _Shutter extends StatelessWidget {
  const _Shutter({
    required this.isRecording,
    required this.isBusy,
    required this.mode,
    required this.elapsed,
    required this.maxDuration,
    required this.label,
    required this.onTap,
    required this.onHoldStart,
    required this.onHoldEnd,
  });

  final bool isRecording;
  final bool isBusy;
  final CameraMode mode;
  final ValueNotifier<Duration> elapsed;
  final Duration maxDuration;
  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onHoldStart;
  final VoidCallback onHoldEnd;

  @override
  Widget build(BuildContext context) {
    final size = 76.w;
    return Semantics(
      button: true,
      enabled: !isBusy,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        onLongPressStart: onHoldStart == null ? null : (_) => onHoldStart!(),
        onLongPressEnd: (_) => onHoldEnd(),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Only this subtree listens to the ticker, so the preview behind
              // it is not rebuilt ten times a second.
              ValueListenableBuilder<Duration>(
                valueListenable: elapsed,
                builder: (context, value, _) {
                  final progress = isRecording && maxDuration.inMilliseconds > 0
                      ? (value.inMilliseconds / maxDuration.inMilliseconds)
                            .clamp(0.0, 1.0)
                      : 0.0;
                  return SizedBox(
                    width: size,
                    height: size,
                    child: CircularProgressIndicator(
                      value: isRecording ? progress : 1,
                      strokeWidth: 4.r,
                      backgroundColor: const Color(0x40FFFFFF),
                      valueColor: AlwaysStoppedAnimation(
                        isRecording ? RiffPalette.danger : Colors.white,
                      ),
                    ),
                  );
                },
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: isRecording ? 30.w : 60.w,
                height: isRecording ? 30.w : 60.w,
                decoration: BoxDecoration(
                  color: isBusy
                      ? RiffPalette.dark.muted
                      : isRecording
                      ? RiffPalette.danger
                      : mode == CameraMode.video
                      ? RiffPalette.danger
                      : Colors.white,
                  borderRadius: BorderRadius.circular(
                    isRecording ? 8.r : 999.r,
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

/// The red dot and elapsed time shown while recording.
class _RecordingPill extends StatelessWidget {
  const _RecordingPill({required this.elapsed});

  final ValueNotifier<Duration> elapsed;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Duration>(
      valueListenable: elapsed,
      builder: (context, value, _) {
        final seconds = value.inSeconds;
        final text =
            '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
        return Semantics(
          liveRegion: true,
          label: S.of(context).recordingElapsed(text),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: RiffPalette.danger,
              borderRadius: BorderRadius.circular(999.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: const BoxDecoration(
                    color: RiffPalette.ink,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  text,
                  style: RiffText.s14.copyWith(color: RiffPalette.ink),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
