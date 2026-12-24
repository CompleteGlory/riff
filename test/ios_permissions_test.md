# ios_permissions_test

`permission_handler` on iOS only knows the permissions switched on in
`ios/Podfile`. One that is off answers "permanently denied" without iOS asking
anybody, with no error or log.

`PERMISSION_CAMERA` was 0, so Riff's own camera said "Camera is off" on every
iPhone, and turning it on in Settings was impossible because iOS had never
listed it. Android was unaffected, which is why it went unnoticed.

The test reads the source: every `Permission.x` in `lib/` must be `=1` in the
Podfile. `photo_manager` asks for photos itself and needs no flag.
