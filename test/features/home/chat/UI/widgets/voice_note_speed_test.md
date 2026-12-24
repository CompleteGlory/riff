# `voice_note_speed_test.dart`

Covers the 1x / 1.5x / 2x button on a voice note bubble.

- tapping steps the label through the three speeds
- the choice is shared, so every bubble on screen shows it
- a note starts at the chosen speed, and changing it mid-note reaches the
  player straight away
- nothing is sent to the player while no note is playing

## Mocks

The `audioplayers` method channel, which records each `setPlaybackRate`. It has
to answer `setSource…` with an `audio.onPrepared` event, or `play()` waits for
it until it times out.

What it can't show is how the result sounds: pitch and quality at 2x are the
platform player's, and need a real device.
