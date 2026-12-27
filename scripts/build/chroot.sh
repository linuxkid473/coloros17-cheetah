set -e
mkdir -p /tmp/apex /r
[ -f /tmp/apex/runtime.img ] || unzip -p /m/system/system/apex/com.android.runtime.apex apex_payload.img > /tmp/apex/runtime.img
mountpoint -q /r || { mount -t tmpfs none /r; mkdir -p /r/system /r/apex/com.android.runtime /r/dev /r/proc /r/w /r/m /r/out /r/linkerconfig; mount --rbind /m/system/system /r/system; mount -o loop,ro /tmp/apex/runtime.img /r/apex/com.android.runtime; mount --bind /w /r/w; mount --rbind /m /r/m; mount --bind /dev /r/dev; mount -t proc proc /r/proc; }
