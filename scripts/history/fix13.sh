set -e
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/ | cut -d: -f1 | xargs -r -n1 losetup -d
mkdir -p /v/system /v/system_ext; mount -t ext4 -o loop,rw /w/out/system.img /v/system; mount -t ext4 -o loop,rw /w/out/system_ext.img /v/system_ext
J=/v/system_ext/framework/oplus-telephony-common.jar
cat /w/out/otc.jar > $J; cmp $J /w/out/otc.jar && echo jar-replaced; getfattr --only-values --absolute-names -n security.selinux $J; echo
ls /v/system_ext/framework/oat/*/oplus-telephony-common.* 2>/dev/null || true
echo == speaker tuning
cd /v/system; grep -rnE "^(ro\.oplus\.audio\.effect\.speaker_geq|persist\.sys\.oplus\.audio\.np_noise)=" my_*/build.prop system/build.prop
for f in $(grep -rlE "^(ro\.oplus\.audio\.effect\.speaker_geq|persist\.sys\.oplus\.audio\.np_noise)=" my_*/build.prop system/build.prop); do sed 's/^\(ro\.oplus\.audio\.effect\.speaker_geq\)=.*/\1=false/; s/^\(persist\.sys\.oplus\.audio\.np_noise\)=.*/\1=false/' $f > /tmp/p; cat /tmp/p > $f; grep -E "speaker_geq|np_noise" $f; getfattr --only-values --absolute-names -n security.selinux $f; echo; done
cd /; umount /v/system /v/system_ext; for p in system system_ext; do e2fsck -fn /w/out/$p.img >/dev/null && echo $p fsck-ok; done
