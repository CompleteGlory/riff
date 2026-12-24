import 'dart:async';

import 'package:riff/features/home/feed/data/models/post.dart';

/// App-wide notifications about posts that changed or are gone.
///
/// A post can be on screen in several places at once — the feed, reels,
/// discover, the author's own profile — and each of those lists is owned by a
/// different cubit, most of them registered as factories, so the widget that
/// deleted the post has no way to reach the others. Instead the delete is
/// announced here and every list that holds posts drops it locally (and prunes
/// it from its offline cache) without waiting for a refetch, which also means
/// the post stays gone while offline.
class PostEvents {
  const PostEvents._();

  static final StreamController<String> _deleted =
      StreamController<String>.broadcast();

  /// Ids of posts that have been deleted, as they are deleted.
  static Stream<String> get deletions => _deleted.stream;

  /// Announce that [postId] was deleted server-side.
  static void notifyDeleted(String postId) {
    if (!_deleted.isClosed) _deleted.add(postId);
  }

  static final StreamController<String> _blocked =
      StreamController<String>.broadcast();

  /// Ids of people as they are blocked, whose posts have to leave every list
  /// at once rather than at its next refresh.
  static Stream<String> get blockedAuthors => _blocked.stream;

  /// Announce that [userId] was blocked server-side.
  static void notifyBlocked(String userId) {
    if (!_blocked.isClosed) _blocked.add(userId);
  }

  static final StreamController<Post> _edited =
      StreamController<Post>.broadcast();

  /// Posts as the server saved them after an edit. Read only the words and
  /// media from these: the rest of the answer is not a full post.
  static Stream<Post> get edits => _edited.stream;

  /// Announce that [post] was edited server-side.
  static void notifyEdited(Post post) {
    if (!_edited.isClosed) _edited.add(post);
  }
}
