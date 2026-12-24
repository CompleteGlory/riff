# music_icon_test

Covers the instrument and genre drawings (`MusicIcons`) and the vinyl record
that stands in for a missing photo (`RiffRecord`).

- Every name in `instruments` and `genres` has a drawing, and no two share one.
  Adding a name without a drawing fails here rather than leaving a blank tile.
- Each drawing is an SVG string, so a typo is only found when it is parsed:
  every one is pumped once.
- The same id always gives the same record, so a person does not change colour
  between screens.

Nothing is mocked.
