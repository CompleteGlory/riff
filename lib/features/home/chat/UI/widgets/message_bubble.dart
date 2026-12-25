import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/linkified_text.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/chat/data/models/chat_models.dart';
import 'package:riff/features/home/chat/logic/voice_note_playback.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/fullscsreen_image.dart';
import 'package:riff/features/social_share/UI/widgets/link_preview_card.dart';
import 'package:riff/features/social_share/data/models/link_preview.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// Bubbles never grow past this, so a long message still reads as one side of
/// a conversation.
double get _maxBubbleWidth =>
    ScreenUtil().screenWidth >= kRiffWide ? 420 : 276.w;

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final bool showSender;
  final bool showStatus; // show WA-style checkmarks on the last sent message
  final VoidCallback? onLongPress;

  /// Called when the user taps a message whose send failed.
  final VoidCallback? onRetry;

  /// The signed-in user's id, so a reaction chip can show whether it is one of
  /// theirs. Null only before it has been loaded.
  final String? myId;

  /// Called when the user taps a reaction chip — toggles that emoji.
  final void Function(String emoji)? onReactionTap;

  /// Called when the user taps the quote block above a reply, to jump to the
  /// message being answered.
  final void Function(String messageId)? onQuoteTap;

  /// Called when the user swipes the bubble sideways to reply to it.
  final VoidCallback? onSwipeReply;

  /// Identifies the tap target that opens the fullscreen image viewer.
  ///
  /// Exposed for tests: `Image.file` doesn't resolve under the test binding, so
  /// a pending image bubble lays out zero-height and can't be tapped for real.
  static const imageTapKey = Key('chatImageBubble');

  /// Identifies the voice note speed button for tests.
  static const speedTapKey = Key('voiceNoteSpeed');

  /// Identifies the voice note play/pause button for tests.
  static const playTapKey = Key('voiceNotePlay');

  /// Whether this is the first message of a run from one sender, and so carries
  /// their name in a group.
  final bool startsRun;

  /// Whether this is the last message of a run, and so carries the avatar in a
  /// group, the time and the ticks.
  final bool endsRun;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.showSender = false,
    this.showStatus = false,
    this.startsRun = true,
    this.endsRun = true,
    this.onLongPress,
    this.onRetry,
    this.myId,
    this.onReactionTap,
    this.onQuoteTap,
    this.onSwipeReply,
  });

  @override
  Widget build(BuildContext context) {
    if (message.isDeleted) return _layout(context, const _DeletedBubble());

    final gestures = GestureDetector(
      onLongPress: onLongPress,
      onTap: message.hasFailed ? onRetry : null,
      child: _layout(context, _content(context)),
    );

    if (onSwipeReply == null) return gestures;
    return _SwipeToReply(onReply: onSwipeReply!, child: gestures);
  }

  /// Places [bubble] on its side, with the sender, reactions and status round
  /// it.
  Widget _layout(BuildContext context, Widget bubble) {
    final showsSender = !isMe && showSender;
    // The time is left off inside a run, except where it is saying something
    // the reader needs about this particular message.
    final showsMeta =
        !message.isDeleted &&
        (endsRun || message.isPending || message.hasFailed || message.isEdited);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        // Your own messages are on the right in every language, so everything
        // placed around the bubble is laid out left to right too. What is
        // inside it still follows the language.
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (showsSender) ...[
            if (endsRun)
              Padding(
                padding: EdgeInsets.only(bottom: showsMeta ? 20.h : 0),
                child: RiffAvatar(
                  seed: message.sender?.id ?? '',
                  imageUrl: message.sender?.profileImageUrl,
                  size: 30,
                ),
              )
            else
              SizedBox(width: 30.r),
            SizedBox(width: 9.w),
          ],
          Flexible(
            child: Column(
              textDirection: TextDirection.ltr,
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (showsSender && startsRun && message.sender != null)
                  _SenderName(sender: message.sender!),
                // Faded until it reaches the server, so "sent" and "sending"
                // are never the same picture.
                Opacity(
                  opacity: message.isPending ? .55 : 1,
                  child: message.hasFailed
                      ? Row(
                          textDirection: TextDirection.ltr,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RiffIcon(
                              RiffIcons.retry,
                              size: 20.r,
                              color: RiffPalette.of(context).error,
                            ),
                            SizedBox(width: 10.w),
                            Flexible(child: bubble),
                          ],
                        )
                      : bubble,
                ),
                if (!message.isDeleted && message.reactions.isNotEmpty)
                  // Tucked up against the bubble it belongs to.
                  Transform.translate(
                    offset: Offset(0, -8.h),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: _ReactionChips(
                        summaries: ReactionSummary.from(
                          message.reactions,
                          myId,
                        ),
                        onTap: onReactionTap,
                      ),
                    ),
                  ),
                if (showsMeta)
                  Padding(
                    padding: EdgeInsets.fromLTRB(4.w, 4.h, 4.w, 0),
                    child: _Meta(
                      message: message,
                      showStatus: isMe && showStatus,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    final colors = _BubbleColors.of(
      context,
      isMe: isMe,
      failed: message.hasFailed,
    );
    final quoted = message.replyTo;
    final quote = quoted == null
        ? null
        : _QuoteBlock(
            quoted: quoted,
            isMe: isMe && !message.hasFailed,
            myId: myId,
            onTap: onQuoteTap == null ? null : () => onQuoteTap!(quoted.id),
          );

    switch (message.type) {
      case MessageType.text:
      case MessageType.link:
        return _TextBubble(
          text: message.content ?? '',
          colors: colors,
          quote: quote,
        );
      case MessageType.image:
        return _Bubble(
          colors: colors,
          quote: quote,
          padding: EdgeInsets.all(5.r),
          child: _ImageBubble(
            url: message.mediaUrl ?? '',
            // While the upload is in flight there is no remote URL yet: show
            // the file the user picked so the bubble isn't an empty box.
            localPath: message.localMediaPath,
            isPending: message.isPending,
            // A failed message's tap belongs to the retry handler on the whole
            // bubble. Opening the viewer instead would swallow it and leave no
            // way to resend.
            onTap: message.hasFailed ? null : () => _openImage(context),
          ),
        );
      case MessageType.video:
        return _Bubble(
          colors: colors,
          quote: quote,
          padding: EdgeInsets.all(5.r),
          child: _VideoBubble(isPending: message.isPending),
        );
      case MessageType.audio:
        return _Bubble(
          colors: colors,
          quote: quote,
          radius: 26,
          padding: EdgeInsets.fromLTRB(9.w, 0, 4.w, 0),
          child: _AudioBubble(
            url: message.mediaUrl ?? '',
            localPath: message.localMediaPath,
            duration: message.duration ?? 0,
            colors: colors,
            isPending: message.isPending,
          ),
        );
      case MessageType.file:
        return _Bubble(
          colors: colors,
          quote: quote,
          padding: EdgeInsets.fromLTRB(9.w, 9.h, 16.w, 9.h),
          child: _FileBubble(
            fileName: message.fileName ?? S.of(context).fileLabel,
            colors: colors,
          ),
        );
    }
  }

  /// Opens the same fullscreen viewer post images use — pinch to zoom, tap to
  /// close. An image still uploading is read off disk, so it doesn't have to
  /// finish before it can be looked at.
  void _openImage(BuildContext context) {
    final url = message.mediaUrl;
    final local = message.localMediaPath;

    if (url != null && url.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullScreenImage.single(imageUrl: url),
        ),
      );
    } else if (local != null && local.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullScreenImage.localFile(path: local),
        ),
      );
    }
  }
}

