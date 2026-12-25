// ignore_for_file: use_build_context_synchronously
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/features/home/chat/data/models/chat_models.dart';
import 'package:riff/features/home/chat/logic/cubit/chat_cubit.dart';
import 'package:riff/features/home/chat/UI/widgets/message_bubble.dart';
import 'package:riff/features/home/chat/UI/widgets/chat_input_bar.dart';
import 'package:riff/features/home/chat/logic/cubit/chats_list_cubit.dart';
import 'package:riff/features/home/chat/logic/voice_note_playback.dart';
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:riff/features/home/chat/UI/group_details_screen.dart';
import 'package:riff/core/widgets/offline_banner.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class ChatDetailScreen extends StatefulWidget {
  final Conversation conversation;
  const ChatDetailScreen({super.key, required this.conversation});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _scrollCtrl = ScrollController();
  String _myId = '';

  /// Rough height of one bubble, used to aim the jump-to-quoted-message
  /// scroll. Bubbles vary, so this lands the message on screen rather than at
  /// an exact offset — good enough for "show me what this answers".
  static const _estimatedBubbleExtent = 60.0;

  /// The message briefly tinted after jumping to it from a reply's quote.
  String? _highlightedMessageId;
  Timer? _highlightTimer;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _init();
  }

  /// Load the current user ID first, then open the conversation.
  /// Doing them in the same initState without awaiting caused _myId to still be
  /// '' when the first batch of messages rendered → all bubbles appeared on the
  /// wrong (left) side until the next rebuild.
  Future<void> _init() async {
    final id =
        await SharedPrefHelper.getString(SharedPrefKeys.userId) as String? ??
        '';
    if (!mounted) return;
    setState(() => _myId = id);
    context.read<ChatCubit>().open(widget.conversation);
  }

  /// reverse:true → position 0 = bottom (newest). Load older when near top (maxScrollExtent).
  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 120) {
      context.read<ChatCubit>().loadMore();
    }
  }

  /// Scroll to 0 = bottom (newest message) in reverse list.
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _scrollCtrl.dispose();
    // Leaving the chat silences whatever voice note was playing. The bubbles go
    // away with the list, but their audio isn't tied to being on screen —
    // without this, a note kept talking over whatever the user moved on to.
    unawaited(VoiceNotePlayback.instance.stopAll());
    super.dispose();
  }

  void _openGroupInfo() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => GroupDetailsScreen(conversation: widget.conversation),
    ),
  );

  /// A sender's messages count as one run until someone else speaks or five
  /// minutes pass. [newer] and [older] are neighbours in the list.
  static bool _isSameRun(ChatMessage older, ChatMessage newer) =>
      older.sender?.id == newer.sender?.id &&
      newer.createdAt.difference(older.createdAt).inMinutes < 5;

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final conv = widget.conversation;

    return Scaffold(
      backgroundColor: RiffPalette.of(context).background,
      appBar: RiffAppBar(
        height: 60,
        titleWidget: InkWell(
          onTap: conv.isGroup
              ? _openGroupInfo
              : conv.otherUser == null
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        UserProfileScreen(userId: conv.otherUser!.id),
                  ),
                ),
          child: BlocBuilder<ChatCubit, ChatState>(
            buildWhen: (prev, cur) {
              if (prev is ChatLoaded && cur is ChatLoaded) {
                return prev.conversation.otherUser?.isOnline !=
                    cur.conversation.otherUser?.isOnline;
              }
              return cur is ChatLoaded && prev is! ChatLoaded;
            },
            builder: (_, s) =>
                _Header(conv: s is ChatLoaded ? s.conversation : conv),
          ),
        ),
        actions: [
          if (conv.isGroup)
            IconButton(
              tooltip: S.of(context).groupDetailsTitle,
              icon: const RiffIcon(RiffIcons.info),
              onPressed: _openGroupInfo,
            ),
          PopupMenuButton<String>(
            tooltip: S.of(context).moreOptions,
            icon: RiffIcon(
              RiffIcons.more,
              color: RiffPalette.of(context).muted,
            ),
            color: RiffPalette.of(context).raised,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            onSelected: (value) {
              if (value == 'delete') _showDeleteConvConfirm(context);
            },
            itemBuilder: (menuCtx) {
              final color = RiffPalette.of(menuCtx).error;
              return [
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      RiffIcon(RiffIcons.trash, size: 23.r, color: color),
                      SizedBox(width: 14.w),
                      Flexible(
                        child: Text(
                          S.of(menuCtx).deleteForEveryoneBtn,
                          style: RiffText.s15.copyWith(color: color),
                        ),
                      ),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: RiffColumn(
        child: BlocConsumer<ChatCubit, ChatState>(
          listenWhen: (prev, cur) {
            if (cur is ChatDeleted) return true;
            // Scroll to bottom only when a new message arrives at the front
            if (prev is ChatLoaded && cur is ChatLoaded) {
              return cur.messages.isNotEmpty &&
                  (prev.messages.isEmpty ||
                      cur.messages.first.id != prev.messages.first.id);
            }
            return cur is ChatLoaded && prev is ChatLoading;
          },
          listener: (ctx, state) {
            if (state is ChatDeleted) {
              if (_declining) return;
              ctx.read<ChatsListCubit>().removeConversation(
                widget.conversation.id,
              );
              Navigator.pop(ctx);
              showRiffSnack(
                ctx,
                S.of(ctx).conversationDeleted,
                icon: RiffIcons.check,
              );
              return;
            }
            _scrollToBottom();
          },
          builder: (ctx, state) {
            if (state is ChatLoading) {
              return const _LoadingThread();
            }
            if (state is ChatError) {
              return RiffEmptyState(
                art: RiffArt.techno,
                title: S.of(ctx).somethingWentWrong,
                body: S.of(ctx).checkConnectionTryAgain,
                actionLabel: S.of(ctx).retryBtn,
                onAction: () => ctx.read<ChatCubit>().open(widget.conversation),
              );
            }
            if (state is ChatLoaded) {
              final isRequest = state.conversation.isRequest;
              // Extra slot at the end (top in reverse) for the request info tile
              final requestInfoCount = isRequest ? 1 : 0;
              return Column(
                children: [
                  // Say so when this history came off disk rather than the server.
                  if (state.isFromCache) const OfflineCachedNotice(),
                  Expanded(
                    child: state.messages.isEmpty && !isRequest
                        ? RiffEmptyState(
                            art: conv.isGroup
                                ? RiffArt.jazz
                                : RiffArt.saxophone,
                            title: conv.isGroup
                                ? S.of(ctx).groupStartTitle
                                : S.of(ctx).chatStartTitle,
                            body: conv.isGroup
                                ? S.of(ctx).groupStartBody
                                : S.of(ctx).chatStartBody(conv.displayName),
                          )
                        : ListView.builder(
                            controller: _scrollCtrl,
                            reverse:
                                true, // index 0 at bottom → newest visible without scrolling
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            itemCount: state.messages.length + requestInfoCount,
                            itemBuilder: (_, i) {
                              // Request info tile at the top (last index in reverse list)
                              if (isRequest && i == state.messages.length) {
                                return _RequestInfoTile(
                                  conv: state.conversation,
                                );
                              }
                              final msg = state.messages[i];
                              // An optimistic bubble normally carries the signed-in user
                              // as its sender, so the usual check works. The fallback is
                              // for the case where the stored user id was unavailable
                              // when the bubble was built: only our own sends have a
                              // client id, and only an unattributed one has no sender.
                              final isMe =
                                  msg.sender?.id == _myId ||
                                  (msg.clientId != null && msg.sender == null);
                              // Newest first, so the older neighbour is the next one.
                              final older = i + 1 < state.messages.length
                                  ? state.messages[i + 1]
                                  : null;
                              final newer = i > 0
                                  ? state.messages[i - 1]
                                  : null;
                              final startsDay =
                                  older == null ||
                                  !_isSameDay(older.createdAt, msg.createdAt);
                              final startsRun =
                                  startsDay || !_isSameRun(older, msg);
                              final endsRun =
                                  newer == null ||
                                  !_isSameDay(newer.createdAt, msg.createdAt) ||
                                  !_isSameRun(msg, newer);
                              final row = AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                padding: EdgeInsets.fromLTRB(
                                  16.w,
                                  3.h,
                                  16.w,
                                  endsRun ? 8.h : 3.h,
                                ),
                                decoration: BoxDecoration(
                                  // Tints the message a reply's quote just jumped to, so
                                  // it's findable among bubbles that otherwise look alike.
                                  color: _highlightedMessageId == msg.id
                                      ? RiffPalette.accent.withValues(
                                          alpha: 0.14,
                                        )
                                      : RiffPalette.accent.withValues(alpha: 0),
                                ),
                                child: MessageBubble(
                                  message: msg,
                                  isMe: isMe,
                                  showSender: conv.isGroup,
                                  startsRun: startsRun,
                                  endsRun: endsRun,
                                  showStatus: isMe,
                                  myId: _myId,
                                  onReactionTap: msg.isDeleted
                                      ? null
                                      : (emoji) => ctx
                                            .read<ChatCubit>()
                                            .toggleReaction(msg.id, emoji),
                                  onRetry: msg.hasFailed
                                      ? () => ctx
                                            .read<ChatCubit>()
                                            .retryMessage(msg.clientId!)
                                      : null,
                                  // Nothing to offer while a send is still in flight, or
                                  // once the message is gone: reacting to — or deleting
                                  // "for everyone" — a message the server has never
                                  // heard of means nothing.
                                  onQuoteTap: _jumpToMessage,
                                  // A message still in flight has no server id to quote,
                                  // and a deleted one has nothing left to answer.
                                  onSwipeReply:
                                      msg.isPending ||
                                          msg.hasFailed ||
                                          msg.isDeleted
                                      ? null
                                      : () => ctx
                                            .read<ChatCubit>()
                                            .startReplying(msg),
                                  onLongPress: msg.isPending || msg.isDeleted
                                      ? null
                                      : () => msg.hasFailed
                                            ? _showFailedOptions(
                                                ctx,
                                                msg.clientId!,
                                              )
                                            : _showMessageOptions(
                                                ctx,
                                                msg,
                                                isMe: isMe,
                                              ),
                                ),
                              );
                              if (!startsDay) return row;
                              return Column(
                                children: [
                                  _DayLabel(day: msg.createdAt),
                                  row,
                                ],
                              );
                            },
                          ),
                  ),
                  // Typing indicator (only for accepted chats)
                  if (!isRequest)
                    BlocBuilder<ChatCubit, ChatState>(
                      builder: (_, s) {
                        if (s is! ChatLoaded) return const SizedBox.shrink();
                        final anyTyping = s.typingUsers.entries.any(
                          (e) => e.value && e.key != _myId,
                        );
                        if (!anyTyping) return const SizedBox.shrink();
                        return Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _TypingDots(),
                          ),
                        );
                      },
                    ),
                  // Accept/Decline banner for requests; normal input for accepted chats
                  if (isRequest)
                    _RequestActionBar(
                      onAccept: () => _handleAccept(ctx),
                      onDecline: () => _handleDecline(ctx),
                    )
                  else
                    ChatInputBar(cubit: ctx.read<ChatCubit>()),
                ],
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Future<void> _handleAccept(BuildContext ctx) async {
    final chatCubit = ctx.read<ChatCubit>();
    final chatsListCubit = ctx.read<ChatsListCubit>();
    if (!await _answered(chatCubit.acceptRequest())) return;
    final s = chatCubit.state;
    if (s is ChatLoaded) chatsListCubit.acceptRequest(s.conversation);
  }

  /// Declining deletes the conversation, and the server tells this phone as
  /// well. Only the answer itself closes the page, or both would.
  bool _declining = false;

  Future<void> _handleDecline(BuildContext ctx) async {
    final convId = widget.conversation.id;
    final chatsListCubit = ctx.read<ChatsListCubit>();
    _declining = true;
    if (!await _answered(ctx.read<ChatCubit>().declineRequest())) {
      _declining = false;
      return;
    }
    chatsListCubit.removeRequest(convId);
    if (ctx.mounted) Navigator.pop(ctx);
  }

  /// Whether the server took the answer to a request. Says so when it did not,
  /// leaving the request there to be answered again.
  Future<bool> _answered(Future<void> request) async {
    try {
      await request;
    } catch (_) {
      if (mounted) {
        showRiffSnack(context, S.of(context).checkConnectionTryAgain);
      }
      return false;
    }
    return mounted;
  }

  Future<void> _showDeleteConvConfirm(BuildContext ctx) async {
    final s = S.of(ctx);
    final cubit = ctx.read<ChatCubit>();
    final confirmed = await showRiffConfirm(
      ctx,
      title: s.deleteConversationTitle,
      body: s.deleteConversationContent,
      cancelLabel: s.cancelBtn,
      confirmLabel: s.deleteBtn,
    );
    if (!confirmed) return;
    final deleted = await cubit.deleteConversation();
    if (!deleted && mounted) {
      showRiffSnack(context, s.couldNotDeleteConversation);
    }
  }

  /// Options for a message that never reached the server: send it again, or
  /// throw it away. Leaving the user with only "delete" would mean retyping.
  void _showFailedOptions(BuildContext ctx, String clientId) {
    final s = S.of(ctx);
    final cubit = ctx.read<ChatCubit>();
    showRiffSheet<void>(
      ctx,
      children: (sheet) => [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 8.h),
          child: Text(
            s.messageFailedSheetTitle,
            style: RiffText.s18.copyWith(color: RiffPalette.of(sheet).text),
          ),
        ),
        RiffSheetOption(
          icon: RiffIcons.retry,
          label: s.messageRetrySend,
          onTap: () {
            Navigator.pop(sheet);
            cubit.retryMessage(clientId);
          },
        ),
        RiffSheetOption(
          icon: RiffIcons.trash,
          label: s.messageDiscard,
          destructive: true,
          onTap: () {
            Navigator.pop(sheet);
            cubit.discardMessage(clientId);
          },
        ),
      ],
    );
  }

  /// Scrolls to the message a reply quotes.
  ///
  /// Only reaches messages already loaded — the quoted message may be far
  /// enough back that it hasn't been paged in, and there is no endpoint for
  /// "fetch around this id". In that case the tap does nothing rather than
  /// jumping somewhere arbitrary; scrolling up to load more history brings it
  /// into range.
  void _jumpToMessage(String messageId) {
    final state = context.read<ChatCubit>().state;
    if (state is! ChatLoaded) return;
    final index = state.messages.indexWhere((m) => m.id == messageId);
    if (index == -1 || !_scrollCtrl.hasClients) return;

    // The list is reverse:true, so index 0 sits at the bottom and the offset
    // grows going back in time. Bubbles vary in height, so this is an estimate
    // that lands the message on screen rather than an exact position.
    final target = (index * _estimatedBubbleExtent).clamp(
      0.0,
      _scrollCtrl.position.maxScrollExtent,
    );
    _scrollCtrl.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
    setState(() => _highlightedMessageId = messageId);
    // The highlight is a pointer, not a selection — it fades on its own so the
    // user doesn't have to dismiss it.
    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _highlightedMessageId = null);
    });
  }

  /// The emoji the signed-in user has on [msg], or null if they haven't
  /// reacted — a user holds at most one reaction per message.
  String? _myReactionEmoji(ChatMessage msg) {
    if (_myId.isEmpty) return null;
    for (final r in msg.reactions) {
      if (r.userId == _myId) return r.emoji;
    }
    return null;
  }

  /// The long-press sheet: react to any message, plus edit and delete on your
  /// own.
  ///
  /// Reactions come first and are available on everyone's messages — they're
  /// the thing you reach for most and the only thing you can do to someone
  /// else's message.
  void _showMessageOptions(
    BuildContext ctx,
    ChatMessage msg, {
    required bool isMe,
  }) {
    final s = S.of(ctx);
    final cubit = ctx.read<ChatCubit>();
    final myEmoji = _myReactionEmoji(msg);

    showRiffSheet<void>(
      ctx,
      children: (sheet) => [
        _ReactionPickerRow(
          selected: myEmoji,
          onPick: (emoji) {
            Navigator.pop(sheet);
            cubit.toggleReaction(msg.id, emoji);
          },
        ),
        RiffSheetOption(
          icon: RiffIcons.reply,
          label: s.replyMessageOption,
          onTap: () {
            Navigator.pop(sheet);
            cubit.startReplying(msg);
          },
        ),
        if (myEmoji != null)
          RiffSheetOption(
            icon: RiffIcons.close,
            label: s.removeReactionOption,
            onTap: () {
              Navigator.pop(sheet);
              // Toggling the emoji they already picked is how the server
              // clears it, so there's no separate "remove" call to make.
              cubit.toggleReaction(msg.id, myEmoji);
            },
          ),
        if (isMe && msg.canBeEdited)
          RiffSheetOption(
            icon: RiffIcons.edit,
            label: s.editMessageOption,
            onTap: () {
              Navigator.pop(sheet);
              cubit.startEditing(msg);
            },
          ),
        if (isMe)
          RiffSheetOption(
            icon: RiffIcons.trash,
            label: s.deleteMessageOption,
            destructive: true,
            onTap: () {
              Navigator.pop(sheet);
              cubit.deleteMessage(msg.id);
            },
          ),
        RiffSheetOption(
          icon: RiffIcons.close,
          label: s.cancelBtn,
          onTap: () => Navigator.pop(sheet),
        ),
      ],
    );
  }
}

