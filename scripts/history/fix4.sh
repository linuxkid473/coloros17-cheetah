set -e
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/out | cut -d: -f1 | xargs -r -n1 losetup -d
for p in system system_ext; do mkdir -p /v/$p; mount -t ext4 -o loop,rw /w/out/$p.img /v/$p; done
cd /v/system
sed -i 's/skiaglthreaded/skiavkthreaded/g; s/^# GLES is what stock.*$/# Vulkan works; the GLES engine hangs under ColorOS/' system/etc/init/pixel-port-adb.rc system/build.prop
grep -n renderengine system/etc/init/pixel-port-adb.rc system/build.prop
ls -Z system/etc/init/pixel-port-adb.rc system/build.prop
find /v/system /v/system_ext -name 'libeglextimpl.so' -print -delete
cd /; for p in system system_ext; do umount /v/$p; e2fsck -fn /w/out/$p.img >/dev/null && echo $p fsck-ok; done
