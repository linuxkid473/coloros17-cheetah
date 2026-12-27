for i in $(seq 0 90); do [ -b /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
losetup -a | grep /w/ | cut -d: -f1 | xargs -r -n1 losetup -d
mkdir -p /v/old; mount -t ext4 -o loop,ro,noload /w/out/system-old.img /v/old
cp /v/old/my_product/overlay/android_framework_res_overlay.display.product.24831.apk /w/out/display.apk
cd /v/old; ls system/framework/oplus-telephony-common.jar system_ext/framework/oplus-telephony-common.jar 2>/dev/null; find . -name '*oplus-telephony-common*' | head; unzip -l system/framework/oplus-telephony-common.jar 2>/dev/null | grep dex; grep -c "oplus-telephony-common" system/etc/classpaths/*.pb system/system/etc/classpaths/*.pb 2>/dev/null