// ─── Quick reaction picker ────────────────────────────────────────────────────

/// The row of emoji at the top of the long-press sheet.
///
/// A fixed short set rather than a full picker: these cover almost every
/// reaction anyone sends, and one tap beats a search field.
class _ReactionPickerRow extends StatelessWidget {
  static const emojis = ['❤️', '😂', '👍', '😮', '😢', '🙏'];

  final String? selected;
  final void Function(String emoji) onPick;

  const _ReactionPickerRow({required this.onPick, this.selected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final emoji in emojis)
            Semantics(
              button: true,
              selected: emoji == selected,
              child: GestureDetector(
                onTap: () => onPick(emoji),
                child: Container(
                  width: 48.r,
                  height: 48.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: emoji == selected
                        ? RiffPalette.accent
                        : RiffPalette.of(context).raised,
                  ),
                  child: Text(
                    emoji,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: 24.r),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Presence subtitle (Online / Last seen …) ─────────────────────────────────

class _PresenceSubtitle extends StatelessWidget {
  final Conversation conv;
  const _PresenceSubtitle({required this.conv});

  String _fmt(BuildContext context, DateTime? dt) {
    if (dt == null) return '';
    final s = S.of(context);
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return s.presenceLastSeenJustNow;
    if (diff.inMinutes < 60) return s.presenceLastSeenMinutes(diff.inMinutes);
    final hm =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    if (diff.inDays == 0) return s.presenceLastSeenTodayAt(hm);
    if (diff.inDays == 1) return s.presenceLastSeenYesterdayAt(hm);
    return s.presenceLastSeenDate('${dt.day}/${dt.month}');
  }

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    if (conv.isGroup) {
      return _line(
        conv.participants
            .map((m) => m.username ?? m.fullName ?? '')
            .where((name) => name.isNotEmpty)
            .join(', '),
        p.muted,
      );
    }
    final other = conv.otherUser;
    if (other == null) return const SizedBox.shrink();
    final text = other.isOnline
        ? S.of(context).presenceOnline
        : _fmt(context, other.lastSeen);
    if (text.isEmpty) return const SizedBox.shrink();
    return _line(text, other.isOnline ? p.accentText : p.muted);
  }

  Widget _line(String text, Color color) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: RiffText.s12.copyWith(color: color),
  );
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final Conversation conv;
  const _Header({required this.conv});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RiffAvatar(
          seed: conv.otherUser?.id ?? conv.id,
          imageUrl: conv.displayImageUrl,
          isGroup: conv.isGroup,
          isOnline: !conv.isGroup && (conv.otherUser?.isOnline ?? false),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                conv.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RiffText.label.copyWith(
                  color: RiffPalette.of(context).text,
                ),
              ),
              _PresenceSubtitle(conv: conv),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Today", "Yesterday" or a date, above the first message of that day.
class _DayLabel extends StatelessWidget {
  final DateTime day;
  const _DayLabel({required this.day});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // Counted in calendar days: 23:59 is "yesterday" two minutes later. UTC so
    // that a day with a clock change in it is still one day.
    final daysAgo = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    final label = switch (daysAgo) {
      0 => S.of(context).chatDayToday,
      1 => S.of(context).chatDayYesterday,
      _ => MaterialLocalizations.of(context).formatMediumDate(day),
    };
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Text(
        label,
        style: RiffText.s13.strong.copyWith(
          color: RiffPalette.of(context).muted,
        ),
      ),
    );
  }
}

/// Bubble-shaped blocks while the history loads.
class _LoadingThread extends StatelessWidget {
  const _LoadingThread();

