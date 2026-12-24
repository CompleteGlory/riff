# now_playing_card_test

The Spotify strip under a profile's name. The repo, the "is connected" check
and the connect call are passed in, so nothing reaches Spotify or storage.

Covers someone else's song, hiding the strip when they play nothing, a track
with no known artist, connected but silent, a rejected connection showing
Spotify's own reason, and staying quiet when the user cancels. Whether the real
responses are read correctly is `spotify_now_playing_repo_test.dart`.
