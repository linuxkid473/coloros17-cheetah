set -e
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/ | cut -d: -f1 | xargs -r -n1 losetup -d
for p in system system_ext product; do mkdir -p /v/$p; mount -t ext4 -o loop,rw /w/out/$p.img /v/$p; done
mkdir -p /m/vendor; mountpoint -q /m/vendor || mount -o loop,ro,noload /base/vendor.img /m/vendor
S=/v/system/system; X=/v/system_ext/etc/selinux
N=vendor.oplus.hardware.stability.oplus_project.IOplusProject/default
! grep -rqF "$N" $X $S/etc/selinux /m/vendor/etc/selinux /m/vendor/odm/etc/selinux
lab() { setfattr -n security.selinux -v u:object_r:$2:s0 "$1"; chown 0:0 "$1"; chmod 644 "$1"; }
cat /w/stub/pixel-project-stub.jar > $S/framework/pixel-project-stub.jar; lab $S/framework/pixel-project-stub.jar system_file
cat > $S/etc/init/pixel-project.rc <<R
# Stand-in for the OnePlus "project info" service (see ProjectStub.smali)
service pixel_project /system/bin/app_process -Djava.class.path=/system/framework/pixel-project-stub.jar /system/bin com.pixel.port.ProjectStub
    class core
    user system
    group system
    seclabel u:r:shell:s0

on zygote-start
    start pixel_project
R
lab $S/etc/init/pixel-project.rc system_file
echo "$N u:object_r:pixel_project_service:s0" >> $X/system_ext_service_contexts
cat >> $X/system_ext_sepolicy.cil <<R
(type pixel_project_service)
(roletype object_r pixel_project_service)
(typeattributeset service_manager_type (pixel_project_service))
(allow shell pixel_project_service (service_manager (add find)))
(allow domain pixel_project_service (service_manager (find)))
(allow domain shell (binder (call transfer)))
(allow init shell (process (transition)))
(allow shell zygote_exec (file (read open getattr execute map entrypoint)))
R
mountpoint -q /r/system || { umount -R -l /r 2>/dev/null || true; mkdir -p /r; mount -t tmpfs none /r; mkdir -p /r/system /r/apex/com.android.runtime /r/dev /r/proc /r/v /r/m /r/out /r/linkerconfig /tmp/apex; mount --bind $S /r/system; unzip -p $S/apex/com.android.runtime.apex apex_payload.img > /tmp/apex/runtime.img; mount -o loop,ro /tmp/apex/runtime.img /r/apex/com.android.runtime; mount --rbind /v /r/v; mount --rbind /m /r/m; mount --bind /dev /r/dev; mount -t proc proc /r/proc; }
V=/m/vendor/etc/selinux; P=/v/product/etc/selinux; Y=$S/etc/selinux
files="$Y/plat_sepolicy.cil $Y/mapping/202604.cil"
for f in $Y/mapping/202604.compat.cil $X/system_ext_sepolicy.cil $X/mapping/202604.cil $X/mapping/202604.compat.cil $P/product_sepolicy.cil $P/mapping/202604.cil $V/plat_pub_versioned.cil $V/vendor_sepolicy.cil /m/vendor/odm/etc/selinux/odm_sepolicy.cil $Y/plat_sepolicy_genfs_202604.cil; do [ -f $f ] && files="$files $f"; done
export LD_LIBRARY_PATH=/apex/com.android.runtime/lib64/bionic:/system/lib64
chroot /r /system/bin/linker64 /system/bin/secilc $files -m -M true -G -N -c 30 -o /out/policy -f /dev/null 2>&1 | grep -viE "propert|linkerconfig" | head
test -s /r/out/policy && echo POLICY-COMPILES
umount -R -l /r
tail -1 $X/system_ext_service_contexts; ls -Z $S/framework/pixel-project-stub.jar $S/etc/init/pixel-project.rc $X/system_ext_service_contexts
python3 -c "
import os
for p in ('system','system_ext','product'):
    bad=[1 for d,ds,fs in os.walk('/v/'+p) for x in ds+fs if x!='lost+found' and 'security.selinux' not in os.listxattr(os.path.join(d,x),follow_symlinks=False)]
    print(p,'unlabelled',len(bad)); assert not bad"
for p in system system_ext product; do umount /v/$p; e2fsck -fn /w/out/$p.img >/dev/null && echo $p fsck-ok; done
