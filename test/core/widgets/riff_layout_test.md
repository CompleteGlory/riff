# riff_layout_test

How Riff sizes itself on screens that are not an ordinary phone, above all the
folding iPhone Duo.

- **Scale:** phones look exactly as before; a bigger screen shows more instead of
  the same things much larger.
- **Opening and closing:** what is on screen takes its new size at once,
  including private `const` widgets, which the sizing package skips. Typed text
  survives.
- **`RiffColumn`:** stops growing at 620 and stays out from under the camera. The
  Duo keeps its camera, clock and signal in a strip about 84 points wide down
  the right side, so safe margins are not the same left and right.
- **Posts and grids:** a square post fits on the short open screen, and grids get
  more tiles.

Nothing is mocked. `useWindow` in `test/helpers/pump_screen.dart` sets the window
and, for the Duo's sizes, that strip. Every `testNothingOverflows` screen also
runs closed, open, and open upright.
