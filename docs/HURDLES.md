# Hurdles and fixes

| # | Symptom | Cause | Fix |
|---|---|---|---|
| 1 | Policy would not load | ColorOS `genfscon` lines (f2fs, powercap) clash with Pixel vendor policy | Remove those 3 lines |
| 2 | Screen service never starts | Pixel starts init class `animation` before APEX libraries exist | `surfaceflinger.rc`: `class core animation` -> `class core` |
| 3 | zygote aborts | Copying APEX libs into `/system/lib64` (our wrong first attempt at 2) | Do not |
| 4 | Lost SELinux labels | Overlay upper roots, `sed -i` | `setfattr` on roots; check for unlabelled files after every change |
| 5 | Video/camera config wrong | Build prop names a Snapdragon media profile | `media.settings.xml=/vendor/etc/media_profiles_V1_0.xml` |
| 6 | Hang, GLES threaded backend | Oplus render engine and GLES path on Mali | `debug.renderengine.backend=skiavkthreaded`; unified render off; delete `libeglextimpl.so`; use Nothing OS `libEGL`/`libGLES*` (Pixel-tested build) |
| 7 | `system_server` crash on perf calls | Qualcomm perf natives never load on Pixel | `libcompiler_rt.so` given `DT_NEEDED libqti_performance.so` |
| 8 | Phone reboots itself (`opex_incremental_disable`) | `boot_monitor_service` | Disable it |
| 9 | `system_server` NPE in `MobileRadioPowerStatsCollector`, repeated blackouts | `SparseArray.get(i)` used where `valueAt(i)` was meant; the Pixel modem reports per-network data, ColorOS's aconfig flag is compiled in so editing `flag.val` does nothing | NOP the `if-nez` that takes the per-network path (`src/patch_dex.py`) |
| 10 | Huge rounded corners, wrong size | OnePlus 15 display overlay | Patch radius, size and cutout in place. Deleting the overlay crash-loops (it holds `config_availableColorModes`) |
| 11 | Corners still masked (not visible in screenshots) | SystemUI draws 260 px corner images when `oplus.software.display.origin_roundcorner_support` is set | Remove that feature line |
| 12 | Black screen, `VK_ERROR_DEVICE_LOST` in SurfaceFlinger, after later boots | ColorOS sets `persist.sys.unirender.composeuni.enable=true` again | init property trigger sets it back to `false` |
| 13 | Power button 5 s late, heat, log spam | Missing OnePlus `IOplusProject` HAL; callers wait for it | Java stand-in service (`src/ProjectStub.smali`) |
| 14 | eSIM missing | No eUICC app or feature | Add Pixel `EuiccGoogle`/`EuiccSupportPixel` and permissions |
| 15 | Phone app crashes | Oplus telephony factory constructor throws on Pixel | Stub factory (`src/Factory.smali`, `EsimNameOnly.smali`) |
| 16 | **No mobile data** (`REG_DENIED`, NR cause 27) | Our stub from 15 returned a do-nothing default for every feature, so `SET_INITIAL_ATTACH_APN` was never sent | Stub builds the real `OplusDataProfileManagerImpl` **and** overrides `getFeatureInCache`. Found by comparing radio logs with the phone's working system |
| 17 | IMS app crash loop, heat | ColorOS has no `vendor_ims_app` type for Pixel's Shannon IMS | IMS apps removed. **Open:** define that domain properly to get calls |
| 18 | Default live wallpaper black, lag | 10-bit HEVC 1272x2772 60 fps 113 Mbit/s video | Re-encode to H.264 720x1568 30 fps |
| 19 | Fingerprint screen asks for a rear sensor | `persist.vendor.fingerprint.sensor_type` unset | Set `optical`; allow system domains to read `oppo_fingerprint_prop` |
| 20 | Old-style fake fingerprint sensor | ColorOS adds a HIDL one | `vendor.fingerprint.aidl.support=1` |
| 21 | One SIM instance crashes telephony | Pixel reports two slots | `persist.radio.multisim.config=dsds` |
| 22 | Recovery on boot loop | Rescue party | `persist.sys.disable_rescue` |
| 23 | Screen flicker | One of two live extras (a `setprop` loop, or an SELinux attribute added to `priv_app`); not isolated | Removed both |

## How we found things
- `logcat -b crash`, `-b radio`; `dumpsys activity service com.android.phone`
- `dexdump -d` on the phone (desktop JVM tools crashed on the test machine)
- Comparing the same SIM's radio log on the working system and on ColorOS
- Screenshots, plus remembering that some overlay layers are left out of screenshots
