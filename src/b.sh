set -e
apt-get update -qq >/dev/null; apt-get install -y -qq default-jre-headless dexdump unzip zip >/dev/null 2>&1
cd /tmp; java -jar /w/apktool.jar d --no-debug-info -f -o d /w/in.jar >/dev/null
f=$(find d -name OplusTelephonyFactoryImpl.smali); cp /w/Factory.smali $f; cp /w/EsimNameOnly.smali $(dirname $f)/
find d -name OplusFeatureCache.smali -exec grep -E "method.* set\(" {} +
java -jar /w/apktool.jar b -f -o out.jar d >/dev/null
mkdir o n; unzip -q /w/in.jar -d o; unzip -q out.jar -d n; cp n/classes*.dex o/; (cd o && zip -q -r -X /w/out.jar . )
for x in o/classes*.dex; do dexdump -d $x > t; grep -A20 "|\[.*OplusTelephonyFactoryImpl.getFeature:" t | cut -d'|' -f2- ; done
