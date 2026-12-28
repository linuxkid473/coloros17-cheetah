#!/system/bin/sh
# post-fs-data: only the system_server crash patch
mount -o bind /data/adb/pixelfix/services.jar /system/framework/services.jar
# lighter copies of the default live wallpaper videos (originals are 10-bit 60fps 113 Mbit/s)
for n in 1 2 3; do
  mount -o bind /data/adb/pixelfix/wp/Infiniti_$n.mp4 /my_product/decouping_wallpaper/default/liveWallpaper/Infiniti_$n.mp4
done
# telephony stand-in that builds the real Oplus data profile manager (sends the initial attach APN)
mount -o bind /data/adb/pixelfix/oplus-telephony-common.jar /system_ext/framework/oplus-telephony-common.jar
# fingerprint: ColorOS needs the sensor type, and these domains must be able to read it
for d in system_app platform_app priv_app system_server radio; do
  /data/adb/ksud sepolicy patch "allow $d oppo_fingerprint_prop file { read open getattr map }"
done
/data/adb/ksu/bin/resetprop -p persist.vendor.fingerprint.sensor_type optical
# the Oplus unified render engine loses the Mali GPU; set once before properties load (no loop)
/data/adb/ksu/bin/resetprop -p persist.sys.unirender.composeuni.enable false
# no software rounded corners: they are shaped for a OnePlus panel
F=/data/adb/pixelfix
grep -v origin_roundcorner_support /my_product/etc/permissions/oplus.product.display_features.xml > $F/display_features.xml
chmod 644 $F/display_features.xml; chcon u:object_r:system_file:s0 $F/display_features.xml
mount -o bind $F/display_features.xml /my_product/etc/permissions/oplus.product.display_features.xml
# camera: OnePlus odm config (two Pixel cameras), patched camera SDK, native libs on /product
mkdir -p /apex/com.oplus.camera.aps
mount -o bind $F/camaps /apex/com.oplus.camera.aps
mount -o bind $F/camsdk.jar /product/framework/com.oplus.camera.unit.sdk.jar
mount -o bind $F/lib64 /product/lib64
mount -o bind $F/odm_etc /odm/etc
