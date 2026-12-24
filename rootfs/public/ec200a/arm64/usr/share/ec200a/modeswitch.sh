#!/bin/sh
#
# Switch a zero-CD (U disk) dongle to the network/serial composition.
# usage: modeswitch.sh [VID] [PID]   default 2c7c 6000
#

VID=${1:-2c7c}
PID=${2:-6000}

command -v usb_modeswitch >/dev/null || { echo "!! usb_modeswitch not installed"; exit 1; }

echo "== before"
lsusb | grep -i "$VID" || true

for i in 1 2 3; do
    lsusb | grep -qi "$VID:$PID" || break
    echo "== switch attempt $i"
    usb_modeswitch -v "0x$VID" -p "0x$PID" -J 2>/dev/null || \
    usb_modeswitch -v "0x$VID" -p "0x$PID" -K 2>/dev/null || true
    sleep 3
done

echo "== after"
lsusb | grep -i "$VID" || echo "  !! device still not visible"
ls /dev/ttyUSB* 2>/dev/null
ip link 2>/dev/null | grep -E 'usb|wwan' || true
