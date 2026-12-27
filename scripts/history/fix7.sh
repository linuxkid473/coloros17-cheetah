set -e
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/out | cut -d: -f1 | xargs -r -n1 losetup -d
for p in system system_ext product; do mkdir -p /v/$p /m/vendor; mount -t ext4 -o loop,rw /w/out/$p.img /v/$p; done
mountpoint -q /m/vendor || mount -o loop,ro,noload /base/vendor.img /m/vendor
S=/v/system/system
grep -hE "fingerprint\.optical" /v/system_ext/etc/selinux/*property_contexts $S/etc/selinux/*property_contexts /m/vendor/etc/selinux/*property_contexts /m/vendor/odm/etc/selinux/*property_contexts || true
c=/v/system_ext/etc/selinux/system_ext_sepolicy.cil
printf '(allow platform_app oppo_fingerprint_prop (file (read getattr map open)))\n' >> $c
printf '# where the Pixel 7 Pro sensor is, as its driver reports it (centre 717,2360 radius 121 on 1440x3120)\non early-init\n    setprop persist.vendor.fingerprint.optical.iconlocation 760\n    setprop persist.vendor.fingerprint.optical.iconsize 242\n' >> $S/etc/init/pixel-port-adb.rc
python3 - <<'P'
import os
for p in ('system','system_ext','product'):
    bad=[1 for d,ds,fs in os.walk('/v/'+p) for x in ds+fs if x!='lost+found' and 'security.selinux' not in os.listxattr(os.path.join(d,x),follow_symlinks=False)]
    print(p,'unlabelled',len(bad)); assert not bad
P
# compile the policy the way the phone will, with Android's own compiler
mkdir -p /m/system /r; mountpoint -q /r/system || { umount -R -l /r 2>/dev/null || true; mount -t tmpfs none /r; mkdir -p /r/system /r/apex/com.android.runtime /r/dev /r/proc /r/v /r/m /r/out /r/linkerconfig /tmp/apex; mount --bind $S /r/system; unzip -p $S/apex/com.android.runtime.apex apex_payload.img > /tmp/apex/runtime.img; mount -o loop,ro /tmp/apex/runtime.img /r/apex/com.android.runtime; mount --rbind /v /r/v; mount --rbind /m /r/m; mount --bind /dev /r/dev; mount -t proc proc /r/proc; }
V=/m/vendor/etc/selinux; P=/v/product/etc/selinux; X=/v/system_ext/etc/selinux; Y=/v/system/system/etc/selinux
files="$Y/plat_sepolicy.cil $Y/mapping/202604.cil"
for f in $Y/mapping/202604.compat.cil $X/system_ext_sepolicy.cil $X/mapping/202604.cil $X/mapping/202604.compat.cil $P/product_sepolicy.cil $P/mapping/202604.cil $V/plat_pub_versioned.cil $V/vendor_sepolicy.cil /m/vendor/odm/etc/selinux/odm_sepolicy.cil $Y/plat_sepolicy_genfs_202604.cil; do [ -f $f ] && files="$files $f"; done
export LD_LIBRARY_PATH=/apex/com.android.runtime/lib64/bionic:/system/lib64
chroot /r /system/bin/linker64 /system/bin/secilc $files -m -M true -G -N -c 30 -o /out/policy -f /dev/null 2>&1 | grep -viE "propert|linkerconfig" | head
test -s /r/out/policy && echo POLICY-COMPILES
umount -R -l /r
for p in system system_ext product; do umount /v/$p; e2fsck -fn /w/out/$p.img >/dev/null && echo $p fsck-ok; done