/// What a bubble is painted with. A message that failed is outlined rather than
/// filled, so it can't be mistaken for one that went through.
class _BubbleColors {
  const _BubbleColors({
    required this.background,
    required this.foreground,
    required this.muted,
    required this.track,
    required this.badge,
    required this.onBadge,
    this.border,
  });

  factory _BubbleColors.of(
    BuildContext context, {
    required bool isMe,
    required bool failed,
  }) {
    final p = RiffPalette.of(context);
    if (isMe && !failed) {
      return const _BubbleColors(
        background: RiffPalette.accent,
        foreground: RiffPalette.ink,
        muted: RiffPalette.ink,
        track: Color(0x401C1119),
        badge: RiffPalette.ink,
        onBadge: RiffPalette.accent,
      );
    }
    return _BubbleColors(
      background: failed ? p.background : p.surface,
      foreground: p.text,
      muted: p.muted,
      track: p.line,
      badge: RiffPalette.accent,
      onBadge: RiffPalette.ink,
      border: failed ? RiffPalette.danger : null,
    );
  }

  final Color background;
  final Color foreground;
  final Color muted;

  /// The part of a waveform not yet played, and other quiet fills.
  final Color track;

  /// A filled shape sitting on the bubble, such as the play button.
  final Color badge;
  final Color onBadge;
  final Color? border;
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.colors,
    required this.padding,
    required this.child,
    this.quote,
    this.radius = 22,
  });

  final _BubbleColors colors;
  final EdgeInsets padding;
  final Widget child;
  final Widget? quote;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final quote = this.quote;
    return Container(
      constraints: BoxConstraints(maxWidth: _maxBubbleWidth),
      padding: padding,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(radius.r),
        border: colors.border == null
            ? null
            : Border.all(color: colors.border!, width: 1.5),
      ),
      child: quote == null
          ? child
          // As wide as the wider of the quote and the message, no wider.
          : IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: padding.top == 0 ? 9.h : 0,
                      right: padding.right < 8 ? 5.w : 0,
                      bottom: 7.h,
                    ),
                    child: quote,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: child,
                  ),
                ],
              ),
            ),
    );
  }
}

