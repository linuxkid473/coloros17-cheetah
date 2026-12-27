set -e
cd /v/system
f=my_product/build.prop
sed -e 's/^ro.oplus.sys.unirender.composeuni.enable=1$/ro.oplus.sys.unirender.composeuni.enable=0/' -e 's/^persist.sys.unirender.composeuni.enable=1$/persist.sys.unirender.composeuni.enable=0/' -e 's/^persist.sys.altair.composeuni.enable=1$/persist.sys.altair.composeuni.enable=0/' -e 's/^ro.oplus.unirender.enable=true$/ro.oplus.unirender.enable=false/' $f > /tmp/p; cat /tmp/p > $f
printf '# OnePlus unified render engine hangs on Mali\non property:ro.persistent_properties.ready=true\n    setprop persist.sys.unirender.composeuni.enable 0\n    setprop persist.sys.altair.composeuni.enable 0\n' >> system/etc/init/pixel-port-adb.rc
grep -E "unirender|composeuni" $f system/etc/init/pixel-port-adb.rc; ls -Z $f system/etc/init/pixel-port-adb.rc
cd /; umount /v/system; e2fsck -fn /w/out/system.img > /tmp/fsck 2>&1 || { cat /tmp/fsck; exit 1; }; echo fsck-ok
