set -e
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/out | cut -d: -f1 | xargs -r -n1 losetup -d
mkdir -p /v/system /v/system_ext /m/vendor; mount -t ext4 -o loop,rw /w/out/system.img /v/system; mount -t ext4 -o loop,ro,noload /w/out/system_ext.img /v/system_ext; mount -o loop,ro,noload /base/vendor.img /m/vendor
S=/v/system/system
for l in libEGL.so libGLESv1_CM.so libGLESv2.so libGLESv3.so; do
  test -f $S/lib64/$l; cat /w/gles/nos/$l > $S/lib64/$l
  cmp $S/lib64/$l /w/gles/nos/$l; echo "$l $(getfattr --only-values --absolute-names -n security.selinux $S/lib64/$l) $(stat -c '%a %u:%g' $S/lib64/$l)"
done
# every program and library must still link with Android's own loader
r=/tmp/lt; mkdir -p $r /tmp/ap; mount -t tmpfs none $r; mkdir -p $r/system $r/system_ext $r/vendor $r/apex $r/dev $r/proc $r/linkerconfig
mount --bind $S $r/system; mount --bind /v/system_ext $r/system_ext; mount --bind /m/vendor $r/vendor; mount --bind /dev $r/dev; mount -t proc proc $r/proc
L=""; for a in runtime i18n art tethering os.statsd; do f=$(ls $S/apex/com.android.$a.*apex | head -1); unzip -p $f apex_payload.img > /tmp/ap/$a.img 2>/dev/null || { unzip -p $f original_apex > /tmp/ap/$a.o; unzip -p /tmp/ap/$a.o apex_payload.img > /tmp/ap/$a.img; }; mkdir -p $r/apex/com.android.$a; mount -o loop,ro /tmp/ap/$a.img $r/apex/com.android.$a; L="$L:/apex/com.android.$a/lib64"; done
export LD_LIBRARY_PATH=/apex/com.android.runtime/lib64/bionic:/system/lib64:/system_ext/lib64$L:/system/lib64/egl
for t in /system/bin/surfaceflinger /system/bin/app_process64 /system/bin/bootanimation /system/lib64/libandroid_runtime.so /system/lib64/libhwui.so /system/lib64/libEGL.so /system/lib64/libGLESv2.so /system/lib64/libgui.so; do
  out=$(chroot $r /system/bin/linker64 --list $t 2>&1) && echo "ok $t" || echo "FAIL $t: $(echo "$out" | grep -m2 -E 'CANNOT|not found|locate')"
done
umount -R -l $r
cd /; umount /v/system /v/system_ext; e2fsck -fn /w/out/system.img >/dev/null && echo system fsck-ok
