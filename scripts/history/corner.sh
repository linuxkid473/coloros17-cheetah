which aapt2 >/dev/null || { apt-get update -qq >/dev/null; apt-get install -y -qq aapt >/dev/null 2>&1; }
for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/ | cut -d: -f1 | xargs -r -n1 losetup -d
mkdir -p /v/system /m/vendor; mount -t ext4 -o loop,ro,noload /w/out/system.img /v/system; mountpoint -q /m/vendor || mount -o loop,ro,noload /base/vendor.img /m/vendor
cd /v/system
for a in $(find my_product/overlay my_stock/overlay -name '*.apk' | grep -iE "display|framework|cutout|corner") /m/vendor/overlay/framework-res__cheetah*.apk; do
  r=$(aapt2 dump resources $a 2>/dev/null | grep -A2 -E "dimen/(rounded_corner|rounded_corner_radius)|string/config_mainBuiltInDisplayCutout " | grep -vE "^--" ); [ -n "$r" ] && { echo "== $a"; aapt2 dump xmltree --file AndroidManifest.xml $a | grep -E "priority|targetPackage|isStatic|targetName" | tr -s ' ' | tr '\n' ' '; echo; echo "$r" | cut -c1-120 | head -14; }
done
