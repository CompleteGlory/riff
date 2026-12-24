# riff_material_app_test

## What's covered

- the app starts on one page. Flutter opens an initial route of `/home` as `/`
  and then `/home`; the router answered `/` with the welcome page, so anyone
  opening Riff while signed in had it underneath the feed, with a back arrow
- a page without an app bar gets status bar icons that suit the theme. They used
  to keep whatever the last page set, so the clock was black on black after the
  welcome page

## Gotchas

- The router is replaced by one that builds a labelled page for any name, so no
  real screen (and no Firebase) is involved.
