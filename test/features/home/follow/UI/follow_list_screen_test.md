# follow_list_screen_test

The one "list of people" screen: followers, following and who liked a post.
The repo is a fake and the `FollowCubit` is real, because the case worth
guarding is between them: the cubit swallows a failed follow, so the screen has
to read the status it ends on. Before that, a failed follow stayed on
"Following".

Also covers the button for each status, no button on your own row, searching,
the empty and failed states, and layout in dark, Arabic and large text.
