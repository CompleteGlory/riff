# settings_screens_test

The drawer and every screen it opens, on the fakes in
`test/helpers/settings_screens.dart`: nothing overflows (dark, small phone with
large text, Arabic), and the behaviour that is easy to break:

- **Private account** never shows a switch before the real value has loaded.
- **Change password** sends exactly what was typed. It used to trim both
  passwords, so one with a space at either end could not be used.
- **Unblock** asks first, and a failure puts the person back.
- **Bug report** severity reaches the team in English whatever the app language.

`profile_settings_screen_test` and `delete_account_screen_test` cover the other
two forms. The About version stays blank here: the plugin has no test channel.
