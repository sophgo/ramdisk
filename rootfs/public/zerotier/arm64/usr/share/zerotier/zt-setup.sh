#!/bin/sh
#
# 4G + ZeroTier bring-up (installed package or 4G SD package)
#
#   1. persist identity under /mnt/data/zerotier
#   2. bring up 4G via the EC200A 4g-net.sh
#   3. start ZeroTier and join NETWORK_ID
#

DIR=$(cd "$(dirname "$0")" && pwd)

CONF=${CONF:-}
if [ -z "$CONF" ]; then
    if [ -f /etc/zerotier/zerotier.conf ]; then
        CONF=/etc/zerotier/zerotier.conf
    elif [ -f "$DIR/zerotier.conf" ]; then
        CONF=$DIR/zerotier.conf
    fi
fi
[ -n "$CONF" ] && [ -f "$CONF" ] && . "$CONF"
[ -n "$CONF" ] && [ -f "$CONF.local" ] && . "$CONF.local"

NETWORK_ID=${NETWORK_ID:-}
ZT_PERSIST=${ZT_PERSIST:-/mnt/data/zerotier}
ZT_HOME=${ZT_HOME:-/var/lib/zerotier-one}

# Installed layout: /usr/sbin; SD package: next to this script
if [ -x /usr/sbin/zerotier-one ]; then
    ZT_BIN=/usr/sbin
else
    ZT_BIN=$DIR
fi
[ -x "$ZT_BIN/zerotier-one" ] || { echo "!! zerotier-one not found"; exit 1; }
[ -x "$ZT_BIN/zerotier-cli" ] || { echo "!! zerotier-cli not found"; exit 1; }

NET_SH=
for p in /usr/share/ec200a/4g-net.sh "$DIR/4g-net.sh"; do
    [ -x "$p" ] && NET_SH=$p && break
done
[ -n "$NET_SH" ] || { echo "!! 4g-net.sh not found (enable EC200A package)"; exit 1; }

if [ -z "$NETWORK_ID" ]; then
    echo "!! NETWORK_ID is empty ($CONF or .local)"
    exit 1
fi

echo "== 1. identity"
mkdir -p "$ZT_HOME"
if mkdir -p "$ZT_PERSIST" 2>/dev/null; then
    if mount | grep -q " $ZT_HOME "; then
        echo "   already mounted: $ZT_PERSIST"
    else
        if [ -f "$ZT_HOME/identity.secret" ] && [ ! -f "$ZT_PERSIST/identity.secret" ]; then
            cp -a "$ZT_HOME/." "$ZT_PERSIST/" && echo "   migrated identity from tmpfs"
        fi
        mount -o bind "$ZT_PERSIST" "$ZT_HOME" && echo "   $ZT_PERSIST -> $ZT_HOME"
    fi
else
    echo "   !! $ZT_PERSIST unavailable, identity lives in tmpfs"
fi

if [ ! -f "$ZT_HOME/identity.secret" ] && [ -f "$DIR/identity/identity.secret" ]; then
    cp -f "$DIR/identity/identity.secret" "$ZT_HOME/"
    cp -f "$DIR/identity/identity.public" "$ZT_HOME/"
    chmod 600 "$ZT_HOME/identity.secret"
    echo "   restored identity from $DIR/identity"
fi

echo "== 2. 4G link"
sh "$NET_SH" || { echo "!! 4G link failed"; exit 1; }

echo "== 3. TUN"
mkdir -p /dev/net
[ -e /dev/net/tun ] || mknod /dev/net/tun c 10 200

echo "== 4. start ZeroTier"
if pidof zerotier-one >/dev/null 2>&1; then
    killall zerotier-one 2>/dev/null
    n=0
    while pidof zerotier-one >/dev/null 2>&1 && [ $n -lt 20 ]; do
        sleep 1
        n=$((n+1))
    done
    sleep 3
fi
"$ZT_BIN/zerotier-one" "$ZT_HOME" -d
sleep 3

echo "== 5. join $NETWORK_ID"
"$ZT_BIN/zerotier-cli" join "$NETWORK_ID" 2>/dev/null
sleep 4
"$ZT_BIN/zerotier-cli" info
"$ZT_BIN/zerotier-cli" listnetworks

echo ""
echo "== done =="
if mount | grep -q " $ZT_HOME "; then
    echo "identity: $ZT_PERSIST (persistent)"
else
    echo "identity: tmpfs (will change on reboot)"
fi
echo "OK = usable; ACCESS_DENIED -> authorize at https://my.zerotier.com"
