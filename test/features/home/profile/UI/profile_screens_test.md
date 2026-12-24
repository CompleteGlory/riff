# profile_screens_test

Your own profile (`ProfileScreen`) and other people's (`UserProfileScreen`),
which share their parts through `profile_parts.dart`.

- **Yours:** counts and grid, the menu button (the tab has no app bar, so it is
  the only way to settings and log out), writing a first post, and the "saved
  copy" notice.
- **Others:** which buttons each follow status gets, what a private account
  hides, unfollow followed by "remove them too?", a chat that will not open,
  and a report that sends its reason in English whatever the app language.
- **Layout:** both in dark, Arabic, and large text on a small phone.

Cubits are fakes that hold one state and record calls. The now-playing strip is
covered by `now_playing_card_test.dart`; here it stays in its loading state.
