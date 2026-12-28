#!/system/bin/sh
# ColorOS never tells Pixel's fingerprint HAL that a finger is on the sensor (on OnePlus the touch chip does).
# Watch the touchscreen and send onPointerDown/onPointerUp while a fingerprint operation is running.
X=717; Y=2360; R=190
TOUCH=
for d in /dev/input/event*; do getevent -p $d 2>/dev/null | grep -q synaptics_tcm_touch && TOUCH=$d; done
[ -n "$TOUCH" ] || exit 1
pressed=0; req=; x=-999; y=-999; down=0
send_up() {
  service call fingerprint 35 i64 $req i32 0 i32 1 i32 24 i32 0 f $X f $Y f 100 f 100 >/dev/null
  pressed=0; log -t fpbridge "up req=$req"
}
getevent -l $TOUCH | while read type code value rest; do
  case $code in
    ABS_MT_POSITION_X) x=$((0x$value));;
    ABS_MT_POSITION_Y) y=$((0x$value));;
    BTN_TOUCH) [ "$value" = DOWN ] && down=1 || { down=0; x=-999; y=-999; };;
    SYN_REPORT)
      inside=0
      if [ $down = 1 ] && [ $((x-X)) -lt $R ] && [ $((X-x)) -lt $R ] && [ $((y-Y)) -lt $R ] && [ $((Y-y)) -lt $R ]; then inside=1; fi
      if [ $inside = 1 ] && [ $pressed = 0 ]; then
        # one lookup per touch: the id of the running enrol or unlock
        pressed=2
        req=$(dumpsys fingerprint 2>/dev/null | grep 'Current operation' | grep -o 'requestId=[0-9]*' | head -1 | cut -d= -f2)
        if [ -n "$req" ]; then
          service call fingerprint 34 i64 $req i32 0 i32 1 i32 24 i32 0 f $x f $y f 100 f 100 >/dev/null
          service call fingerprint 36 i32 2 i64 $req i32 0 >/dev/null
          pressed=1; log -t fpbridge "down req=$req x=$x y=$y"
        fi
      elif [ $inside = 0 ]; then
        [ $pressed = 1 ] && send_up
        pressed=0
      fi;;
  esac
done
