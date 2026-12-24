# post_form_test

New post and Edit post, which share `PostForm`:

- the button is off until there is something to post, and photos alone ask for
  words (the API requires them);
- a post that went out clears the page, because the tab stays mounted and would
  otherwise offer the same post again; a failed one keeps what was written;
- a shared song shows as what the post is about, not as the user's own words;
- edits send only the photos that were kept; a failure with no reason still
  says something (it used to crash on the empty list);
- a share, including one whose original is gone, can only have its caption
  edited.

The photo strip uses `test/helpers/fake_device_media.dart`. Whether submitting
closes the page is covered by `create_post_screen_test`.
