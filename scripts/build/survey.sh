export LD_LIBRARY_PATH=/apex/com.android.runtime/lib64/bionic:/system/lib64
ls -l /r/system/bin/checkvintf
mount --rbind /m/system_ext /r/system_ext 2>/dev/null || { mkdir -p /r/system_ext; mount --rbind /m/system_ext /r/system_ext; }
mkdir -p /r/product /r/vendor; mount --rbind /m/product /r/product; mount --rbind /m/vendor /r/vendor
[ -x /r/system/bin/checkvintf ] && chroot /r /system/bin/linker64 /system/bin/checkvintf --check-compat --property ro.product.first_api_level=33 --property ro.boot.product.vendor.sku= --property ro.boot.product.hardware.sku= 2>&1 | tail -30
echo "== labels"; for f in /m/my_stock/build.prop /m/my_product/build.prop /m/my_manifest/build.prop /m/system/system/build.prop; do echo "$f $(getfattr -h -n security.selinux --only-values $f 2>&1)"; done
echo "== my_manifest"; grep -E 'ro\.(build\.version\.sdk|product\.(model|device|name)|separate|oplus)' /m/my_manifest/build.prop | head -20
echo "== imports"; grep -E '^import|my_' /m/system/system/build.prop | head -20
echo "== critical services"; grep -rhE '^service |^ *critical|reboot_on_failure' /m/system_ext/etc/init /m/system/system/etc/init | grep -B1 -E '^ *(critical|reboot_on)' | grep -iE 'oplus|oppo' 
echo "== rc count"; ls /m/system_ext/etc/init | grep -ciE 'oplus|oppo'; ls /m/my_stock/etc /m/my_product/etc | head -60 | tr '\n' ' '
