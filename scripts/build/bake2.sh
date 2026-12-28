# Second bake: today's camera and fingerprint fixes. Run in the build container after bake.sh.
# /w = work dir, /m/odmx = OnePlus odm, /m/myp = OnePlus my_product, /m/vendor = stock Pixel vendor
set -e
for p in product system_ext; do
  i=/w/rel/v2/img/$p.img
  e2fsck -fy $i >/dev/null || [ $? -le 1 ]
  truncate -s +220M $i; resize2fs $i >/dev/null 2>&1
  mkdir -p /v2/$p; mountpoint -q /v2/$p || mount -t ext4 -o loop,rw $i /v2/$p
done
P=/v2/product; X=/v2/system_ext; C=/w/fix/cam; D=$X/etc/pixelfix
# camera SDK patched for Pixel
test -f $P/framework/com.oplus.camera.unit.sdk.jar
cat $C/camsdk.jar > $P/framework/com.oplus.camera.unit.sdk.jar
find $P/framework -name 'com.oplus.camera.unit.sdk.*dex' -delete
# native libraries the camera app expects (product's own files win)
add() { [ -e $P/lib64/$(basename $1) ] && return 0; cp $1 $P/lib64/; echo $P/lib64/$(basename $1) >> /tmp/newlibs; }
: > /tmp/newlibs
for f in /m/myp/lib64/*.so; do add $f; done
cd /m/odmx/lib64
for f in libFaceBeautyJni.so libOPAlgoCamHDRTransformCamera.so libVideoFaceLUT.so libaps*.so libexif-jpeg-aps.so libopluscameraframeboost.so libyuvwrapper.so libOplusSecurity.so libalogencrypt.so; do add $f; done
cd /
cat $C/libCombineLut.so > $P/lib64/libCombineLut.so
# camera data: OnePlus odm etc/camera, camera list cut down to the Pixel's two cameras
mkdir -p $D/camaps/etc/camera $D/odm_etc/camera
O=/m/odmx/etc/camera
cp -r $O/config $O/basictone $O/filters_lut $O/meishe_lut $D/camaps/etc/camera/
cp $O/*.xml $O/*.json $D/camaps/etc/camera/
cat $C/camera_unit_config > $D/camaps/etc/camera/config/camera_unit_config
cp -a /m/vendor/odm/etc/. $D/odm_etc/
cp -r $O/basictone $D/odm_etc/camera/
# fingerprint helper
cp /w/fix/fp/fpbridge.sh $D/fpbridge.sh
cat > $X/etc/init/pixel-fixes.rc <<'R'
# Camera: the app looks for its OnePlus data under this path first
on post-fs-data
    symlink /system_ext/etc/pixelfix/camaps /apex/com.oplus.camera.aps
    mount none /system_ext/etc/pixelfix/odm_etc /odm/etc bind

# Fingerprint: ColorOS never tells the Pixel sensor that a finger is down
service pixel-fpbridge /system/bin/sh /system_ext/etc/pixelfix/fpbridge.sh
    class late_start
    user shell
    group shell input log
    seclabel u:r:shell:s0
    disabled

on property:sys.boot_completed=1
    start pixel-fpbridge
R
python3 - <<'PY'
import os
def lab(p,c,mode=None):
    os.setxattr(p,'security.selinux',('u:object_r:%s:s0\0'%c).encode(),follow_symlinks=False); os.chown(p,0,0)
    if mode: os.chmod(p,mode)
for l in open('/tmp/newlibs').read().split(): lab(l,'system_lib_file',0o644)
D='/v2/system_ext/etc/pixelfix'
lab(D,'system_file',0o755); lab(D+'/fpbridge.sh','system_file',0o755)
for top in (D+'/camaps',D+'/odm_etc'):
    lab(top,'vendor_configs_file',0o755)
    for d,ds,fs in os.walk(top):
        for x in ds: lab(os.path.join(d,x),'vendor_configs_file',0o755)
        for x in fs: lab(os.path.join(d,x),'vendor_configs_file',0o644)
lab('/v2/system_ext/etc/init/pixel-fixes.rc','system_file',0o644)
for p in ('product','system_ext'):
    bad=[os.path.join(d,x) for d,ds,fs in os.walk('/v2/'+p) for x in ds+fs if x!='lost+found' and 'security.selinux' not in os.listxattr(os.path.join(d,x),follow_symlinks=False)]
    print(p,'unlabelled',len(bad)); assert not bad
PY
sh -n $D/fpbridge.sh && echo script-ok
echo new-libs $(wc -l < /tmp/newlibs); du -sh $D; df -h /v2/product /v2/system_ext | tail -2
for p in product system_ext; do umount /v2/$p; e2fsck -fn /w/rel/v2/img/$p.img >/dev/null && echo $p fsck-ok; done
