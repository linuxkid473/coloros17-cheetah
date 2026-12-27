set -e
which dexdump >/dev/null || { apt-get update -qq >/dev/null; apt-get install -y -qq dexdump >/dev/null 2>&1; }
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/ | cut -d: -f1 | xargs -r -n1 losetup -d
mountpoint -q /v/system && umount /v/system; mkdir -p /v/system /v/system_ext; mount -t ext4 -o loop,rw /w/out/system.img /v/system; mount -t ext4 -o loop,rw /w/out/system_ext.img /v/system_ext
python3 /w/patch.py
t=/v/system/my_product/overlay/android_framework_res_overlay.display.product.24831.apk
cat /w/out/display.patched.apk > $t; setfattr -n security.selinux -v u:object_r:system_file:s0 $t; chown 0:0 $t; chmod 644 $t
rm -f /v/system_ext/framework/oat/*/oplus-telephony-common.*
aapt2 dump resources $t 2>/dev/null | grep -A1 -E "rounded_corner|BuiltInDisplayCutout |stableDevice" | grep -v "^--" || true
python3 -c "
import os
bad=[1 for d,ds,fs in os.walk('/v/system') for x in ds+fs if x!='lost+found' and 'security.selinux' not in os.listxattr(os.path.join(d,x),follow_symlinks=False)]
print('unlabelled',len(bad)); assert not bad"
ls -Z /v/system_ext/framework/oplus-telephony-common.jar
umount /v/system /v/system_ext; for p in system system_ext; do e2fsck -fn /w/out/$p.img >/dev/null && echo $p fsck-ok; done
