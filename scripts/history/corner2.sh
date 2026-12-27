cd /v/system
show() { echo "== $1"; aapt2 dump resources $1 2>/dev/null | grep -A2 -E "(dimen|string|bool|integer-array|array)/.*(rounded_corner|[Cc]utout|status_bar_height|waterfall|screen_?round)" | grep -E "resource|\(\)|\(port|px|dp|\"M" | cut -c1-150 | head -24; }
for a in my_product/overlay/*display*24831*.apk /m/vendor/overlay/framework-res__cheetah*.apk; do show $a; done
grep -rlE "rounded_corner|RoundedCorner" my_product/etc/*.xml my_product/vendor/etc 2>/dev/null | head; grep -hE "ro\.[a-z_.]*(corner|radius)" my_product/build.prop my_manifest/build.prop system/build.prop | head
