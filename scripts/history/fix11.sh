set -e
for p in system system_ext product; do mountpoint -q /v/$p && umount /v/$p; done
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/ | cut -d: -f1 | xargs -r -n1 losetup -d
for p in system system_ext product; do mkdir -p /v/$p; mount -t ext4 -o loop,rw /w/out/$p.img /v/$p; done
S=/v/system/system; O=/v/system/my_product/product_overlay; P=/v/product
lab() { setfattr -n security.selinux -v u:object_r:system_file:s0 "$1"; chown 0:0 "$1"; chmod $2 "$1"; }
echo "== 1 camera library: put OnePlus's overlay where it expects it"
mkdir -p $P/framework; lab $P/framework 0755
for f in $O/framework/*.jar; do cat $f > $P/framework/${f##*/}; lab $P/framework/${f##*/} 0644; done
for f in $O/etc/permissions/*.xml; do t=$P/etc/permissions/${f##*/}; test ! -e $t; cat $f > $t; lab $t 0644; done
ls $P/framework $P/etc/permissions | grep -i camera
echo "== 2 rear-sensor feature"
f=/v/system/my_product/etc/permissions/com.oppo.features_allnet_android.xml
grep -v 'oppo.back.touch.fingerprint.sensor' $f > /tmp/x; cat /tmp/x > $f; ! grep -q back.touch $f && echo removed
echo "== 3 boot monitor reboots"
f=/v/system_ext/etc/init/init.boot_monitor_service.rc
sed 's/^\(\s*\)start boot_monitor_service$/\1# start boot_monitor_service (it reboots this port)/; s/^\(\s*\)user system$/\1user system\n\1disabled/' $f > /tmp/x; cat /tmp/x > $f; grep -nE "start|disabled" $f
echo "== 4 battery-stats flag"
python3 - <<'P'
import struct
d='/v/system/system/etc/aconfig/'
pm=open(d+'package.map','rb').read(); fm=open(d+'flag.map','rb').read(); fv=bytearray(open(d+'flag.val','rb').read())
def header(b):
    v,n=struct.unpack_from('<II',b,0); o=8+n; t=b[o]; size,num,off=struct.unpack_from('<III',b,o+1); return v,t,size,num,off
pkg=b'com.android.server.power.optimization'; name=b'streamlined_connectivity_battery_stats'
i=pm.index(struct.pack('<I',len(pkg))+pkg)+4+len(pkg); v=header(pm)[0]
pid,=struct.unpack_from('<I',pm,i); start,=struct.unpack_from('<I',pm,i+4+(8 if v>=2 else 0))
j=fm.index(struct.pack('<I',len(name))+name); assert struct.unpack_from('<I',fm,j-4)[0]==pid,'package id mismatch'
ftype,index=struct.unpack_from('<HH',fm,j+4+len(name))
hv=header(fv); assert hv[2]==len(fv); pos=hv[4]+start+index
print('version',v,'flag type',ftype,'package start',start,'index',index,'count',hv[3],'value now',fv[pos]); assert start+index<hv[3] and fv[pos]==1
with open(d+'flag.val','r+b') as f: f.seek(pos); f.write(b'\0')
print('set to',open(d+'flag.val','rb').read()[pos])
P
ls -Z $S/etc/aconfig/flag.val
python3 - <<'P'
import os,glob,xml.dom.minidom
for f in glob.glob('/v/product/etc/permissions/*.xml'): xml.dom.minidom.parse(f)
for p in ('system','system_ext','product'):
    bad=[1 for d,ds,fs in os.walk('/v/'+p) for x in ds+fs if x!='lost+found' and 'security.selinux' not in os.listxattr(os.path.join(d,x),follow_symlinks=False)]
    print(p,'unlabelled',len(bad)); assert not bad
P
cd /; for p in system system_ext product; do umount /v/$p; e2fsck -fn /w/out/$p.img >/dev/null && echo $p fsck-ok; done
