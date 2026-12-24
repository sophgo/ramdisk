#!/bin/sh
#
# ECM dial-up helper. Keep the single data-path implementation in
# 4g-net.sh so there is no second copy of APN/PDP logic.
#
# usage: APN=ctnet dial-ecm.sh
#

DIR=$(cd "$(dirname "$0")" && pwd)
[ -x "$DIR/4g-net.sh" ] || { echo "!! missing $DIR/4g-net.sh"; exit 1; }
exec sh "$DIR/4g-net.sh"
