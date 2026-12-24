#!/bin/sh
#
# EC200A 4G link setup (ECM)
#   1. APN (AT+CGDCONT)
#   2. bind PDP to usb0 (AT+QNETDEVCTL)
#   3. usb0 address + default route
#   4. DNS and connectivity check
#
# Installed at /usr/share/ec200a/4g-net.sh; used by S99ec200a and
# zt-setup.sh. When run directly from the 4G SD package it also works
# with the config next to the script.
#

DIR=$(cd "$(dirname "$0")" && pwd)
ENV_APN=${APN:-}

CONF=${CONF:-}
if [ -z "$CONF" ]; then
    if [ -f /etc/ec200a/apn.conf ]; then
        CONF=/etc/ec200a/apn.conf
    elif [ -f "$DIR/apn.conf" ]; then
        CONF=$DIR/apn.conf
    fi
fi
[ -n "$CONF" ] && [ -f "$CONF" ] && . "$CONF"
[ -n "$CONF" ] && [ -f "$CONF.local" ] && . "$CONF.local"
APN=${ENV_APN:-$APN}

APN=${APN:-}
AT_PORT=${AT_PORT:-/dev/ttyUSB2}
IFACE=${IFACE:-usb0}
BOARD_IP=${BOARD_IP:-192.168.43.100}
UPSTREAM_GW=${UPSTREAM_GW:-192.168.43.1}
DNS=${DNS:-223.5.5.5}
PING_TARGET=${PING_TARGET:-223.5.5.5}

[ -n "$APN" ] || { echo "4g-net: APN not set (see /etc/ec200a/apn.conf)"; exit 1; }
[ -c "$AT_PORT" ] || { echo "4g-net: $AT_PORT not found"; exit 1; }

printf 'nameserver %s\n' "$DNS" > /tmp/resolv.conf
mount -o bind /tmp/resolv.conf /etc/resolv.conf 2>/dev/null || true

printf 'AT+CGDCONT=1,"IP","%s"\r' "$APN" > "$AT_PORT"
printf 'AT+QNETDEVCTL=1,1,1\r' > "$AT_PORT"
sleep 3

ifconfig "$IFACE" "$BOARD_IP" netmask 255.255.255.0 up
route add default gw "$UPSTREAM_GW" dev "$IFACE" 2>/dev/null || true
echo 2 > /proc/sys/net/ipv6/conf/"$IFACE"/accept_ra 2>/dev/null || true

if ping -c2 -W3 "$PING_TARGET" >/dev/null 2>&1; then
    echo "4g-net: link up (APN=$APN)"
else
    echo "4g-net: ping $PING_TARGET failed"
    exit 1
fi