  static const _rows = [
    (false, 190.0),
    (false, 130.0),
    (true, 220.0),
    (false, 160.0),
    (true, 120.0),
    (true, 200.0),
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      child: ListView(
        reverse: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.w),
        children: [
          for (final (isMe, width) in _rows.reversed)
            Padding(
              padding: EdgeInsets.only(top: 14.h),
              child: Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: RiffSkeleton(width: width, height: 42, radius: 21),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Animated typing dots ─────────────────────────────────────────────────────

class _TypingDots extends StatefulWidget {
  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: RiffPalette.of(context).surface,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < 3; i++) ...[
            _Dot(ctrl: _ctrl, delay: i * 0.3),
            if (i < 2) SizedBox(width: 4.w),
          ],
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final AnimationController ctrl;
  final double delay;
  const _Dot({required this.ctrl, required this.delay});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        final t = ((ctrl.value - delay) % 1.0).clamp(0.0, 1.0);
        final scale = 0.6 + 0.4 * (1 - (2 * t - 1).abs());
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 8.r,
            height: 8.r,
            decoration: BoxDecoration(
              color: RiffPalette.of(context).text,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}

// ─── Request info tile (shown at the top of the message list) ─────────────────

class _RequestInfoTile extends StatelessWidget {
  final Conversation conv;
  const _RequestInfoTile({required this.conv});

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final username = conv.otherUser?.username;
    return Padding(
      padding: EdgeInsets.fromLTRB(34.w, 24.h, 34.w, 20.h),
      child: Column(
        children: [
          RiffAvatar(
            seed: conv.otherUser?.id ?? conv.id,
            imageUrl: conv.displayImageUrl,
            isGroup: conv.isGroup,
            size: 128,
          ),
          SizedBox(height: 16.h),
          Text(
            conv.displayName,
            textAlign: TextAlign.center,
            style: RiffText.s24.copyWith(color: p.text),
          ),
          if (username != null && username != conv.displayName)
            Text('@$username', style: RiffText.s14.copyWith(color: p.muted)),
          SizedBox(height: 16.h),
          Text(
            S.of(context).requestInfoMessage(conv.displayName),
            textAlign: TextAlign.center,
            style: RiffText.s15.copyWith(color: p.muted),
          ),
        ],
      ),
    );
  }
}

// ─── Accept / Decline action bar (bottom of the screen for requests) ──────────

class _RequestActionBar extends StatefulWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  const _RequestActionBar({required this.onAccept, required this.onDecline});

  @override
  State<_RequestActionBar> createState() => _RequestActionBarState();
}

class _RequestActionBarState extends State<_RequestActionBar> {
  /// Which answer is on its way: true for accept, false for decline.
  bool? _answering;

  void _answer({required bool accept}) {
    setState(() => _answering = accept);
    accept ? widget.onAccept() : widget.onDecline();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    final isIdle = _answering == null;
    return DecoratedBox(
      decoration: BoxDecoration(color: p.background),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h),
          child: Row(
            children: [
              Expanded(
                child: RiffButton(
                  label: s.declineBtn,
                  kind: RiffButtonKind.quiet,
                  loading: _answering == false,
                  onPressed: isIdle ? () => _answer(accept: false) : null,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: RiffButton(
                  label: s.acceptBtn,
                  loading: _answering ?? false,
                  onPressed: isIdle ? () => _answer(accept: true) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
