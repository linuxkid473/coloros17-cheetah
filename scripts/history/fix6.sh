set -e
which patchelf >/dev/null || { apt-get update -qq >/dev/null && apt-get install -y -qq patchelf binutils >/dev/null 2>&1; }
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/out | cut -d: -f1 | xargs -r -n1 losetup -d
for p in system system_ext; do mkdir -p /v/$p; mount -t ext4 -o loop,rw /w/out/$p.img /v/$p; done
S=/v/system/system; f=$S/lib64/libcompiler_rt.so
readelf --dyn-syms -W /v/system_ext/lib64/libqti_performance.so | grep -c ' JNI_OnLoad'
cp $f /w/libcompiler_rt.orig
patchelf --add-needed libqti_performance.so $f
readelf -d $f | grep NEEDED; getfattr --only-values -n security.selinux $f; echo " $(stat -c '%a %u:%g' $f)"
grep -h disable_renderscript $S/build.prop || true
echo 'persist.radio.multisim.config=dsds' >> $S/build.prop
printf '# the Pixel reports two SIM slots; one phone instance crashes ColorOS telephony\non early-init\n    setprop persist.radio.multisim.config dsds\n' >> $S/etc/init/pixel-port-adb.rc
grep multisim $S/build.prop $S/etc/init/pixel-port-adb.rc
# does the whole dependency chain resolve with Android's own loader?
r=/tmp/lt; mkdir -p $r /tmp/ap; mount -t tmpfs none $r; mkdir -p $r/system $r/system_ext $r/apex/com.android.runtime $r/apex/com.android.i18n $r/apex/com.android.art $r/dev $r/proc
mount --bind $S $r/system; mount --bind /v/system_ext $r/system_ext; mount --bind /dev $r/dev; mount -t proc proc $r/proc
for a in runtime i18n; do unzip -p $S/apex/com.android.$a.apex apex_payload.img > /tmp/ap/$a.img; mount -o loop,ro /tmp/ap/$a.img $r/apex/com.android.$a; done
echo == loader; LD_LIBRARY_PATH=/apex/com.android.runtime/lib64/bionic:/system/lib64:/system_ext/lib64:/apex/com.android.i18n/lib64 chroot $r /system/bin/linker64 --list /system/lib64/libcompiler_rt.so 2>&1 | grep -E "qti|not found|CANNOT|error" 
umount -R -l $r
python3 - <<'P'
import os
for p in ('system','system_ext'):
    bad=[os.path.join(d,x) for d,ds,fs in os.walk('/v/'+p) for x in ds+fs if x!='lost+found' and 'security.selinux' not in os.listxattr(os.path.join(d,x),follow_symlinks=False)]
    print(p,'unlabelled',len(bad)); assert not bad
P
cd /; for p in system system_ext; do umount /v/$p; e2fsck -fn /w/out/$p.img >/dev/null && echo $p fsck-ok; done
