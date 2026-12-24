#!/bin/sh
#
# EC200A field self-check: USB enumeration -> serial -> SIM/signal/registration
# usage: check-modem.sh [AT port]   default /dev/ttyUSB2
#

AT_PORT=${1:-/dev/ttyUSB2}

have() { command -v "$1" >/dev/null 2>&1; }

echo "== 1. USB"
if have lsusb; then
    lsusb | grep -i 2c7c || echo "  !! no 2c7c device: check HOST strap/power"
else
    cat /sys/kernel/debug/usb/devices 2>/dev/null | grep -i -E "Vendor|Product" | head
fi

echo "== 2. serial"
ls /dev/ttyUSB* 2>/dev/null || echo "  !! no ttyUSB (see kernel/option-pid.md)"

echo "== 3. net"
ip link 2>/dev/null | grep -E 'usb|wwan|eth' || ifconfig -a | grep -E '^usb|^wwan|^eth'

echo "== 4. AT"
if [ ! -c "$AT_PORT" ]; then
    echo "  !! $AT_PORT not found"
    exit 1
fi

at_test() {
    if have chat; then
        chat -t 3 -e '' "$1" 'OK' <"$AT_PORT" >"$AT_PORT" 2>/dev/null
    elif have timeout; then
        ( printf '%s\r' "$1" > "$AT_PORT"; sleep 1 ) &
        timeout 2 cat "$AT_PORT" 2>/dev/null | grep -q 'OK'
    else
        echo "  !! neither chat nor timeout available"
        return 1
    fi
}

for c in 'AT' 'AT+CPIN?' 'AT+CSQ' 'AT+CREG?' 'AT+CGREG?' 'AT+COPS?' 'AT+QCFG="usbnet"'; do
    printf '  %-18s ' "$c"
    if at_test "$c"; then echo OK; else echo FAIL; fi
done

echo
echo "notes:"
echo "  AT+CPIN?   READY means SIM is ready"
echo "  AT+CSQ     15~31 is good"
echo "  AT+CREG?   0,1 means registered"
echo "  AT+QCFG=\"usbnet\"  value decides ECM/RNDIS; AT+CFUN=1,1 after change"