/// Who sent it, above the first message of their run in a group. Each person
/// keeps their record's colour; on a light background those colours are too
/// pale to read, so names go quiet instead.
class _SenderName extends StatelessWidget {
  const _SenderName({required this.sender});

  final MessageSender sender;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 3.h),
      child: Text(
        sender.username ?? sender.fullName ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: RiffText.s12.strong.copyWith(
          color: isDark
              ? RiffArt.forPerson(sender.id).color
              : RiffPalette.light.muted,
        ),
      ),
    );
  }
}

// ─── Reply quote ──────────────────────────────────────────────────────────────

/// The quoted message inside a reply: who is being quoted, and one line of what
/// they said. Tapping it jumps to the original.
class _QuoteBlock extends StatelessWidget {
  final RepliedMessage quoted;
  final bool isMe;

  /// The signed-in user's id, so the quote can say "You" rather than repeating
  /// the user's own name back at them.
  final String? myId;
  final VoidCallback? onTap;

  /// Identifies the quote block's tap target for tests.
  static const tapKey = Key('chatQuoteBlock');

  const _QuoteBlock({
    required this.quoted,
    required this.isMe,
    this.myId,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final name = (myId != null && myId!.isNotEmpty && quoted.senderId == myId)
        ? S.of(context).replyToYou
        : (quoted.senderName ?? '');
    // A quote of a message that was deleted for everyone has no text to show:
    // the server withholds it, so it reads as the deleted placeholder rather
    // than as an empty box.
    final line = quoted.isDeleted
        ? S.of(context).messageDeletedLabel
        : quoted.preview;

    return GestureDetector(
      key: tapKey,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: isMe ? const Color(0x1F1C1119) : p.raised,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (name.isNotEmpty)
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RiffText.s13.strong.copyWith(
                  color: isMe ? RiffPalette.ink : p.accentText,
                ),
              ),
            Text(
              line,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: RiffText.s13.copyWith(
                color: isMe ? RiffPalette.ink : p.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Swipe to reply ───────────────────────────────────────────────────────────

/// Drags the bubble a short way sideways and fires [onReply] past a threshold,
/// the way every other chat app starts a reply.
///
/// Horizontal-drag only, and capped at [_maxDrag], so it can't be mistaken for
/// a scroll and can't pull the bubble off its side of the screen.
class _SwipeToReply extends StatefulWidget {
  final Widget child;
  final VoidCallback onReply;

  const _SwipeToReply({required this.child, required this.onReply});

  @override
  State<_SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<_SwipeToReply> {
  static const _maxDrag = 64.0;
  static const _triggerAt = 44.0;

  double _offset = 0;
  bool _fired = false;

  void _onUpdate(DragUpdateDetails d) {
    setState(() {
      _offset = (_offset + d.delta.dx).clamp(0.0, _maxDrag);
    });
    // Fire on crossing the threshold rather than on release, so the reply
    // banner is already up as the finger lifts — releasing early then feels
    // like a cancel, which is what it is.
    if (!_fired && _offset >= _triggerAt) {
      _fired = true;
      widget.onReply();
    }
  }

  void _onEnd(DragEndDetails _) {
    setState(() {
      _offset = 0;
      _fired = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: _onUpdate,
      onHorizontalDragEnd: _onEnd,
      onHorizontalDragCancel: () => setState(() {
        _offset = 0;
        _fired = false;
      }),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          if (_offset > 8)
            Opacity(
              opacity: (_offset / _triggerAt).clamp(0.0, 1.0),
              child: Container(
                width: 36.r,
                height: 36.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: RiffPalette.of(context).raised,
                  shape: BoxShape.circle,
                ),
                child: RiffIcon(
                  RiffIcons.reply,
                  size: 20.r,
                  color: RiffPalette.of(context).accentText,
                ),
              ),
            ),
          AnimatedContainer(
            duration: Duration(milliseconds: _offset == 0 ? 150 : 0),
            transform: Matrix4.translationValues(_offset, 0, 0),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

// ─── Reactions ────────────────────────────────────────────────────────────────

/// The row of reaction chips under a bubble: one per distinct emoji, with a
/// count once more than one person has picked it.
///
/// The chip for an emoji the signed-in user picked is outlined, so they can
/// tell at a glance which one is theirs; tapping it takes their reaction back.
class _ReactionChips extends StatelessWidget {
  final List<ReactionSummary> summaries;
  final void Function(String emoji)? onTap;

  const _ReactionChips({required this.summaries, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Wrap(
      spacing: 4.w,
      runSpacing: 4.h,
      children: [
        for (final s in summaries)
          Semantics(
            button: onTap != null,
            selected: s.reactedByMe,
            child: GestureDetector(
              onTap: onTap == null ? null : () => onTap!(s.emoji),
              child: Container(
                constraints: BoxConstraints(minHeight: 26.r),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: p.raised,
                  borderRadius: BorderRadius.circular(13.r),
                  border: Border.all(
                    color: s.reactedByMe ? p.accentText : p.background,
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.emoji, style: RiffText.s12),
                    if (s.count > 1) ...[
                      SizedBox(width: 4.w),
                      Text(
                        '${s.count}',
                        style: RiffText.s12.copyWith(color: p.text),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Time and delivery ────────────────────────────────────────────────────────

/// The line under a message: when, whether it was edited, and how far it got.
///
/// Still sending, failed, and sent are three different things to know, so each
/// reads differently: words and a spinner, a red prompt to retry, or ticks.
class _Meta extends StatelessWidget {
  final ChatMessage message;
  final bool showStatus;

  const _Meta({required this.message, required this.showStatus});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    final style = RiffText.s12.copyWith(color: p.muted);

    if (message.hasFailed) {
      return Text(
        s.messageNotSentTapRetry,
        style: style.copyWith(color: p.error),
      );
    }

    if (message.isPending) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(switch (message.type) {
            MessageType.image => s.sendingPhoto,
            MessageType.video => s.sendingVideo,
            MessageType.audio => s.sendingVoice,
            _ => s.messageSending,
          }, style: style),
          SizedBox(width: 5.w),
          RiffSpinner(size: 11, color: p.muted),
        ],
      );
    }

    final time = message.createdAt;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.isEdited) ...[
          Text(s.messageEditedLabel, style: style),
          SizedBox(width: 5.w),
        ],
        Text(
          '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}',
          style: style,
        ),
        if (showStatus) ...[
          SizedBox(width: 5.w),
          switch (message.status) {
            MessageStatus.sent => RiffIcon(
              RiffIcons.checkSingle,
              size: 16.r,
              color: p.muted,
              label: s.statusSent,
            ),
            MessageStatus.delivered => RiffIcon(
              RiffIcons.checkDouble,
              size: 17.r,
              color: p.muted,
              label: s.statusDelivered,
            ),
            MessageStatus.read => RiffIcon(
              RiffIcons.checkDouble,
              size: 17.r,
              color: p.accentText,
              label: s.statusRead,
            ),
          },
        ],
      ],
    );
  }
}

// ─── Text ─────────────────────────────────────────────────────────────────────

class _TextBubble extends StatelessWidget {
  final String text;
  final _BubbleColors colors;
  final Widget? quote;
  const _TextBubble({required this.text, required this.colors, this.quote});

  @override
  Widget build(BuildContext context) {
    final previewUrl = LinkPreview.extractFirst(text);
    final style = RiffText.s15.copyWith(color: colors.foreground);
    final bubble = _Bubble(
      colors: colors,
      quote: quote,
      padding: EdgeInsets.symmetric(
        horizontal: quote == null ? 15.w : 10.w,
        vertical: 10.h,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: quote == null ? 0 : 5.w),
        child: LinkifiedText(
          text: text,
          style: style,
          // A bubble's background is the sender's colour, not the theme's, so
          // the link takes the bubble's own foreground and is marked by the
          // underline rather than by a colour that might be unreadable there.
          linkStyle: style.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: colors.foreground,
          ),
        ),
      ),
    );
    if (previewUrl == null) return bubble;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: _maxBubbleWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          bubble,
          LinkPreviewCard(url: previewUrl, compact: true),
        ],
      ),
    );
  }
}

// ─── Image ────────────────────────────────────────────────────────────────────

class _ImageBubble extends StatelessWidget {
  final String url;
  final String? localPath;
  final bool isPending;
  final VoidCallback? onTap;
  const _ImageBubble({
    required this.url,
    required this.isPending,
    this.localPath,
    this.onTap,
  });

  static double get _width => 230.w;

  @override
  Widget build(BuildContext context) => GestureDetector(
    key: MessageBubble.imageTapKey,
    onTap: onTap,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: isPending
          ? Stack(
              alignment: Alignment.center,
              children: [
                _picture(context),
                const _MediaBadge(
                  child: RiffSpinner(size: 24, color: RiffPalette.accent),
                ),
              ],
            )
          : _picture(context),
    ),
  );

  Widget _picture(BuildContext context) {
    final local = localPath;
    if (url.isEmpty && local != null && local.isNotEmpty) {
      return Image.file(
        File(local),
        width: _width,
        fit: BoxFit.cover,
        errorBuilder: (context, _, __) => _broken(context),
      );
    }

    return Image.network(
      url,
      width: _width,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        final total = progress.expectedTotalBytes;
        final done = total == null
            ? null
            : progress.cumulativeBytesLoaded / total;
        return _placeholder(context, [
          RiffSpinner(value: done),
          if (done != null)
            Text(
              '${(done * 100).round()}%',
              style: RiffText.s12.copyWith(
                color: RiffPalette.of(context).muted,
              ),
            ),
        ]);
      },
      errorBuilder: (context, _, __) => _broken(context),
    );
  }

  Widget _broken(BuildContext context) {
    final muted = RiffPalette.of(context).muted;
    return _placeholder(context, [
      RiffIcon(RiffIcons.image, size: 28.r, color: muted),
      Text(
        S.of(context).photoWontLoad,
        textAlign: TextAlign.center,
        style: RiffText.s13.copyWith(color: muted),
      ),
    ]);
  }

  Widget _placeholder(BuildContext context, List<Widget> children) => Container(
    width: _width,
    height: 150.h,
    color: RiffPalette.of(context).raised,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8.h,
      children: children,
    ),
  );
}

/// A dark disc over a picture, holding a spinner or a play mark.
class _MediaBadge extends StatelessWidget {
  const _MediaBadge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: 48.r,
    height: 48.r,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: Color(0xFF130D12),
      shape: BoxShape.circle,
    ),
    child: child,
  );
}

// ─── Video ────────────────────────────────────────────────────────────────────

class _VideoBubble extends StatelessWidget {
  final bool isPending;
  const _VideoBubble({required this.isPending});

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Container(
      width: 230.w,
      height: 150.h,
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          _MediaBadge(
            child: isPending
                ? const RiffSpinner(size: 24, color: RiffPalette.accent)
                : RiffIcon(
                    RiffIcons.play,
                    size: 24.r,
                    color: RiffPalette.dark.text,
                  ),
          ),
          PositionedDirectional(
            bottom: 9.h,
            start: 12.w,
            child: Text(
              S.of(context).videoLabel,
              style: RiffText.s12.copyWith(color: p.muted),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Audio player bubble ──────────────────────────────────────────────────────

class _AudioBubble extends StatefulWidget {
  final String url;
  final String? localPath;
  final int duration;
  final _BubbleColors colors;

  /// Still uploading: the play button shows a spinner instead.
  final bool isPending;

  const _AudioBubble({
    required this.url,
    required this.duration,
    required this.colors,
    required this.isPending,
    this.localPath,
  });

  /// Whether there is anything playable — a remote URL, or the local recording
  /// while it is still uploading.
  bool get hasSource =>
      url.isNotEmpty || (localPath != null && localPath!.isNotEmpty);

  @override
  State<_AudioBubble> createState() => _AudioBubbleState();
}

class _AudioBubbleState extends State<_AudioBubble> {
  late final AudioPlayer _player;
  PlayerState _pState = PlayerState.stopped;
  Duration _pos = Duration.zero;
  Duration _total = Duration.zero;
  StreamSubscription? _stateSub;
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;

  /// Held rather than re-read from the singleton, so the listener is removed
  /// from the same notifier it was added to.
  final _speed = VoiceNotePlayback.instance.speed;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _speed.addListener(_onSpeedChanged);
    _total = Duration(seconds: widget.duration);

    _stateSub = _player.onPlayerStateChanged.listen((s) {
      if (!mounted) return;
      setState(() => _pState = s);
      // A note that ran to the end isn't holding playback any more; leaving the
      // claim in place would make the next note stop a player that had already
      // finished.
      if (s == PlayerState.completed || s == PlayerState.stopped) {
        VoiceNotePlayback.instance.release(this);
      }
    });
    _posSub = _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _pos = p);
    });
    _durSub = _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _total = d);
    });
  }

