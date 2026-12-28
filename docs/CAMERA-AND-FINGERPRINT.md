# Camera and fingerprint fixes (v2)

Made for `PLK110_17.0.2.301`. A newer ColorOS will move code, so expect to redo parts of the patch.

## Camera
`scripts/build/bake2.sh` puts these into the images (run after `bake.sh`; it expects the OnePlus `odm` and `my_product` and the Pixel `vendor` mounted as noted at its top).

| Problem | Fix |
|---|---|
| No camera config | OnePlus `odm/etc/camera` under `/apex/com.oplus.camera.aps`, with `src/camera/camera_unit_config` (two Pixel cameras, operation mode 0, no raw outputs) |
| Camera type unknown, vendor tags throw | `src/camera/camsdk.patch`: type from camera id; `SafeMeta` wrappers |
| OnePlus image processing (APS) crashes | patch: force `NoneApsImpl`, pass JPEG bytes through |
| Shutter does nothing | patch: capture surface is JPEG (0x100) and is added to the capture request |
| Preview crash in LUT library | `src/camera/patch_libcombinelut.py` |
| Missing libraries | copied from OnePlus `my_product` and `odm` |

`camsdk.patch` is a diff of the apktool disassembly of `com.oplus.camera.unit.sdk.jar` (original tree `sdkorig`, patched `sdksmali`). Apply with `patch -p1` inside your disassembly, then reassemble.

Worked when applied live: rear and front photo, camera switching, 1080p video. Not tested: portrait, night, pro, zoom, flash.
`src/camera/live-test-mounts.sh` is the boot script used to try them as bind mounts before baking.

## Fingerprint
ColorOS never tells the Pixel's fingerprint HAL that a finger is down (on OnePlus the touch chip does).
`src/fingerprint/fpbridge.sh` watches the touchscreen over the sensor area and sends the pointer down/up calls to the fingerprint service.
Coordinates and the `service call` numbers are specific to the Pixel 7 Pro and this Android version.

It worked on the live-patched build, run as root. `bake2.sh` runs it as the `shell` user; that has not been confirmed on the phone.
