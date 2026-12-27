set -e
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/out | cut -d: -f1 | xargs -r -n1 losetup -d
mkdir -p /v/system; mount -t ext4 -o loop,rw /w/out/system.img /v/system; cd /v/system
printf '# GLES is what stock uses on this Mali; the unified engine hung in setup\non early-init\n    setprop debug.renderengine.backend skiaglthreaded\n' >> system/etc/init/pixel-port-adb.rc
echo 'debug.renderengine.backend=skiaglthreaded' >> system/build.prop
cat system/etc/init/pixel-port-adb.rc; grep -E "unirender|composeuni" my_product/build.prop; grep renderengine system/build.prop; grep -A1 '^service surfaceflinger' system/etc/init/surfaceflinger.rc
cd /; umount /v/system; e2fsck -fn /w/out/system.img >/dev/null && echo fsck-ok
