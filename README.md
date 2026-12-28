# ColorOS 17 on the Pixel 7 Pro (cheetah), as a DSU image

An unofficial port of ColorOS 17 (OnePlus 15, `PLK110_17.0.2.301`, Android 17) to the Google Pixel 7 Pro.
It keeps the Pixel's own vendor, kernel and boot images and replaces only `system`, `system_ext` and `product`.
It runs through Android's **DSU** (Dynamic System Update): your installed system is not flashed, and a normal restart returns to it.

Not affiliated with OnePlus, OPPO or Google. No warranty. You need an unlocked bootloader, and you do this at your own risk.

## Download
ROM: see [Releases](../../releases). The zip is split because of GitHub's size limit:

    cat coloros17-cheetah-dsu.zip.part* > coloros17-cheetah-dsu.zip
    shasum -a 256 coloros17-cheetah-dsu.zip   # compare with SHA256SUMS

The newest release (v2) uses the file name `coloros17-cheetah-dsu-v2.zip`; use that name in the commands here.

## Install (DSU)
Tested on a Pixel 7 Pro with bootloader `cloudripper-17.0-17119369`, baseband `g5300q-261030-261119-B-16974952`.

    adb push coloros17-cheetah-dsu.zip /storage/emulated/0/Download/
    adb shell am start-activity -n com.android.dynsystem/com.android.dynsystem.VerificationActivity \
      -a android.os.image.action.START_INSTALL \
      -d file:///storage/emulated/0/Download/coloros17-cheetah-dsu.zip \
      --el KEY_USERDATA_SIZE 17179869184

Keep the phone unlocked while you start it. When the notification says the install is ready, tap **Restart**.
To go back, restart the phone normally. If it hangs, hold Power. Never choose "factory reset".

## Status
**The release image has the fixes baked in but that exact image has not been boot-tested.** Each fix was proven on the phone first, as a bind mount over the previous build.

| Works (seen on the test phone, live-patched build) | Not working / not verified |
|---|---|
| Boot to setup and home screen | Voice calls / VoLTE / Wi-Fi calling (IMS apps removed) |
| Mobile data, 4G (Vodafone AU network, eSIM) | 5G (network refused standalone 5G, cause 27) |
| Wi-Fi, eSIM detection | Fingerprint enrolment (sensor type is set; reading a finger not confirmed) |
| Default live wallpaper, animations | Camera, speaker crackle, boot animation |
| Square screen corners (no OnePlus corner mask) | `com.google.euiccpixel` crashes (no SIM slot mapping for this device name) |

**v2 update.** Camera (rear and front photo, switching, 1080p video), fingerprint and speaker work on the live-patched test phone, so those entries in the right-hand column are out of date. Calls and 5G still do not work. The v2 zip itself has not been boot-tested.

## Read next
- [docs/PORTING.md](docs/PORTING.md): how to build this, and how to port a newer ColorOS
- [docs/CAMERA-AND-FINGERPRINT.md](docs/CAMERA-AND-FINGERPRINT.md): the v2 camera and fingerprint fixes
- [docs/HURDLES.md](docs/HURDLES.md): every problem, its cause, the fix and how it was found
- `src/`: patches and stubs. `scripts/build/`: the build pipeline. `scripts/history/`: one-off fix scripts in the order applied (a record, not a tool; paths are the author's container mounts)

The release image contains proprietary software from OnePlus/OPPO, Google (Pixel apps) and Nothing (OpenGL ES libraries). It remains theirs; it will be removed if a rights holder asks. The scripts and stubs written for this port are free to use.
