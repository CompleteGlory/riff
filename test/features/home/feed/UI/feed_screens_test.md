# feed_screens_test.dart

The feed, posts, comments, sharing, reporting and the photo viewer, on fake
repositories. The cubits are real except the feed's and the follow button's.

- **Feed**: the trending post is marked, a page that fails offers a retry, a
  failed first load shows one error rather than a dialog on top of it, and an
  ad from a store with no name no longer crashes.
- **Following from the empty feed** ends on what the server said. The follow
  cubit never throws, so a failure used to read as followed.
- **Comments** load inside their own sheet. The old loading sheet was closed
  with a plain `pop`, which took the page underneath with it if you had already
  swiped the sheet away. A failed send returns the words to the field.
- **Sharing** counts only what the server accepted.
- **An open post** shows an edit made to it.
- **Reporting** sends English reasons whatever the phone's language, since the
  moderators read them.
- **Every state fits** in dark, on a small phone with large text, and in Arabic.

Use the `settle` helper rather than `pumpAndSettle`: skeletons never settle.