  /// Repaints the label, and changes speed mid-note if this one is playing.
  void _onSpeedChanged() {
    if (!mounted) return;
    setState(() {});
    if (_pState == PlayerState.playing) _applySpeed();
  }

  /// Only called on a playing note. The rate belongs to the player and every
  /// bubble has its own, so each note is told as it starts.
  Future<void> _applySpeed() async {
    try {
      await _player.setPlaybackRate(_speed.value);
    } catch (e) {
      // The note still plays, at the wrong speed; not worth interrupting it.
      debugPrint('Voice note speed not applied: $e');
    }
  }

  @override
  void dispose() {
    _speed.removeListener(_onSpeedChanged);
    _stateSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    // Give up the claim before the player goes away, or a bubble scrolled off
    // screen mid-playback would leave the coordinator holding a stop callback
    // for a disposed player.
    VoiceNotePlayback.instance.release(this);
    _player.dispose();
    super.dispose();
  }

  /// Whether the player has the note loaded: from the first play to its end.
  bool get _hasFile =>
      _pState == PlayerState.playing || _pState == PlayerState.paused;

  /// Where the listener dragged to while there was nothing loaded to seek in.
  Duration? _startAt;

  Future<void> _toggle() async {
    if (_pState == PlayerState.playing) {
      await _player.pause();
      VoiceNotePlayback.instance.release(this);
      return;
    }

    // The player drops the file when a note ends, and seeking without one
    // never returns. Playing loads it again, so say where to start instead.
    final from = _hasFile ? null : _startAt;
    if (!_hasFile) setState(() => _pos = from ?? Duration.zero);
    _startAt = null;

    // Claim playback first and let the coordinator stop whoever had it — two
    // voice notes talking over each other is the thing this prevents. Awaited,
    // so the previous one is silent before this one starts.
    await VoiceNotePlayback.instance.claim(this, _pauseForAnotherNote);
    if (!mounted) return;

    if (widget.url.isNotEmpty) {
      await _player.play(UrlSource(widget.url), position: from);
    } else if (widget.localPath != null && widget.localPath!.isNotEmpty) {
      await _player.play(DeviceFileSource(widget.localPath!), position: from);
    } else {
      return;
    }
    // Skipped if another note took over while this one was loading.
    if (mounted && identical(VoiceNotePlayback.instance.currentOwner, this)) {
      await _applySpeed();
    }
  }

