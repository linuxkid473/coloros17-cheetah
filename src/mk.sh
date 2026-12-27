set -e
apt-get update -qq >/dev/null; apt-get install -y -qq default-jre-headless dexdump >/dev/null 2>&1
cd /tmp; java -jar /w/apktool.jar d --no-debug-info -f -o p /w/shell.jar >/dev/null
rm -rf p/smali*/*; mkdir -p p/smali/com/pixel/port; cp /w/ProjectStub.smali p/smali/com/pixel/port/
java -jar /w/apktool.jar b -f -o out.jar p >/dev/null
cp out.jar /w/pixel-project-stub.jar; mkdir x; cd x; unzip -q ../out.jar; ls; dexdump classes*.dex | grep -E "Class descriptor|      name +:"
