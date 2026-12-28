#!/usr/bin/env python3
"""Stop the camera preview crashing: make four BasicToneFree functions in libCombineLut.so return at once.
Usage: patch_libcombinelut.py IN.so OUT.so   (offsets are for the PLK110_17.0.2.301 library only)"""
import sys
data = bytearray(open(sys.argv[1], 'rb').read())
OFFSETS = [0x2B5BC, 0x30AD8, 0x38160, 0x3BEC0]
for off in OFFSETS:
    data[off:off + 4] = bytes.fromhex('c0035fd6')  # ret
open(sys.argv[2], 'wb').write(data)
