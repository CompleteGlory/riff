import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/core/helpers/constants.dart';
import 'package:riff/core/helpers/shared_pref_helper.dart';
import 'package:riff/core/helpers/time_ago.dart';
import 'package:riff/core/networks/api_result.dart';
import 'package:riff/core/routing/animated_page_route.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/linkified_text.dart';
import 'package:riff/core/widgets/riff_icon.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/feed/Ui/widgets/report_sheet.dart';
import 'package:riff/features/home/feed/data/models/author.dart';
import 'package:riff/features/home/feed/data/models/comment.dart';
import 'package:riff/features/home/feed/logic/cubit/comments/comment_cubit.dart';
import 'package:riff/features/home/user_profile/ui/user_profile_screen.dart';
import 'package:riff/generated/l10n.dart';

/// The saved comment, keeping [fallbackAuthor] when the server didn't send one.
///
/// `POST /posts/:id/comments` returned the freshly inserted row *without*
/// loading its `user` relation, while `GET .../comments` returns it with the
/// author attached. Swapping the optimistic comment for that response wiped the
/// avatar — and the name — off the user's own comment the instant it posted;
/// the picture only came back on a reload, which reads the list endpoint.
///
/// The API returns the author now too. This stays as the belt-and-braces half:
/// it fixes the app before that deploy lands, covers older builds still in the
/// wild, and stops the response from ever downgrading what is already on screen.
Comment commentWithAuthorFallback(Comment comment, Author fallbackAuthor) =>
    comment.author != null ? comment : comment.copyWith(author: fallbackAuthor);

