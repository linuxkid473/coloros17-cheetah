set -e
V=/m/vendor/etc/selinux; S=/v/system/system/etc/selinux; X=/v/system_ext/etc/selinux; P=/v/product/etc/selinux
mkdir -p /w/fix
cat $V/genfs_labels_version.txt
grep -vE '^\(genfscon proc "?/fs/f2fs"? ' $X/system_ext_sepolicy.cil > /w/fix/system_ext_sepolicy.cil
grep -vE '^\(genfscon sysfs "?/(class|devices/virtual)/powercap"? ' $S/plat_sepolicy_genfs_202604.cil > /w/fix/plat_sepolicy_genfs_202604.cil
diff $X/system_ext_sepolicy.cil /w/fix/system_ext_sepolicy.cil || true
diff $S/plat_sepolicy_genfs_202604.cil /w/fix/plat_sepolicy_genfs_202604.cil || true
files="$S/plat_sepolicy.cil $S/mapping/202604.cil"
for f in $S/mapping/202604.compat.cil /w/fix/system_ext_sepolicy.cil $X/mapping/202604.cil $X/mapping/202604.compat.cil $P/product_sepolicy.cil $P/mapping/202604.cil $V/plat_pub_versioned.cil $V/vendor_sepolicy.cil /m/vendor/odm/etc/selinux/odm_sepolicy.cil /w/fix/plat_sepolicy_genfs_202604.cil; do [ -f $f ] && files="$files $f"; done
export LD_LIBRARY_PATH=/apex/com.android.runtime/lib64/bionic:/system/lib64
chroot /r /system/bin/linker64 /system/bin/secilc $files -m -M true -G -N -c 30 -o /out/policy -f /dev/null 2>&1 | grep -viE "propert|linkerconfig" | head -20
ls -l /r/out/policy
