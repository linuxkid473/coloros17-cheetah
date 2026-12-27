set -e
which aapt >/dev/null || { apt-get update -qq >/dev/null; apt-get install -y -qq aapt >/dev/null 2>&1; }
for p in system system_ext product; do mountpoint -q /v/$p && umount /v/$p; mount -t ext4 -o loop,rw /w/out/$p.img /v/$p; done
P=/v/product; lab() { setfattr -n security.selinux -v u:object_r:system_file:s0 "$1"; chown 0:0 "$1"; chmod $2 "$1"; }
python3 /w/ov2.py; getfattr --only-values --absolute-names -n security.selinux $P/overlay/TelephonyResCommon_Sys.apk; echo
x=$P/etc/permissions/pixel-ims.xml; { echo '<?xml version="1.0" encoding="utf-8"?>'; echo '<permissions>'; } > $x
for n in ShannonIms ShannonRcs; do a=/nx/priv-app/$n/$n.apk; mkdir $P/priv-app/$n; lab $P/priv-app/$n 0755; cat $a > $P/priv-app/$n/$n.apk; lab $P/priv-app/$n/$n.apk 0644
 pkg=$(aapt dump badging $a 2>/dev/null | sed -n "s/^package: name='\([^']*\)'.*/\1/p"); echo "  <privapp-permissions package=\"$pkg\">" >> $x
 aapt dump permissions $a | sed -n "s/^uses-permission[^:]*: name='\([^']*\)'.*/    <permission name=\"\1\" \/>/p" | sort -u >> $x; echo '  </privapp-permissions>' >> $x; echo "added $pkg"; done
echo '</permissions>' >> $x; lab $x 0644
mkdir -p $P/etc/sysconfig; y=$P/etc/sysconfig/pixel-ims.xml; printf '<?xml version="1.0" encoding="utf-8"?>\n<config>\n  <allow-ignore-location-settings package="com.shannon.imsservice" attributionTag="*" />\n  <allow-in-power-save package="com.shannon.imsservice" />\n  <allow-in-power-save package="com.shannon.rcsservice" />\n</config>\n' > $y; lab $y 0644
S=/v/system
for d in my_stock/priv-app/AIUnit my_stock/priv-app/HeyTapSpeechAssist my_stock/priv-app/KeKeMarket my_stock/priv-app/Metis my_stock/app/ADS; do test -d $S/$d; rm -rf $S/$d; echo removed $d; done
python3 -c "
import os,glob,xml.dom.minidom
xml.dom.minidom.parse('/v/product/etc/permissions/pixel-ims.xml'); xml.dom.minidom.parse('/v/product/etc/sysconfig/pixel-ims.xml')
for p in ('system','system_ext','product'):
    bad=[1 for d,ds,fs in os.walk('/v/'+p) for x in ds+fs if x!='lost+found' and 'security.selinux' not in os.listxattr(os.path.join(d,x),follow_symlinks=False)]
    print(p,'unlabelled',len(bad)); assert not bad"
for p in system system_ext product; do umount /v/$p; e2fsck -fn /w/out/$p.img >/dev/null && echo $p fsck-ok; done
