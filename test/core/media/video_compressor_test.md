# video_compressor_test

Long gallery videos could not be posted: the app compared the *original* file
with the API's 80 MB limit and refused it. Large videos are now compressed on
the device first.

## What's covered

- a file far over the limit is compressed and sent; the temporary copy is
  deleted afterwards and the user's original is not
- photos and small videos skip compression, and order is preserved
- a failed compression falls back to the original when that still fits
- a file over the limit even then becomes a 413, which the listeners show as
  the localized "video too large" message; copies already made are removed
- progress spans several videos rather than restarting for each
- the length cap applies to gallery clips only

## Mocked

The native transcode, through `VideoCompressor(transcode: ...)`. Files are
sparse, so the sizes are real without using the disk. The real encoder is
covered by `integration_test/video_compressor_test.dart`, which needs a device
or simulator.
