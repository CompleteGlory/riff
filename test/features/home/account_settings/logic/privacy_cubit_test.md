# privacy_cubit_test

`PrivacyCubit` with hand-written fakes for `UserProfileRepo` and `FollowRepo`.

The switch used to start at "off" for everyone, because `GET /users/me` does not
return `is_private`. These tests hold the real value being loaded, a failed load
being its own state rather than "public", and a failed change being undone.

`SharedPreferences.setMockInitialValues` is required: the cubit reads the
signed-in user's id from there.
