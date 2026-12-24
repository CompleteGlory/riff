import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/camera/riff_camera_screen.dart';
import 'package:riff/core/utils/media_limits.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/chat/data/models/chat_models.dart';
import 'package:riff/features/home/chat/logic/cubit/chat_cubit.dart';
import 'package:riff/generated/l10n.dart';

class ChatInputBar extends StatefulWidget {
  final ChatCubit cubit;
  const ChatInputBar({super.key, required this.cubit});

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasText = false;
  Timer? _typingTimer;

  /// The message being rewritten, mirrored from the cubit.
  ///
  /// "Edit" is tapped in the long-press sheet, nowhere near the composer, so
  /// the cubit owns the flag and this bar follows it rather than being told
  /// directly.
  ChatMessage? _editing;

  /// The message being quoted, mirrored from the cubit for the same reason as
  /// [_editing] — "Reply" is tapped on the bubble, not here.
  ChatMessage? _replyingTo;
  StreamSubscription<ChatState>? _stateSub;

  // Recording
  final _audioRecorder = AudioRecorder();
  bool _isRecording = false;

  /// True while the recording is held mid-take. The file stays open and
  /// resuming appends to it, so the result is one continuous voice note rather
  /// than several the user would have to send separately.
  bool _isPaused = false;
  Duration _recordDuration = Duration.zero;
  Timer? _recordTimer;

