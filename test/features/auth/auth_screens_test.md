# auth_screens_test

Welcome, the privacy gate, instruments and genres, log in, sign up, the three
password-reset screens and new-user setup, on the fakes in
`test/helpers/auth_screens.dart`. Every one is checked for overflow in dark, on
a small phone with large text, and in Arabic. Then:

- progress shows inside the button that was pressed;
- a pasted code lands whole (each box used to be its own field and kept only the
  first digit), and Continue waits for all six;
- a failed resend says so (it used to say "We've sent another code");
- following during setup shows Follow after a failure and Requested for a
  private account (both used to show Following).

`enterCode` starts a 30-second timer after a resend, so that test ends by
unmounting the screen.
