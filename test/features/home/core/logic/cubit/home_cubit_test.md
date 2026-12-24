# `home_cubit_test.dart`

`HomeCubit` holds the open tab and the signed-in user's profile.

- **A saved profile shows straight away.** `changeScreen(4)` emitted twice is the
  same state, and a cubit drops a state equal to its current one. Saving your
  genres fetched the new profile and never drew it. The state now carries a
  revision that goes up with every profile load.
- **Opening the profile tab fetches it again.** Tabs stay mounted, so the counts
  were the ones from launch.
- **A failed refresh keeps the profile that is there** instead of replacing it
  with the cached copy or an error.

The repo is a small fake. `OfflineCache` and `ConnectivityService` are
process-wide, so both are reset around each test.
