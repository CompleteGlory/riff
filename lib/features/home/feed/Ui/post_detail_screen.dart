import 'dart:async';

import 'package:flutter/material.dart';
import 'package:riff/core/logic/post_deletion.dart';
import 'package:riff/core/logic/post_events.dart';
import 'package:riff/core/themes/riff_palette.dart';
import 'package:riff/core/widgets/riff_ui.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_item.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/generated/l10n.dart';
import 'package:riff/core/widgets/riff_layout.dart';

/// One post on a screen of its own.
class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.post});

  final Post post;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late final StreamSubscription<String> _deletions;
  late final StreamSubscription<String> _blocks;
  late final StreamSubscription<Post> _edits;
  late Post _post = widget.post;

  @override
  void initState() {
    super.initState();
    // Deleted from its own menu, or its author was blocked from the profile on
    // top of this: there is nothing left to show.
    _deletions = PostEvents.deletions.listen((id) {
      if (id == widget.post.id.toString()) _leave();
    });
    _blocks = PostEvents.blockedAuthors.listen((id) {
      if (id == (widget.post.author?.id ?? widget.post.authorId)) {
        _leave();
      }
    });
    _edits = PostEvents.edits.listen((edited) {
      if (!mounted) return;
      setState(() => _post = applyPostEdit([_post], edited).single);
    });
  }

  void _leave() {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route != null) Navigator.removeRoute(context, route);
  }

  @override
  void dispose() {
    _deletions.cancel();
    _blocks.cancel();
    _edits.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: RiffPalette.of(context).background,
    appBar: RiffAppBar(title: S.of(context).postScreenTitle),
    body: RiffColumn(
      maxWidth: riffPostColumn(context),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: PostItem(post: _post, disableTap: true),
        ),
      ),
    ),
  );
}
