# Bake the fixes that were first proven live (as bind mounts) into the three images.
# Run in the build container: /w = work dir, /base = stock Pixel images (vendor.img).
set -e
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
for p in system system_ext product; do mkdir -p /v/$p; mountpoint -q /v/$p || mount -t ext4 -o loop,rw /w/rel/img/$p.img /v/$p; done
mkdir -p /m/vendor; mountpoint -q /m/vendor || mount -o loop,ro,noload /base/vendor.img /m/vendor
S=/v/system/system; X=/v/system_ext; P=/v/product
put() { cat "$1" > "$2"; cmp "$1" "$2"; }          # keeps owner, mode and SELinux label
# 1. system_server NPE in MobileRadioPowerStatsCollector (patched services.jar; stale odex removed)
put /w/fix/svc/services-patched.jar $S/framework/services.jar
rm -f $S/framework/oat/arm64/services.odex* $S/framework/oat/arm64/services.vdex* $S/framework/oat/arm64/services.art* $S/framework/services.jar.fsv_meta
# 2. telephony stand-in that builds the real data profile manager (mobile data)
put /w/fix/otc/out.jar $X/framework/oplus-telephony-common.jar
rm -f $X/framework/oat/arm64/oplus-telephony-common.* $X/framework/oplus-telephony-common.jar.fsv_meta
# 3. default live wallpaper videos
for n in 1 2 3; do put /w/fix/wp/lite/Infiniti_$n.mp4 /v/system/my_product/decouping_wallpaper/default/liveWallpaper/Infiniti_$n.mp4; done
# 4. no software rounded corners
f=/v/system/my_product/etc/permissions/oplus.product.display_features.xml
grep -v origin_roundcorner_support $f > /tmp/df; put /tmp/df $f
# 5. IMS apps removed: without their SELinux domain they crash-loop
rm -rf $P/priv-app/ShannonIms $P/priv-app/ShannonRcs $P/etc/permissions/pixel-ims.xml $P/etc/sysconfig/pixel-ims.xml
# 6. no built-in debugging key, no automatic ADB
rm -f $P/etc/security/adb_keys
rc=$S/etc/init/pixel-port-adb.rc
sed -e '/Authenticated ADB/d' -e '/persist.sys.usb.config adb/d' -e '/adb_enabled/d' -e '/ro.adb.secure/d' $rc > /tmp/rc
sed -i '/^on property:ro.persistent_properties.ready=true$/{N;/\n *setprop /!{s/^on property:ro.persistent_properties.ready=true\n//}}' /tmp/rc
cat >> /tmp/rc <<'R'

# ColorOS reads the fingerprint sensor type from this property (Pixel 7 Pro: optical, under the display)
on post-fs-data
    setprop persist.vendor.fingerprint.sensor_type optical

# The Oplus unified render engine loses the Mali GPU (VK_ERROR_DEVICE_LOST); ColorOS re-enables it
on property:persist.sys.unirender.composeuni.enable=true
    setprop persist.sys.unirender.composeuni.enable false
R
put /tmp/rc $rc
# 7. let ColorOS read the fingerprint sensor type
c=$X/etc/selinux/system_ext_sepolicy.cil
for d in system_app priv_app system_server radio; do echo "(allow $d oppo_fingerprint_prop (file (read getattr map open)))" >> $c; done
python3 - <<'PY'
import os, xml.dom.minidom
xml.dom.minidom.parse('/v/system/my_product/etc/permissions/oplus.product.display_features.xml')
for p in ('system','system_ext','product'):
    bad=[os.path.join(d,x) for d,ds,fs in os.walk('/v/'+p) for x in ds+fs if x!='lost+found' and 'security.selinux' not in os.listxattr(os.path.join(d,x),follow_symlinks=False)]
    print(p,'unlabelled',len(bad)); assert not bad
PY
# compile the policy the way the phone will, with Android's own compiler
mkdir -p /r; mountpoint -q /r/system && umount -R -l /r; mount -t tmpfs none /r
mkdir -p /r/system /r/apex/com.android.runtime /r/dev /r/proc /r/v /r/m /r/out /r/linkerconfig /tmp/apex
mount --bind $S /r/system; unzip -p $S/apex/com.android.runtime.apex apex_payload.img > /tmp/apex/runtime.img
mount -o loop,ro /tmp/apex/runtime.img /r/apex/com.android.runtime; mount --rbind /v /r/v; mount --rbind /m /r/m; mount --bind /dev /r/dev; mount -t proc proc /r/proc
V=/m/vendor/etc/selinux; PS=$P/etc/selinux; XS=$X/etc/selinux; Y=$S/etc/selinux
files="$Y/plat_sepolicy.cil $Y/mapping/202604.cil"
for g in $Y/mapping/202604.compat.cil $XS/system_ext_sepolicy.cil $XS/mapping/202604.cil $XS/mapping/202604.compat.cil $PS/product_sepolicy.cil $PS/mapping/202604.cil $V/plat_pub_versioned.cil $V/vendor_sepolicy.cil /m/vendor/odm/etc/selinux/odm_sepolicy.cil $Y/plat_sepolicy_genfs_202604.cil; do [ -f $g ] && files="$files $g"; done
LD_LIBRARY_PATH=/apex/com.android.runtime/lib64/bionic:/system/lib64 chroot /r /system/bin/linker64 /system/bin/secilc $files -m -M true -G -N -c 30 -o /out/policy -f /dev/null 2>&1 | grep -viE "propert|linkerconfig" | head
test -s /r/out/policy && echo POLICY-COMPILES
umount -R -l /r
echo ---rc; cat $rc; ls $P/etc/security/ 2>/dev/null
for p in system system_ext product; do umount /v/$p; e2fsck -fn /w/rel/img/$p.img >/dev/null && echo $p fsck-ok; done