  /// Silences this note because another one is starting.
  ///
  /// Pauses rather than stops, so coming back to it resumes where the listener
  /// left off instead of restarting a two-minute message from the top.
  Future<void> _pauseForAnotherNote() async {
    if (!mounted) return;
    await _player.pause();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Duration _clampToNote(Duration at) => at < Duration.zero
      ? Duration.zero
      : at > _total
      ? _total
      : at;

  void _seekTo(double fraction) {
    final ms = (fraction.clamp(0.0, 1.0) * _total.inMilliseconds).round();
    final at = Duration(milliseconds: ms);
    if (_hasFile) {
      _player.seek(at);
    } else {
      _startAt = at;
    }
    // Moves the waveform now; a paused player reports no position of its own.
    setState(() => _pos = at);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = widget.colors;
    final playing = _pState == PlayerState.playing;
    final totalMs = _total.inMilliseconds;
    final progress = totalMs > 0
        ? (_pos.inMilliseconds / totalMs).clamp(0.0, 1.0)
        : 0.0;
    final timeStyle = RiffText.s12.copyWith(color: colors.muted);
    final canSeek = widget.hasSource && totalMs > 0;

    // A recording runs left to right in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: playing ? s.voicePause : s.voicePlay,
            child: GestureDetector(
              key: MessageBubble.playTapKey,
              behavior: HitTestBehavior.opaque,
              onTap: _toggle,
              child: Padding(
                // Part of the tap target; the disc alone is under 44.
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Container(
                  width: 36.r,
                  height: 36.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.badge,
                  ),
                  child: widget.isPending && !playing
                      ? RiffSpinner(size: 18, color: colors.onBadge)
                      : RiffIcon(
                          playing ? RiffIcons.pause : RiffIcons.play,
                          size: 18.r,
                          color: colors.onBadge,
                        ),
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                slider: true,
                label: s.voiceNoteLabel,
                value: _fmt(_pos),
                increasedValue: _fmt(
                  _clampToNote(_pos + const Duration(seconds: 5)),
                ),
                decreasedValue: _fmt(
                  _clampToNote(_pos - const Duration(seconds: 5)),
                ),
                onIncrease: canSeek
                    ? () => _seekTo(progress + 5000 / totalMs)
                    : null,
                onDecrease: canSeek
                    ? () => _seekTo(progress - 5000 / totalMs)
                    : null,
                child: _Waveform(
                  progress: progress.toDouble(),
                  played: colors.foreground,
                  unplayed: colors.track,
                  onSeek: canSeek ? _seekTo : null,
                ),
              ),
              SizedBox(height: 2.h),
              SizedBox(
                width: _Waveform.width,
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Shrinks rather than overflows at large text sizes.
                      for (final time in [_pos, _total])
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(_fmt(time), style: timeStyle),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _SpeedButton(speed: _speed.value, colors: colors),
        ],
      ),
    );
  }
}

