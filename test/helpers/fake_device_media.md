# fake_device_media

`fakeDeviceMedia()` answers the platform channels behind `photo_manager`,
`permission_handler` and `camera`, so the photo strip, the full gallery and the
camera can be pumped in a widget test.

- `photos` is the access the phone reports: full, limited or denied.
- `recent` is how many items the library holds. Every third one is a video.
- `cameraAllowed: false` is a refused camera.
- The phone it describes has no camera hardware, so an allowed camera shows
  "No camera found". A live preview can only be checked on a real phone.
