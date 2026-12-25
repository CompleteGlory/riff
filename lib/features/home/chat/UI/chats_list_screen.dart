// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/features/home/chat/data/models/chat_models.dart';
import 'package:riff/features/home/chat/logic/cubit/chats_list_cubit.dart';
import 'package:riff/features/home/chat/logic/cubit/user_search_cubit.dart';
import 'package:riff/features/home/chat/logic/cubit/chat_cubit.dart';
import 'package:riff/features/home/chat/UI/chat_detail_screen.dart';
import 'package:riff/features/home/chat/UI/create_group_screen.dart';
import 'package:riff/features/home/chat/data/repos/chat_repo.dart';
import 'package:riff/features/home/chat/data/services/chat_socket_service.dart';
import 'package:riff/features/home/search/data/models/search_user.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/widgets/offline_banner.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _myId = '';

  // User search state

  // IDs of users already in a conversation (to exclude from user results)
  Set<String> _existingUserIds = {};

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    context.read<ChatsListCubit>().load();
    _searchCtrl.addListener(_onQueryChanged);
    _loadMyId();
  }

  Future<void> _loadMyId() async {
    final id =
        await SharedPrefHelper.getString(SharedPrefKeys.userId) as String? ??
        '';
    if (mounted) setState(() => _myId = id);
  }

  /// Owned by the State, not created inside `build`.
  ///
  /// A `BlocProvider` created in `build` sits *below* this element, and
  /// `context.read` walks upward — so a State method reading it that way finds
  /// nothing and throws on the first keystroke. Holding it here and handing it
  /// down with `BlocProvider.value` gives both the State and the subtree the
  /// same instance.
  late final UserSearchCubit _userSearch = getIt<UserSearchCubit>();

  void _onQueryChanged() {
    final q = _searchCtrl.text.trim();
    setState(() => _query = q.toLowerCase());

    // Debounce, request and result-ordering all live on the cubit now.
    _userSearch.search(q);
  }

  void _showConvOptions(BuildContext ctx, Conversation conv) {
    final s = S.of(ctx);
    final username = conv.otherUser?.username;
    showRiffSheet<void>(
      ctx,
      children: (sheet) => [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 14.h),
          child: Row(
            children: [
              _ConvAvatar(conv: conv, size: 48),
              SizedBox(width: 13.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conv.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RiffText.s15.copyWith(
                        color: RiffPalette.of(sheet).text,
                      ),
                    ),
                    if (username != null && username != conv.displayName)
                      Text(
                        '@$username',
                        style: RiffText.s13.copyWith(
                          color: RiffPalette.of(sheet).muted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        RiffSheetOption(
          icon: RiffIcons.trash,
          label: s.deleteForEveryoneBtn,
          destructive: true,
          onTap: () {
            Navigator.pop(sheet);
            _confirmDeleteConv(ctx, conv);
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

  Future<void> _confirmDeleteConv(BuildContext ctx, Conversation conv) async {
    final s = S.of(ctx);
    final cubit = ctx.read<ChatsListCubit>();
    final confirmed = await showRiffConfirm(
      ctx,
      title: s.deleteConversationTitle,
      body: s.deleteConversationContent,
      cancelLabel: s.cancelBtn,
      confirmLabel: s.deleteBtn,
    );
    if (!confirmed) return;

    // One call: the cubit deletes and updates its own list, so the row cannot
    // disappear without the server agreeing.
    var deleted = false;
    try {
      deleted = await cubit.deleteConversation(conv.id);
    } catch (_) {
      // Reported below, the same as a refusal.
    }
    if (!mounted) return;
    if (deleted) {
      showRiffSnack(context, s.conversationDeleted, icon: RiffIcons.check);
    } else {
      showRiffSnack(context, s.couldNotDeleteConversation);
    }
  }

  @override
  void dispose() {
    _userSearch.close();
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openChat(Conversation conv) async {
    // Zero out the badge immediately so it feels instant
    context.read<ChatsListCubit>().markConversationRead(conv.id);

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<ChatsListCubit>()),
            BlocProvider(
              create: (_) =>
                  ChatCubit(getIt<ChatRepo>(), getIt<ChatSocketService>()),
            ),
          ],
          child: ChatDetailScreen(conversation: conv),
        ),
      ),
    );

    // On return: instantly zero the opened chat's badge, then do a full
    // refresh so counts for *other* conversations that got messages while
    // we were chatting are also accurate.
    if (mounted) {
      context.read<ChatsListCubit>().markConversationRead(conv.id);
      context.read<ChatsListCubit>().refresh();
    }
  }

  /// Opens a message request — does NOT mark as read (user hasn't accepted yet).
  Future<void> _openRequest(Conversation req) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<ChatsListCubit>()),
            BlocProvider(
              create: (_) =>
                  ChatCubit(getIt<ChatRepo>(), getIt<ChatSocketService>()),
            ),
          ],
          child: ChatDetailScreen(conversation: req),
        ),
      ),
    );
  }

  /// Guards against a second `POST /conversations/direct` going out while the
  /// first is still in flight. The endpoint checks for an existing conversation
  /// and creates one if absent, so two concurrent calls both find nothing and
  /// both create — which is how a user ends up listed twice, once with the

  Future<void> _startChat(SearchUser user) async {
    // The re-entrancy guard moved to the cubit with the operation: it protects
    // that cubit's list from two taps prepending the same thread twice.
    final conv = await context.read<ChatsListCubit>().startDirectConversation(
      user.id,
    );
    if (!mounted) return;
    if (conv != null) {
      _openChat(conv);
    } else {
      showRiffSnack(context, S.of(context).couldNotStartConversation);
    }
  }

  List<Conversation> _filterConvs(List<Conversation> list) {
    if (_query.isEmpty) return list;
    return list
        .where((c) => c.displayName.toLowerCase().contains(_query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // Owned by this screen, not the app: the search field's debounce and
    // results are this screen's, and a factory hands out a fresh one so two
    // search fields never clear each other.
    return BlocProvider<UserSearchCubit>.value(
      value: _userSearch,
      // `Builder` is load-bearing, not decoration. Calling `_buildBody(context)`
      // directly hands it the context from *above* this provider, so any
      // `context.watch<UserSearchCubit>()` inside walks up past it and throws
      // ProviderNotFoundException. That is not theoretical: it crashed the
      // chat list in production the moment anyone typed in the search field,
      // because the only such lookup sits behind `if (_query.isNotEmpty)`.
      // `create_group_screen` has always had this Builder, which is why the
      // identical code there never failed.
      child: Builder(builder: (context) => _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: RiffAppBar(
        large: true,
        title: s.chatMessagesTitle,
        actions: [
          IconButton(
            tooltip: s.newGroupTitle,
            icon: const RiffIcon(RiffIcons.group),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<ChatsListCubit>(),
                  child: const CreateGroupScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RiffColumn(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 12.h),
              child: RiffSearchField(
                controller: _searchCtrl,
                hint: s.searchConversationsHint,
              ),
            ),
            if (_query.isEmpty)
              TabBar(
                controller: _tabs,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: s.chatTabChats),
                  Tab(text: s.chatTabRequests),
                ],
                labelStyle: RiffText.s15,
                unselectedLabelStyle: RiffText.s15,
                labelColor: p.text,
                unselectedLabelColor: p.muted,
                labelPadding: EdgeInsets.symmetric(horizontal: 12.w),
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                indicatorColor: p.accentText,
                indicatorWeight: 3,
                dividerColor: p.line,
              ),

            // Loading indicator for user search
            BlocBuilder<UserSearchCubit, UserSearchState>(
              builder: (_, search) => search.isSearching
                  ? LinearProgressIndicator(
                      minHeight: 2,
                      color: p.accentText,
                      backgroundColor: p.line,
                    )
                  : const SizedBox.shrink(),
            ),

            // Says which list is a snapshot; the global banner says why.
            BlocBuilder<ChatsListCubit, ChatsListState>(
              builder: (ctx, _) {
                final cubit = ctx.read<ChatsListCubit>();
                if (!cubit.isShowingCached) return const SizedBox.shrink();
                return OfflineCachedNotice(savedAt: cubit.cacheSavedAt);
              },
            ),

            Expanded(
              child: BlocBuilder<ChatsListCubit, ChatsListState>(
                builder: (ctx, state) {
                  // Build the set of user IDs already in conversations
                  if (state is ChatsListLoaded) {
                    _existingUserIds = state.conversations
                        .where((c) => c.type == 'direct' && c.otherUser != null)
                        .map((c) => c.otherUser!.id)
                        .toSet();
                  }

                  if (_query.isNotEmpty) {
                    return _SearchResults(
                      query: _query,
                      state: state,
                      userResults: context
                          .watch<UserSearchCubit>()
                          .state
                          .results,
                      existingUserIds: _existingUserIds,
                      onConvTap: _openChat,
                      onUserTap: _startChat,
                      filterConvs: _filterConvs,
                      myId: _myId,
                    );
                  }

                  // Normal tabs view
                  if (state is ChatsListLoading) {
                    return const _LoadingRows();
                  }
                  if (state is ChatsListError) {
                    return RiffEmptyState(
                      art: RiffArt.techno,
                      title: s.somethingWentWrong,
                      body: s.checkConnectionTryAgain,
                      actionLabel: s.retryBtn,
                      onAction: () => ctx.read<ChatsListCubit>().load(),
                    );
                  }
                  if (state is ChatsListLoaded) {
                    return TabBarView(
                      controller: _tabs,
                      children: [
                        _ConversationList(
                          conversations: state.conversations,
                          onTap: _openChat,
                          onLongPress: (conv) =>
                              _showConvOptions(context, conv),
                          myId: _myId,
                        ),
                        _RequestList(
                          requests: state.requests,
                          onTap: _openRequest,
                        ),
                      ],
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
/// Shown while the user is typing — merges filtered conversations with user search results.
class _SearchResults extends StatelessWidget {
  final String query;
  final ChatsListState state;
  final List<SearchUser> userResults;
  final Set<String> existingUserIds;
  final ValueChanged<Conversation> onConvTap;
  final Future<void> Function(SearchUser) onUserTap;
  final List<Conversation> Function(List<Conversation>) filterConvs;
  final String myId;

  const _SearchResults({
    required this.query,
    required this.state,
    required this.userResults,
    required this.existingUserIds,
    required this.onConvTap,
    required this.onUserTap,
    required this.filterConvs,
    required this.myId,
  });

  @override
  Widget build(BuildContext context) {
    final matchingConvs = state is ChatsListLoaded
        ? filterConvs((state as ChatsListLoaded).conversations)
        : <Conversation>[];

    // Users not already in a conversation
    final newUsers = userResults
        .where((u) => !existingUserIds.contains(u.id))
        .toList();

    if (matchingConvs.isEmpty && newUsers.isEmpty && state is ChatsListLoaded) {
      return RiffEmptyState(
        art: RiffArt.hang,
        title: S.of(context).noResultsForQuery(query),
        body: S.of(context).searchTryAnotherName,
      );
    }

    return ListView(
      children: [
        // Matching existing conversations
        if (matchingConvs.isNotEmpty) ...[
          RiffSectionLabel(S.of(context).conversationsSectionLabel),
          ...matchingConvs.map(
            (c) => _ConvTile(conv: c, onTap: onConvTap, myId: myId),
          ),
        ],

        // Users to start a new chat with
        if (newUsers.isNotEmpty) ...[
          RiffSectionLabel(S.of(context).peopleSection),
          ...newUsers.map((u) => _UserTile(user: u, onTap: onUserTap)),
        ],
      ],
    );
  }
}

/// Tile for a user who doesn't have an existing conversation — shows a "Message" button.
class _UserTile extends StatefulWidget {
  final SearchUser user;
  final Future<void> Function(SearchUser) onTap;
  const _UserTile({required this.user, required this.onTap});

  @override
  State<_UserTile> createState() => _UserTileState();
}

class _UserTileState extends State<_UserTile> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final hasName = user.fullName.isNotEmpty;
    return RiffPersonRow(
      seed: user.id,
      imageUrl: user.profileImageUrl,
      name: hasName ? user.fullName : '@${user.username}',
      subtitle: hasName ? '@${user.username}' : null,
      trailing: RiffButton(
        label: S.of(context).messageBtn,
        kind: RiffButtonKind.quiet,
        small: true,
        loading: _loading,
        onPressed: () async {
          setState(() => _loading = true);
          await widget.onTap(user);
          if (mounted) setState(() => _loading = false);
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _ConversationList extends StatelessWidget {
  final List<Conversation> conversations;
  final ValueChanged<Conversation> onTap;
  final void Function(Conversation)? onLongPress;
  final String myId;

  const _ConversationList({
    required this.conversations,
    required this.onTap,
    required this.myId,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    if (conversations.isEmpty) {
      return RiffEmptyState(
        art: RiffArt.microphone,
        title: S.of(context).chatsEmptyTitle,
        body: S.of(context).chatsEmptyBody,
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<ChatsListCubit>().refresh(),
      color: RiffPalette.of(context).accentText,
      backgroundColor: RiffPalette.of(context).raised,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        itemCount: conversations.length,
        itemBuilder: (_, i) => _ConvTile(
          conv: conversations[i],
          onTap: onTap,
          myId: myId,
          onLongPress: onLongPress != null
              ? () => onLongPress!(conversations[i])
              : null,
        ),
      ),
    );
  }
}

class _ConvTile extends StatelessWidget {
  final Conversation conv;
  final ValueChanged<Conversation> onTap;
  final String myId;
  final VoidCallback? onLongPress;
  const _ConvTile({
    required this.conv,
    required this.onTap,
    required this.myId,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = RiffPalette.of(context);
    final rawPreview = conv.latestMessage?.preview ?? '';
    final isMine = myId.isNotEmpty && conv.latestMessage?.sender?.id == myId;
    final preview = rawPreview.isNotEmpty && isMine
        ? s.chatPreviewYou(rawPreview)
        : rawPreview;
    final time = conv.latestMessage?.createdAt ?? conv.lastMessageAt;
    final hasUnread = conv.unreadCount > 0;

    return InkWell(
      onTap: () => onTap(conv),
      onLongPress: onLongPress,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
        child: Row(
          children: [
            _ConvAvatar(conv: conv),
            SizedBox(width: 13.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conv.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RiffText.label.copyWith(color: p.text),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      if (time != null)
                        Text(
                          _shortTime(context, time),
                          style: RiffText.s12.copyWith(
                            color: hasUnread ? p.accentText : p.muted,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              (hasUnread ? RiffText.s14.strong : RiffText.s14)
                                  .copyWith(
                                    color: hasUnread ? p.text : p.muted,
                                  ),
                        ),
                      ),
                      if (hasUnread) ...[
                        SizedBox(width: 10.w),
                        _UnreadBadge(count: conv.unreadCount),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _shortTime(BuildContext context, DateTime dt) {
    final now = DateTime.now();
    final daysAgo = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(dt.year, dt.month, dt.day)).inDays;
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (daysAgo <= 0) {
      return '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}';
    }
    if (daysAgo == 1) return S.of(context).chatDayYesterday;
    if (daysAgo < 7) return DateFormat.E(locale).format(dt);
    return '${dt.day}/${dt.month}';
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;
  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minWidth: 20.r, minHeight: 20.r),
    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: RiffPalette.accent,
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Text(
      count > 99 ? '99+' : '$count',
      style: RiffText.s12.strong.copyWith(color: RiffPalette.ink),
    ),
  );
}

class _ConvAvatar extends StatelessWidget {
  final Conversation conv;
  final double size;
  const _ConvAvatar({required this.conv, this.size = 58});

  @override
  Widget build(BuildContext context) => RiffAvatar(
    seed: conv.otherUser?.id ?? conv.id,
    imageUrl: conv.displayImageUrl,
    size: size,
    isGroup: conv.isGroup,
    isOnline: !conv.isGroup && (conv.otherUser?.isOnline ?? false),
  );
}

/// Row-shaped blocks while the list loads.
class _LoadingRows extends StatelessWidget {
  const _LoadingRows();

  @override
  Widget build(BuildContext context) => ListView.builder(
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.symmetric(vertical: 6.h),
    itemCount: 7,
    itemBuilder: (_, __) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
      child: Row(
        children: [
          Container(
            width: 54.r,
            height: 54.r,
            decoration: BoxDecoration(
              color: RiffPalette.of(context).raised,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 13.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RiffSkeleton(width: 140, height: 14),
              SizedBox(height: 9.h),
              const RiffSkeleton(width: 220, height: 12),
            ],
          ),
        ],
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
class _RequestList extends StatelessWidget {
  final List<Conversation> requests;
  final ValueChanged<Conversation> onTap;

  const _RequestList({required this.requests, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return RiffEmptyState(
        art: RiffArt.choir,
        title: S.of(context).noMessageRequests,
        body: S.of(context).requestsEmptyBody,
      );
    }
    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      itemCount: requests.length,
      itemBuilder: (_, i) =>
          _ConvTile(conv: requests[i], onTap: onTap, myId: ''),
    );
  }
}
