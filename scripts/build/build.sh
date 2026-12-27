set -e
mkdir -p /ov /w/out; mountpoint -q /ov || mount -t tmpfs none /ov
for p in system system_ext product; do mkdir -p /ov/$p/up /ov/$p/wk /ov/$p/m; mountpoint -q /ov/$p/m || mount -t overlay overlay -o lowerdir=/m/$p,upperdir=/ov/$p/up,workdir=/ov/$p/wk /ov/$p/m; done
for p in system system_ext product; do setfattr -n security.selinux -v "$(getfattr --only-values --absolute-names -n security.selinux /m/$p)" /ov/$p/m; chmod --reference=/m/$p /ov/$p/m; chown --reference=/m/$p /ov/$p/m; touch -r /m/$p /ov/$p/m; done
S=/ov/system/m
for p in my_product my_stock my_region my_manifest my_engineering my_heytap my_carrier my_bigball; do test -d $S/$p; mountpoint -q $S/$p || mount --bind /m/$p $S/$p; done
label() { setfattr -n security.selinux -v u:object_r:system_file:s0 "$1"; chown 0:0 "$1"; chmod 0644 "$1"; }
cp /w/pixel-port-adb.rc $S/system/etc/init/; label $S/system/etc/init/pixel-port-adb.rc
# Pixel's vendor starts class "animation" before the APEX libraries exist; start the screen service with "core" instead
grep -q 'class core animation' $S/system/etc/init/surfaceflinger.rc
sed 's/class core animation/class core/' $S/system/etc/init/surfaceflinger.rc > /tmp/sf; cat /tmp/sf > $S/system/etc/init/surfaceflinger.rc
# ColorOS names a Snapdragon media profile; use the Pixel's
grep -q '^media.settings.xml=/vendor/etc/media_profiles_vendor.xml$' $S/system/build.prop
sed 's#^media.settings.xml=.*#media.settings.xml=/vendor/etc/media_profiles_V1_0.xml#' $S/system/build.prop > /tmp/bp; cat /tmp/bp > $S/system/build.prop
cat /w/fix/plat_sepolicy_genfs_202604.cil > $S/system/etc/selinux/plat_sepolicy_genfs_202604.cil
cat /w/fix/system_ext_sepolicy.cil > /ov/system_ext/m/etc/selinux/system_ext_sepolicy.cil
# optional, for your own bring-up only (never publish an image with it): put your adb public key in /w/adb_keys
if [ -f /w/adb_keys ]; then P=/ov/product/m/etc/security; cp /w/adb_keys $P/adb_keys; label $P/adb_keys; setfattr -n security.selinux -v u:object_r:adb_keys_file:s0 $P/adb_keys; fi
for p in system_ext product system; do
  src=/ov/$p/m; img=/w/out/$p.img
  bytes=$(du -s --apparent-size -B4096 $src | cut -f1); files=$(find $src | wc -l)
  # room for block rounding, plus free space so single files can be replaced later from the phone
  rm -f $img; truncate -s $(( ((bytes + files*2) * 4096 * 104 / 100 + 400000000) / 4096 * 4096 )) $img
  mkfs.ext4 -q -F -b 4096 -I 512 -N $((files + 3000)) -m 0 -O ^has_journal -L $p $img
  mkdir -p /mnt/$p; mount -o loop $img /mnt/$p; rmdir /mnt/$p/lost+found
  cp -a $src/. /mnt/$p/
  df -B1M /mnt/$p | tail -1; umount /mnt/$p
  e2fsck -fn $img > /w/out/$p.log 2>&1 || { tail -5 /w/out/$p.log; exit 1; }
  ls -l $img
done
