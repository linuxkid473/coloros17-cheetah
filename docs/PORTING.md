# Porting guide

## The idea
A Pixel's vendor partition (drivers, HALs, kernel modules, modem) is Treble-compliant. Put another maker's Android 17 system on top of it, test it with DSU, then fix what the other maker assumed about its own hardware.

    OnePlus OTA payload ─ extract ─> system, system_ext, product, my_* (EROFS)
    merge my_* into the system root, apply fixes, rebuild as ext4 ──> DSU zip

## You need
- The target ColorOS full OTA (here `PLK110_17.0.2.301.zip`, 9,572,928,050 bytes)
- The stock Pixel images for your build (only `vendor.img` is read, to compile SELinux policy)
- A Linux container with loop devices (we used OrbStack on macOS), `erofs-utils`, `e2fsprogs`, `attr`
- `adb`, Java 17, apktool 3.0.x. Root in the DSU (we used KernelSU already present in the boot image) makes testing fast, but is not required by the final image

## Steps
1. **Extract** the payload partitions from the OTA.
2. **Survey** (`scripts/build/survey.sh`, `compat.py`): duplicate APEXes, VINTF, SELinux clashes against the Pixel vendor.
3. **Merge and build** (`mount.sh`, `chroot.sh`, `build.sh`): overlay mounts, copy `my_*` into the system root, make ext4 images with `-I 512` and no journal. Keep every file's SELinux label.
4. **Compile the policy** (`compile.sh`) with Android's own `secilc`, the way init will on the phone. If it does not compile, the phone will not boot.
5. **Verify** (`verify.py`, `v2.py`): no unlabelled files, `e2fsck` clean.
6. **Pack** (`zip.py`) and install with DSU.
7. **Debug live, then bake.** With root in the DSU, try each fix as a bind mount from `/data/adb/post-fs-data.d/` (`src/pixelfix.sh` is the final one), then write the proven ones into the image (`scripts/build/bake.sh`).

## Porting a newer ColorOS
Expect these to break again, in this order:
1. Boot: SELinux genfscon clashes, `surfaceflinger.rc` class, APEX differences.
2. Graphics: the unified render engine and the renderer backend.
3. `system_server`: perf libraries, power-stats code, missing OnePlus HALs (look for `waitForService` in logs).
4. Telephony: the Oplus telephony factory. Rebuild the stub from the new jar; check which features it builds (`src/Factory.smali`). Missing ones silently do nothing.
5. Offsets and class names change: `src/patch_dex.py` asserts the bytes it replaces and stops if they differ. Find the new place with `dexdump -d`.

## Rules that saved us
- Never `sed -i` a file on a mounted image: it drops the SELinux label. Write to a temp file, then `cat tmp > file`.
- Never soft-restart (`stop; start`) on this build: SurfaceFlinger loses the Mali GPU.
- Do not copy APEX libraries into `/system/lib64`: zygote aborts.
- Delete stale `oat/` files and `.fsv_meta` next to any jar you replace.
- Change one thing per boot when something visual breaks.
- A stub that returns "default" for everything hides bugs far from where you added it.
- Use `gsi_tool enable --single-boot` (needs root) to restart into the DSU again.