/// Opens a post's comments. [onCountChanged] hears how many there are once
/// they load, and again whenever one is added or deleted.
Future<void> showComments(
  BuildContext context, {
  required String postId,
  required ValueChanged<int> onCountChanged,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: RiffPalette.of(context).surface,
  barrierColor: RiffPalette.scrim,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
  ),
  clipBehavior: Clip.antiAlias,
  builder: (_) => FractionallySizedBox(
    heightFactor: .82,
    child: CommentsSheet(postId: postId, onCountChanged: onCountChanged),
  ),
);

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({
    super.key,
    required this.postId,
    required this.onCountChanged,
  });

  final String postId;
  final ValueChanged<int> onCountChanged;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _input = TextEditingController();
  final CommentCubit _cubit = getIt<CommentCubit>();

  List<Comment>? _comments;
  bool _failed = false;
  bool _sending = false;
  String _myId = '';
  String? _myPhoto;

  /// The comment whose heart is bursting after a double tap.
  int? _burst;

  @override
  void initState() {
    super.initState();
    _load();
    _loadMe();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    final result = await _cubit.getPostComments(widget.postId);
    if (!mounted) return;
    result.when(
      success: (comments) {
        setState(() => _comments = List.of(comments));
        widget.onCountChanged(comments.length);
      },
      failure: (_) => setState(() => _failed = true),
    );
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

  /// Not on the server yet. Real ids are positive.
  static bool _isPending(Comment comment) => (comment.id ?? 0) < 0;

  void _replace(int? id, Comment Function(Comment) change) {
    final list = _comments;
    final index = list?.indexWhere((c) => c.id == id) ?? -1;
    if (index != -1) setState(() => list![index] = change(list[index]));
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    final comments = _comments;
    if (text.isEmpty || _sending || comments == null) return;

    final me = Author(
      id: _myId.isEmpty ? 'me' : _myId,
      fullName: S.of(context).youLabel,
      username: '',
      profileImageUrl: _myPhoto,
    );
    final draft = Comment(
      id: -DateTime.now().millisecondsSinceEpoch,
      content: text,
      author: me,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    setState(() {
      _sending = true;
      comments.insert(0, draft);
      _input.clear();
    });

    final result = await _cubit.createComment(widget.postId, text);
    // Deliberately no early return for a closed sheet. It can be swiped away
    // mid-send while the post underneath still shows the count, so
    // `onCountChanged` has to run either way.
    result.when(
      success: (comment) {
        if (mounted) {
          _replace(draft.id, (_) => commentWithAuthorFallback(comment, me));
        }
        widget.onCountChanged(comments.length);
      },
      failure: (_) {
        if (!mounted) return;
        setState(() {
          comments.remove(draft);
          // Handed back rather than lost, unless something new was started.
          if (_input.text.isEmpty) _input.text = text;
        });
        showRiffSnack(context, S.of(context).failedToSendComment);
      },
    );
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _toggleLike(Comment comment) async {
    if (_isPending(comment)) return;
    final liked = comment.isLiked ?? false;
    Comment change(Comment c, bool like) => c.copyWith(
      isLiked: like,
      likesCount: ((c.likesCount ?? 0) + (like ? 1 : -1)).clamp(0, 1 << 31),
    );
    _replace(comment.id, (c) => change(c, !liked));

    final id = comment.id.toString();
    final result = liked
        ? await _cubit.unlikeComment(id)
        : await _cubit.likeComment(id);
    if (!mounted) return;
    result.when(
      success: (_) {},
      failure: (_) {
        _replace(comment.id, (c) => change(c, liked));
        showRiffSnack(context, S.of(context).failedToUpdateLike);
      },
    );
  }

  void _onDoubleTap(Comment comment) {
    if (_isPending(comment)) return;
    // The heart plays either way, but only ever adds a like.
    if (!(comment.isLiked ?? false)) _toggleLike(comment);
    setState(() => _burst = comment.id);
  }

  Future<void> _delete(Comment comment) async {
    final s = S.of(context);
    final confirmed = await showRiffConfirm(
      context,
      title: s.deleteCommentTitle,
      body: s.areYouSureDeleteComment,
      cancelLabel: s.cancelBtn,
      confirmLabel: s.deleteBtn,
    );
    if (!confirmed) return;
    final result = await _cubit.deleteComment(comment.id.toString());
    result.when(
      success: (_) {
        _comments?.removeWhere((c) => c.id == comment.id);
        widget.onCountChanged(_comments?.length ?? 0);
        if (!mounted) return;
        setState(() {});
        showRiffSnack(context, s.commentDeleted, icon: RiffIcons.check);
      },
      failure: (_) {
        if (mounted) showRiffSnack(context, s.failedToDeleteComment);
      },
    );
  }

  Future<void> _edit(Comment comment) async {
    final text = await showRiffSheet<String>(
      context,
      children: (_) => [_EditComment(comment.content ?? '')],
    );
    if (text == null || text == comment.content || !mounted) return;
    final s = S.of(context);
    _replace(comment.id, (c) => c.copyWith(content: text));
    final result = await _cubit.updateComment(comment.id.toString(), text);
    if (!mounted) return;
    result.when(
      success: (_) =>
          showRiffSnack(context, s.commentUpdated, icon: RiffIcons.check),
      failure: (_) {
        _replace(comment.id, (c) => c.copyWith(content: comment.content));
        showRiffSnack(context, s.failedToUpdateComment);
      },
    );
  }

  void _openOptions(Comment comment) {
    if (_isPending(comment)) return;
    final s = S.of(context);
    showRiffSheet<void>(
      context,
      children: (sheet) {
        void pick(VoidCallback action) {
          Navigator.pop(sheet);
          if (mounted) action();
        }

        return [
          if (_myId.isNotEmpty && comment.author?.id == _myId) ...[
            RiffSheetOption(
              icon: RiffIcons.edit,
              label: s.editLabel,
              onTap: () => pick(() => _edit(comment)),
            ),
            RiffSheetOption(
              icon: RiffIcons.trash,
              label: s.deleteBtn,
              destructive: true,
              onTap: () => pick(() => _delete(comment)),
            ),
          ] else
            RiffSheetOption(
              icon: RiffIcons.flag,
              label: s.reportLabel,
              onTap: () => pick(
                () => showReportSheet(
                  context,
                  target: ReportTarget.comment,
                  id: comment.id.toString(),
                ),
              ),
            ),
        ];
      },
    );
  }

  void _openProfile(Comment comment) {
    final id = comment.author?.id;
    if (id == null || id == 'me') return;
    Navigator.push(
      context,
      FadeSlidePageRoute(
        page: withHomeCubit(context, UserProfileScreen(userId: id)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Its own messenger: the app's draws its messages on the screen below,
    // where this sheet covers them.
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // Inside the messenger, so that messages find it.
        body: Builder(builder: _content),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final comments = _comments;
    return Column(
      children: [
        Container(
          width: 38.w,
          height: 4,
          margin: EdgeInsets.only(top: 10.h, bottom: 12.h),
          decoration: BoxDecoration(
            color: p.line,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
          child: Row(
            children: [
              Text(
                s.commentsLabel,
                style: RiffText.s18.copyWith(color: p.text),
              ),
              if (comments != null && comments.isNotEmpty) ...[
                SizedBox(width: 9.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: p.raised,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    '${comments.length}',
                    style: RiffText.s13.copyWith(color: p.text),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(child: _list(p, s)),
        _composer(p, s),
      ],
    );
  }

  Widget _list(RiffPalette p, S s) {
    final comments = _comments;
    if (comments == null && _failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              s.failedToLoadComments,
              style: RiffText.s15.copyWith(color: p.muted),
            ),
            SizedBox(height: 12.h),
            RiffButton(
              label: s.retryBtn,
              kind: RiffButtonKind.quiet,
              small: true,
              onPressed: _load,
            ),
          ],
        ),
      );
    }
    if (comments == null) {
      return ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: 4,
        itemBuilder: (_, _) => Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: const RiffPersonSkeleton(),
        ),
      );
    }
    if (comments.isEmpty) {
      return RiffEmptyState(
        art: RiffArt.microphone,
        title: s.noCommentsYet,
        body: s.beFirstToSaySomething,
      );
    }
    return ListView.builder(
      padding: EdgeInsets.only(bottom: 12.h),
      itemCount: comments.length,
      itemBuilder: (_, i) {
        final comment = comments[i];
        return _CommentRow(
          key: ValueKey(comment.id),
          comment: comment,
          pending: _isPending(comment),
          burst: _burst == comment.id,
          onBurstEnd: () => setState(() => _burst = null),
          onLike: () => _toggleLike(comment),
          onDoubleTap: () => _onDoubleTap(comment),
          onOptions: () => _openOptions(comment),
          onProfile: () => _openProfile(comment),
        );
      },
    );
  }

  Widget _composer(RiffPalette p, S s) => Container(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: p.line)),
    ),
    padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
    child: SafeArea(
      top: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              style: RiffText.s15.copyWith(color: p.text),
              cursorColor: p.accentText,
              decoration: InputDecoration(
                hintText: s.addAComment,
                hintStyle: RiffText.s15.copyWith(color: p.muted),
                filled: true,
                fillColor: p.raised,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22.r),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22.r),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          ValueListenableBuilder(
            valueListenable: _input,
            builder: (_, value, _) => RiffRoundButton(
              icon: RiffIcons.up,
              label: s.sendComment,
              filled: true,
              onPressed:
                  value.text.trim().isEmpty || _sending || _comments == null
                  ? null
                  : _send,
            ),
          ),
        ],
      ),
    ),
  );
}

