# video_compressor_test

Runs the **real** platform encoder on real files, which the unit test cannot.
Does nothing without `TEST_VIDEOS`.

The iOS simulator can read files on the Mac directly:

```bash
flutter test integration_test/video_compressor_test.dart -d <simulator id> --flavor development --dart-define=SPOTIFY_CLIENT_ID=5bf7c19bb7b84c8cb8af0128fa7c59eb --dart-define=TEST_VIDEOS=/path/a.mp4,/path/b.mov
```

`TEST_UPLOAD_URL` optionally posts each result to a **local** server that
accepts a `media` field. Never point it at production.

A simulator uses the Mac's encoder, so sizes are meaningful and times are not.