  /// How loud the last moments of the recording were, 0 to 1, oldest first.
  /// Its own notifier so the bars don't rebuild the whole bar ten times a
  /// second.
  final _levels = ValueNotifier<List<double>>(const []);
  StreamSubscription<Amplitude>? _levelSub;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _syncEditing(widget.cubit.state);
    _stateSub = widget.cubit.stream.listen(_syncEditing);
  }

  /// Opens or closes edit mode to match the cubit.
  ///
  /// Only acts on a *change* of which message is being edited: the cubit emits
  /// on every incoming message and read receipt, and reloading the field on
  /// each of those would wipe out whatever the user had typed since.
  void _syncEditing(ChatState state) {
    final replying = state is ChatLoaded ? state.replyingTo : null;
    if (replying?.id != _replyingTo?.id) {
      setState(() => _replyingTo = replying);
      // Starting a reply focuses the field but leaves whatever is typed
      // alone — a half-written message shouldn't be lost to answering someone.
      if (replying != null) _focusNode.requestFocus();
    }

    final editing = state is ChatLoaded ? state.editingMessage : null;
    if (editing?.id == _editing?.id) return;
    setState(() => _editing = editing);
    if (editing != null) {
      _controller.text = editing.content ?? '';
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
      _focusNode.requestFocus();
    } else {
      _controller.clear();
    }
  }

  void _cancelEdit() {
    // The cubit clearing it is what drives _syncEditing to reset the field.
    widget.cubit.cancelEditing();
  }

  Future<void> _submitEdit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final ok = await widget.cubit.submitEdit(text);
    if (!ok && mounted) {
      showRiffSnack(context, S.of(context).messageEditFailed);
    }
  }

  void _onTextChanged() {
    final has = _controller.text.trim().isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);

    // Rewriting an existing message isn't "typing" — the other side sees no
    // indicator for it, since nothing new is on its way to them.
    if (_editing != null) return;

    if (has) {
      widget.cubit.startTyping();
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 3), () {
        widget.cubit.stopTyping();
      });
    } else {
      _typingTimer?.cancel();
      widget.cubit.stopTyping();
    }
  }

  Future<void> _sendText() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    _typingTimer?.cancel();
    widget.cubit.stopTyping();

    // The bubble is already on screen, dimmed, and turns into a tappable
    // "not sent · retry" if this fails — so the composer stays cleared. Putting
    // the text back (what this used to do) would leave the user with the same
    // message in two places.
    await widget.cubit.sendText(text);
  }

  Future<void> _openCamera() async {
    final shots = await RiffCameraScreen.open(
      context,
      maxVideoDuration: kMaxChatVideoDuration,
    );
    if (shots == null || shots.isEmpty || !mounted) return;

    for (final shot in shots) {
      if (shot.isTooLong) {
        if (mounted) {
          showRiffSnack(context, S.of(context).videoTooLarge);
        }
        continue;
      }
      widget.cubit.sendMedia(shot.file.path, shot.name, shot.mimeType);
    }
  }

  Future<void> _startRecording() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) {
        showRiffSnack(
          context,
          S.of(context).microphoneNeeded,
          icon: RiffIcons.mic,
        );
      }
      return;
    }

    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _audioRecorder.start(
      // A voice note is one person talking, so the recorder's defaults —
      // 128 kbps stereo at 44.1 kHz, which is music mastering — cost about
      // four times what speech needs and every byte is stored and re-sent
      // from a Cloudinary free plan. 64 kbps mono at 22.05 kHz is
      // indistinguishable for voice.
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 64000,
        sampleRate: 22050,
        numChannels: 1,
      ),
      path: path,
    );

    setState(() {
      _isRecording = true;
      _isPaused = false;
      _recordDuration = Duration.zero;
    });

    _levels.value = const [];
    _levelSub?.cancel();
    _levelSub = _audioRecorder
        .onAmplitudeChanged(const Duration(milliseconds: 120))
        .listen((level) {
          if (_isPaused) return;
          // Speech sits roughly between -45 dB and 0 dB; below that is the room.
          final loudness = ((level.current + 45) / 45).clamp(0.0, 1.0);
          final kept = _levels.value;
          _levels.value = [
            ...kept.skip(math.max(0, kept.length - _LevelBars.count + 1)),
            loudness.toDouble(),
          ];
        });

    _startTicking();
  }

  /// Runs the elapsed counter. Separate from `_startRecording` because resuming
  /// has to restart it from the duration already banked, not from zero.
  void _startTicking() {
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _recordDuration += const Duration(seconds: 1));
    });
  }

  /// Holds the recording, or picks it up again from where it stopped.
  ///
  /// The counter is stopped rather than reset: a paused recording keeps the
  /// seconds it has already captured, since resuming appends to the same file.
  Future<void> _togglePauseRecording() async {
    if (_isPaused) {
      await _audioRecorder.resume();
      if (!mounted) return;
      setState(() => _isPaused = false);
      _startTicking();
    } else {
      await _audioRecorder.pause();
      _recordTimer?.cancel();
      if (!mounted) return;
      setState(() => _isPaused = true);
    }
  }

  Future<void> _stopAndSend() async {
    _recordTimer?.cancel();
    _levelSub?.cancel();
    // stop() finalises a paused recording too, so there is no need to resume
    // first — the parts recorded either side of the pause are already one file.
    final path = await _audioRecorder.stop();
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _isPaused = false;
    });

    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (!await file.exists() || await file.length() < 1000) {
      // Too short — discard
      try {
        await file.delete();
      } catch (_) {
        // ignore
      }
      return;
    }

    final durationSecs = _recordDuration.inSeconds;
    final fileName = 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    widget.cubit.sendMedia(path, fileName, 'audio/mp4', duration: durationSecs);
  }

  Future<void> _cancelRecording() async {
    _recordTimer?.cancel();
    _levelSub?.cancel();
    await _audioRecorder.cancel();
    if (mounted) {
      setState(() {
        _isRecording = false;
        _isPaused = false;
      });
    }
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _recordTimer?.cancel();
    _stateSub?.cancel();
    _levelSub?.cancel();
    _levels.dispose();
    _focusNode.dispose();
    _controller.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);

    if (_isRecording) {
      return _RecordingBar(
        duration: _formatDuration(_recordDuration),
        levels: _levels,
        isPaused: _isPaused,
        onSend: _stopAndSend,
        onCancel: _cancelRecording,
        onTogglePause: _togglePauseRecording,
      );
    }

    final editing = _editing;
    final replyingTo = _replyingTo;
    return _ComposerFrame(
      banner: editing != null
          ? _ComposerBanner(
              icon: RiffIcons.edit,
              title: s.editingMessageTitle,
              body: editing.content ?? '',
              closeLabel: s.cancelEditTooltip,
              onClose: _cancelEdit,
            )
          // Never both: the cubit keeps editing and replying mutually
          // exclusive, so the composer only ever shows one banner.
          : replyingTo != null
          ? _ComposerBanner(
              icon: RiffIcons.reply,
              title: s.replyingToLabel(
                replyingTo.sender?.username ??
                    replyingTo.sender?.fullName ??
                    '',
              ),
              body: replyingTo.preview,
              closeLabel: s.cancelReplyTooltip,
              onClose: widget.cubit.cancelReplying,
            )
          : null,
      children: [
        // Attaching media is composing a new message, not rewriting one.
        if (editing == null) ...[
          RiffRoundButton(
            icon: RiffIcons.camera,
            label: s.takePhotoOrVideo,
            onPressed: _openCamera,
          ),
          SizedBox(width: 10.w),
        ],
        Expanded(
          child: Container(
            constraints: BoxConstraints(minHeight: 44.r, maxHeight: 132.h),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: Align(
              // Hugs the text, so one line is one line tall and long text grows.
              heightFactor: 1,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                minLines: 1,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: RiffText.s15.copyWith(color: p.text),
                cursorColor: p.accentText,
                decoration: InputDecoration(
                  hintText: s.messageHint,
                  hintStyle: RiffText.s15.copyWith(color: p.muted),
                  filled: false,
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 11.h,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          child: editing != null
              // No mic while editing: an empty field means "the message you
              // are rewriting", not "record a voice note".
              ? RiffRoundButton(
                  key: const ValueKey('saveEdit'),
                  icon: RiffIcons.check,
                  label: s.saveEditBtn,
                  filled: true,
                  onPressed: _hasText ? _submitEdit : null,
                )
              : _hasText
              ? RiffRoundButton(
                  key: const ValueKey('send'),
                  icon: RiffIcons.up,
                  label: s.sendMessage,
                  filled: true,
                  onPressed: _sendText,
                )
              : GestureDetector(
                  key: const ValueKey('mic'),
                  onLongPress: _startRecording,
                  child: RiffRoundButton(
                    icon: RiffIcons.mic,
                    label: s.recordVoiceNote,
                    filled: true,
                    onPressed: _startRecording,
                  ),
                ),
        ),
      ],
    );
  }
}

/// The strip along the bottom that every state of the composer sits in.
class _ComposerFrame extends StatelessWidget {
  const _ComposerFrame({required this.children, this.banner});

  final List<Widget> children;
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.background,
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (banner != null) banner!,
              SizedBox(height: 10.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: children,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Says which message is being answered or rewritten. Without it, edit mode
/// can't be told apart from having typed the same text again.
class _ComposerBanner extends StatelessWidget {
  const _ComposerBanner({
    required this.icon,
    required this.title,
    required this.body,
    required this.closeLabel,
    required this.onClose,
  });

  final RiffIcons icon;
  final String title;
  final String body;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 6.h),
      child: Row(
        children: [
          RiffIcon(icon, size: 22.r, color: p.accentText),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RiffText.s13.copyWith(color: p.accentText),
                ),
                Text(
                  body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RiffText.s14.copyWith(color: p.muted),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: closeLabel,
            onPressed: onClose,
            icon: RiffIcon(RiffIcons.close, size: 20.r, color: p.muted),
          ),
        ],
      ),
    );
  }
}

