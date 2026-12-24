#!/bin/sh
#
# PPP dial-up (optional; pppd is not part of the default rootfs).
# The rootfs is read-only, so peers/chat files live under /tmp/ppp.
#
# usage: APN=ctnet AT_PORT=/dev/ttyUSB2 dial-ppp.sh
#

APN=${APN:-}
AT_PORT=${AT_PORT:-/dev/ttyUSB2}
DIR=$(cd "$(dirname "$0")" && pwd)
SRC=$DIR/ppp
PPP_DIR=${PPP_DIR:-/tmp/ppp}

command -v pppd >/dev/null 2>&1 || {
    echo "!! pppd not installed (default rootfs has no pppd)"; exit 1;
}
[ -c "$AT_PORT" ] || { echo "!! $AT_PORT not found"; exit 1; }
[ -f "$SRC/peers/ec200a" ] || { echo "!! missing $SRC/peers/ec200a"; exit 1; }
[ -n "$APN" ] || { echo "!! APN is empty"; exit 1; }

mkdir -p "$PPP_DIR/peers"
sed -e "s|@TTY@|$AT_PORT|g" -e "s|@CHAT@|$PPP_DIR/ec200a-chat|g" \
    "$SRC/peers/ec200a" > "$PPP_DIR/peers/ec200a"
sed "s|@APN@|$APN|g" "$SRC/ec200a-chat" > "$PPP_DIR/ec200a-chat"
chmod 600 "$PPP_DIR/ec200a-chat"

echo "== ppp APN=$APN TTY=$AT_PORT"
killall pppd 2>/dev/null
pppd file "$PPP_DIR/peers/ec200a"

sleep 3
ip addr show ppp0 2>/dev/null || echo "!! ppp0 not up; check pppd output"
ping -c3 223.5.5.5
