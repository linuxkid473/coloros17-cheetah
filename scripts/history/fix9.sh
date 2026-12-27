set -e
which aapt >/dev/null || { apt-get update -qq >/dev/null; apt-get install -y -qq aapt unzip >/dev/null 2>&1; }
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep -E "/w/(out|gles)" | cut -d: -f1 | xargs -r -n1 losetup -d
for p in system system_ext product; do mkdir -p /v/$p; mount -t ext4 -o loop,rw /w/out/$p.img /v/$p; done
mkdir -p /np /nx /m/vendor; mount -o loop,ro /w/gles/nos-product.img /np; mount -o loop,ro /w/gles/nos-sx.img /nx; mountpoint -q /m/vendor || mount -o loop,ro,noload /base/vendor.img /m/vendor
S=/v/system/system; P=/v/product; X=/v/system_ext
echo == labels of the fingerprint setting; grep -h "vendor\.fingerprint\.aidl\|^vendor\.fingerprint\. " $X/etc/selinux/*property_contexts $S/etc/selinux/*property_contexts /m/vendor/etc/selinux/*property_contexts || true
lab() { setfattr -n security.selinux -v u:object_r:system_file:s0 "$1"; chown 0:0 "$1"; chmod $2 "$1"; }
xml=$P/etc/permissions/pixel-esim.xml
{ echo '<?xml version="1.0" encoding="utf-8"?>'; echo '<permissions>'; echo '  <feature name="android.hardware.telephony.euicc" />'; echo '  <feature name="android.hardware.telephony.euicc.mep" />'; } > $xml
for a in /np/priv-app/EuiccGoogle /nx/priv-app/EuiccSupportPixel /nx/priv-app/EuiccSupportPixelPermissions; do
  n=${a##*/}; mkdir $P/priv-app/$n; lab $P/priv-app/$n 0755; cat $a/$n.apk > $P/priv-app/$n/$n.apk; lab $P/priv-app/$n/$n.apk 0644
  pkg=$(aapt dump badging $a/$n.apk 2>/dev/null | sed -n "s/^package: name='\([^']*\)'.*/\1/p")
  echo "  <privapp-permissions package=\"$pkg\">" >> $xml
  aapt dump permissions $a/$n.apk | sed -n "s/^uses-permission[^:]*: name='\([^']*\)'.*/    <permission name=\"\1\" \/>/p" | sort -u >> $xml
  echo '  </privapp-permissions>' >> $xml
  if [ -d $a/lib ]; then echo "has libs: $n"; fi
  echo "$n $pkg $(grep -c 'permission name' $xml) permissions so far"
done
echo '</permissions>' >> $xml; lab $xml 0644
printf '# without this ColorOS adds a fake old-style fingerprint sensor over the Pixel one\non early-init\n    setprop vendor.fingerprint.aidl.support 1\n' >> $S/etc/init/pixel-port-adb.rc
cd /; 
python3 - <<'P'
import os,xml.dom.minidom
xml.dom.minidom.parse('/v/product/etc/permissions/pixel-esim.xml')
for p in ('system','system_ext','product'):
    bad=[1 for d,ds,fs in os.walk('/v/'+p) for x in ds+fs if x!='lost+found' and 'security.selinux' not in os.listxattr(os.path.join(d,x),follow_symlinks=False)]
    print(p,'unlabelled',len(bad)); assert not bad
P
df -B1M /v/product | tail -1
