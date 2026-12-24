import 'package:flutter/material.dart';
import 'package:riff/features/home/feed/Ui/widgets/post/post_item.dart';
import 'package:riff/features/home/feed/data/models/post.dart';
import 'package:riff/generated/l10n.dart';

/// The most-viewed post of the last three days, marked as such.
class TrendingPostCard extends StatelessWidget {
  const TrendingPostCard({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) =>
      PostItem(post: post, label: S.of(context).trendingLabel);
}
