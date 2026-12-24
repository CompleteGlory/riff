# pump_screen.dart

The harness for screens that have moved to the redesign.

- `pumpScreen` pumps one screen at a phone's size with the real themes and
  localizations. `wrap` puts providers above the app, so pushed routes see them.
  It pumps a few frames rather than settling, because a spinner never settles.
- `testNothingOverflows` declares three tests for a screen: dark, a small phone
  in light with 1.6x text, and Arabic. A layout overflow throws and fails it.