class _RecordingBar extends StatelessWidget {
  final String duration;
  final ValueNotifier<List<double>> levels;
  final bool isPaused;
  final VoidCallback onSend;
  final VoidCallback onCancel;
  final VoidCallback onTogglePause;

  /// Identifies the pause/resume control for tests.
  static const pauseKey = Key('recordingPauseButton');

  const _RecordingBar({
    required this.duration,
    required this.levels,
    required this.isPaused,
    required this.onSend,
    required this.onCancel,
    required this.onTogglePause,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    return _ComposerFrame(
      children: [
        RiffRoundButton(
          icon: RiffIcons.trash,
          label: s.discardRecording,
          color: p.error,
          onPressed: onCancel,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Container(
            height: 44.r,
            padding: EdgeInsetsDirectional.only(start: 14.w),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: Row(
              children: [
                // Still and grey while paused: a blinking red dot beside a frozen
                // counter reads as a bug, not as "held".
                if (isPaused) _Dot(color: p.muted) else const _PulsingDot(),
                SizedBox(width: 10.w),
                Semantics(
                  label: isPaused ? s.recordingPaused : s.recordingInProgress,
                  child: Text(
                    duration,
                    style: RiffText.s15.copyWith(
                      color: p.text,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: levels,
                    builder: (_, values, __) => _LevelBars(
                      levels: values,
                      color: isPaused ? p.muted : p.text,
                    ),
                  ),
                ),
                IconButton(
                  key: pauseKey,
                  tooltip: isPaused ? s.resumeRecording : s.pauseRecording,
                  onPressed: onTogglePause,
                  icon: isPaused
                      ? const _Dot(color: RiffPalette.danger, size: 16)
                      : RiffIcon(RiffIcons.pause, size: 22.r, color: p.text),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 10.w),
        RiffRoundButton(
          icon: RiffIcons.up,
          label: s.sendMessage,
          filled: true,
          onPressed: onSend,
        ),
      ],
    );
  }
}

/// The microphone's level over the last couple of seconds, newest at the end.
/// Flat bars mean nothing is being heard, which is worth knowing before
/// sending rather than after.
class _LevelBars extends StatelessWidget {
  const _LevelBars({required this.levels, required this.color});

  static const count = 18;

  final List<double> levels;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(double.infinity, 22.h),
      painter: _LevelPainter(levels, color),
    ),
  );
}

class _LevelPainter extends CustomPainter {
  const _LevelPainter(this.levels, this.color);

  final List<double> levels;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const count = _LevelBars.count;
    final step = size.width / count;
    final bar = math.min(3.0, step / 2);
    final paint = Paint()..color = color;
    for (var i = 0; i < count; i++) {
      final at = i - (count - levels.length);
      final level = at < 0 ? 0.0 : levels[at];
      final height = 4 + level * (size.height - 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * step, (size.height - height) / 2, bar, height),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LevelPainter old) =>
      old.levels != levels || old.color != color;
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, this.size = 10});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size.r,
    height: size.r,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);
  late final _opacity = Tween<double>(begin: .3, end: 1).animate(_ctrl);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _opacity,
    child: const _Dot(color: RiffPalette.danger),
  );
}