/// Playback position as bars, filled up to where the note has got to. Tap or
/// drag along it to seek.
///
/// The bars are a fixed pattern, not the recording's real loudness: the server
/// stores no waveform, and decoding every note on screen to draw one would cost
/// far more than it tells anybody.
class _Waveform extends StatelessWidget {
  const _Waveform({
    required this.progress,
    required this.played,
    required this.unplayed,
    this.onSeek,
  });

  final double progress;
  final Color played;
  final Color unplayed;
  final ValueChanged<double>? onSeek;

  static double get width => 117.w;

  @override
  Widget build(BuildContext context) {
    void seek(Offset at) => onSeek?.call(at.dx / width);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: onSeek == null ? null : (d) => seek(d.localPosition),
      onHorizontalDragUpdate: onSeek == null
          ? null
          : (d) => seek(d.localPosition),
      child: CustomPaint(
        size: Size(width, 24.h),
        painter: _WaveformPainter(progress, played, unplayed),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter(this.progress, this.played, this.unplayed);

  final double progress;
  final Color played;
  final Color unplayed;

  static const _heights = [
    6,
    12,
    20,
    9,
    16,
    24,
    14,
    8,
    18,
    22,
    11,
    7,
    15,
    21,
    26,
    17,
    10,
    13,
    19,
    8, //
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // 20 bars with gaps as wide as the bars.
    final bar = size.width / (_heights.length * 2 - 1);
    final done = (progress * _heights.length).round();
    for (var i = 0; i < _heights.length; i++) {
      final height = math.max(4.0, _heights[i] / 26 * size.height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * bar * 2, (size.height - height) / 2, bar, height),
          Radius.circular(bar / 2),
        ),
        Paint()..color = i < done ? played : unplayed,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) =>
      old.progress != progress ||
      old.played != played ||
      old.unplayed != unplayed;
}

/// Steps voice note playback through 1x, 1.5x and 2x. Quiet at normal speed,
/// filled once it is changing what you hear.
class _SpeedButton extends StatelessWidget {
  final double speed;
  final _BubbleColors colors;
  const _SpeedButton({required this.speed, required this.colors});

  /// "1x", "1.5x", "2x", with no trailing ".0".
  String get _label =>
      '${speed == speed.roundToDouble() ? speed.toInt() : speed}×';

  @override
  Widget build(BuildContext context) {
    final isFaster = speed != 1;
    return Semantics(
      button: true,
      label: S.of(context).voiceSpeed,
      child: GestureDetector(
        key: MessageBubble.speedTapKey,
        behavior: HitTestBehavior.opaque,
        onTap: VoiceNotePlayback.instance.cycleSpeed,
        // The padding is part of the tap target; the pill alone is too small.
        child: Padding(
          padding: EdgeInsets.fromLTRB(10.w, 8.h, 6.w, 8.h),
          child: Container(
            // Fixed, so nothing beside it moves as the label changes.
            width: 44.w,
            constraints: BoxConstraints(minHeight: 28.r),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isFaster ? colors.badge : colors.track,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _label,
                style: RiffText.s13.strong.copyWith(
                  color: isFaster ? colors.onBadge : colors.foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── File ─────────────────────────────────────────────────────────────────────

class _FileBubble extends StatelessWidget {
  final String fileName;
  final _BubbleColors colors;
  const _FileBubble({required this.fileName, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38.r,
          height: 38.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.badge,
            shape: BoxShape.circle,
          ),
          child: RiffIcon(RiffIcons.file, size: 20.r, color: colors.onBadge),
        ),
        SizedBox(width: 11.w),
        Flexible(
          child: Text(
            fileName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: RiffText.s15.copyWith(color: colors.foreground),
          ),
        ),
      ],
    );
  }
}

// ─── Deleted ──────────────────────────────────────────────────────────────────

class _DeletedBubble extends StatelessWidget {
  const _DeletedBubble();

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 9.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: p.line, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RiffIcon(RiffIcons.trash, size: 17.r, color: p.muted),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              S.of(context).messageDeletedLabel,
              style: RiffText.s14.copyWith(color: p.muted),
            ),
          ),
        ],
      ),
    );
  }
}
