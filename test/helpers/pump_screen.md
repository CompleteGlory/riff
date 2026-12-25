# pump_screen.dart

The harness for screens that have moved to the redesign.

- `pumpScreen` pumps one screen at a phone's size with the real themes and
  localizations. `wrap` puts providers above the app, so pushed routes see them.
  It pumps a few frames rather than settling, because a spinner never settles.
- `testNothingOverflows` declares six tests for a screen: dark, a small phone
  in light with 1.6x text, Arabic, and an iPhone Duo closed, open and open
  upright. A layout overflow throws and fails it.
- `useWindow` sets the window's size and, for the Duo's sizes, the strip it keeps
  down the right for its camera and clock.
