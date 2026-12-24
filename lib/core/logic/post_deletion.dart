import 'package:riff/features/home/feed/data/models/post.dart';

/// Applies a deletion to a list of posts held by a cubit.
///
/// Two things happen to a list when a post is deleted:
///
/// * the post itself goes;
/// * any *share* of it stays, but loses the post it was quoting — the API keeps
///   the share row and flags it, so the client marks it here too rather than
///   waiting for a refetch that may never come (offline) or may be a while off
///   (a list already on screen).
///
/// Returns a new list; the input is not modified. The result is identical to
/// the input when the deleted post isn't in it, so callers can skip emitting.
List<Post> applyPostDeletion(List<Post> posts, String deletedPostId) =>
    _without(posts, (post) => post.id.toString() == deletedPostId);

/// The same for everything by [authorId], once they are blocked.
///
/// A share of theirs stays with its quote marked unavailable, which is what the
/// server answers from then on.
List<Post> applyAuthorBlock(List<Post> posts, String authorId) =>
    _without(posts, (post) => (post.author?.id ?? post.authorId) == authorId);

/// Puts an edit into every copy of the post, quoted ones included. Returns the
/// same list when the post isn't in it.
List<Post> applyPostEdit(List<Post> posts, Post edited) {
  var changed = false;
  final result = <Post>[];
  for (final post in posts) {
    final original = post.originalPost;
    if (post.id == edited.id) {
      changed = true;
      result.add(withEdit(post, edited));
    } else if (original != null && original.id == edited.id) {
      changed = true;
      result.add(post.copyWith(originalPost: withEdit(original, edited)));
    } else {
      result.add(post);
    }
  }
  return changed ? result : posts;
}

/// [post] with the words and media of [edited]; likes and the rest stay.
Post withEdit(Post post, Post edited) => post.copyWith(
  content: edited.content,
  media: edited.media ?? const [],
  updatedAt: edited.updatedAt,
);

List<Post> _without(List<Post> posts, bool Function(Post post) isGone) {
  var changed = false;
  final result = <Post>[];

  for (final post in posts) {
    if (isGone(post)) {
      changed = true;
      continue;
    }
    final original = post.originalPost;
    if (original != null && isGone(original)) {
      changed = true;
      result.add(
        post.copyWith(clearOriginalPost: true, originalPostDeleted: true),
      );
      continue;
    }
    result.add(post);
  }

  return changed ? result : posts;
}
