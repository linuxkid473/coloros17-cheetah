for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
for p in system system_ext product my_product my_stock my_region my_manifest my_engineering my_heytap my_carrier my_bigball; do mkdir -p /m/$p; mountpoint -q /m/$p || mount -t erofs -o loop,ro /w/img/$p.img /m/$p || exit 1; done
mkdir -p /m/vendor; mountpoint -q /m/vendor || mount -o loop,ro,noload /base/vendor.img /m/vendor