class _CommentRow extends StatelessWidget {
  const _CommentRow({
    super.key,
    required this.comment,
    required this.pending,
    required this.burst,
    required this.onBurstEnd,
    required this.onLike,
    required this.onDoubleTap,
    required this.onOptions,
    required this.onProfile,
  });

  final Comment comment;
  final bool pending;
  final bool burst;
  final VoidCallback onBurstEnd;
  final VoidCallback onLike;
  final VoidCallback onDoubleTap;
  final VoidCallback onOptions;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final p = RiffPalette.of(context);
    final s = S.of(context);
    final liked = comment.isLiked ?? false;
    final likes = comment.likesCount ?? 0;
    final small = RiffText.s13.copyWith(color: p.muted);
    final text = RiffText.s15.copyWith(color: p.text);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: onDoubleTap,
      onLongPress: onOptions,
      child: Opacity(
        opacity: pending ? .55 : 1,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 8.h, 4.w, 4.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: onProfile,
                    child: RiffAvatar(
                      seed: comment.author?.id ?? '',
                      imageUrl: comment.author?.profileImageUrl,
                      size: 38,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: onProfile,
                          child: Text(
                            comment.author?.fullName ?? s.unknown,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        LinkifiedText(
                          text: comment.content ?? '',
                          style: text,
                          linkStyle: text.copyWith(color: p.accentText),
                        ),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 14.w,
                          children: [
                            Text(timeAgo(comment.createdAt), style: small),
                            if (likes > 0)
                              Text(s.commentLikes(likes), style: small),
                            if (!pending)
                              IconButton(
                                tooltip: s.commentOptionsLabel,
                                visualDensity: VisualDensity.compact,
                                onPressed: onOptions,
                                icon: RiffIcon(
                                  RiffIcons.more,
                                  size: 18.r,
                                  color: p.muted,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!pending)
                    IconButton(
                      tooltip: liked ? s.unlike : s.likeBtn,
                      onPressed: onLike,
                      icon: RiffIcon(
                        liked ? RiffIcons.heartFilled : RiffIcons.heart,
                        size: 19.r,
                        color: liked ? RiffPalette.danger : p.muted,
                      ),
                    ),
                ],
              ),
            ),
            if (burst)
              IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 700),
                  onEnd: onBurstEnd,
                  builder: (_, t, child) => Opacity(
                    opacity: t < .6 ? 1 : (1 - t) / .4,
                    child: Transform.scale(
                      scale: Curves.easeOutBack.transform(
                        (t * 2.5).clamp(0, 1),
                      ),
                      child: child,
                    ),
                  ),
                  child: RiffIcon(
                    RiffIcons.heartFilled,
                    size: 56.r,
                    color: RiffPalette.danger,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Pops with the new text.
class _EditComment extends StatefulWidget {
  const _EditComment(this.text);

  final String text;

  @override
  State<_EditComment> createState() => _EditCommentState();
}

class _EditCommentState extends State<_EditComment> {
  late final _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.editCommentTitle,
            style: RiffText.s18.copyWith(color: RiffPalette.of(context).text),
          ),
          SizedBox(height: 14.h),
          RiffField(
            label: s.yourComment,
            controller: _text,
            minLines: 2,
            maxLines: 5,
            onRaised: true,
            capitalization: TextCapitalization.sentences,
          ),
          SizedBox(height: 16.h),
          ValueListenableBuilder(
            valueListenable: _text,
            builder: (_, value, _) => RiffButton(
              label: s.updateBtn,
              onPressed: value.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(context, value.text.trim()),
            ),
          ),
        ],
      ),
    );
  }
}
