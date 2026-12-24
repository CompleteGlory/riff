# riff_camera_screen_test

The camera and its photo picker in every state that doesn't need a lens: camera
refused, no camera, photo access full, limited or refused, and picking several
from the full gallery up to the limit.

The library, permissions and camera list come from
`test/helpers/fake_device_media.dart`. The preview, flash, flip, shutter and
recording need a real camera, which neither a test nor the simulator has: check
those on a phone, including leaving the app and coming back while the camera is
open.
