# `spotify_now_playing_repo_test.dart`

## What it covers

The two sources of a now-playing card, and when there should be no card.

| Case | Expected |
| --- | --- |
| someone else's track (Riff API) | the real song, artist, art and link |
| that request | goes out with a token checked to be valid now |
| no track named, 204, an error, signed out | null, so no card |
| no artist | empty, so the line is left out |
| your own track (Spotify) | the real song |
| an ad or a podcast (`item: null`) | null |

## Why this exists

Every other person's card said "Unknown Track" by "Unknown Artist". The Riff API
answers with flat fields (`trackName`, `artistName`), but the app parsed that
with the reader for Spotify's own response (`item.name`), found nothing, and
filled in the fallback text. Your own card asks Spotify directly, so it always
looked right to whoever was testing it.

There are now two readers, `fromSpotify` and `fromRiffApi`, and neither has
"Unknown" text to fall back on.

`apiBody()` copies `SpotifyNowPlayingResult` in the API's `spotify.service.ts`.
If that changes, change both.

## What's mocked

HTTP, with `MockClient` from `package:http/testing.dart`, and both token
getters, through the repo's constructor.
