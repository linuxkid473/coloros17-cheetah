set -e
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/out | cut -d: -f1 | xargs -r -n1 losetup -d
for p in system system_ext product; do mkdir -p /v/$p; mount -t ext4 -o loop,rw /w/out/$p.img /v/$p; done
cd /v/system
for f in system/build.prop system/etc/init/pixel-port-adb.rc; do setfattr -n security.selinux -v u:object_r:system_file:s0 $f; chmod 0644 $f; chown 0:0 $f; getfattr --only-values -n security.selinux $f; echo " $(stat -c '%a %u:%g' $f) $f"; done
python3 - <<'P'
import os
for p in ('system','system_ext','product'):
    n=bad=0
    for d,ds,fs in os.walk('/v/'+p):
        for x in ds+fs+['.']:
            q=os.path.join(d,x); 
            if x=='lost+found': continue
            n+=1
            if 'security.selinux' not in os.listxattr(q,follow_symlinks=False): bad+=1; print('UNLABELLED',q)
    print(p,n,'entries',bad,'unlabelled')
    assert not bad
P
cd /; for p in system system_ext product; do umount /v/$p; e2fsck -fn /w/out/$p.img >/dev/null && echo $p fsck-ok; done
