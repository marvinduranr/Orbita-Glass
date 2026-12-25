#!/bin/bash
set -eu
dir=$(cd -- "$(dirname -- "$0")" && pwd)
if [[ ${ORBITA_OPAQUE:-0} != 1 && -x /lib64/ld-linux-x86-64.so.2 && -f "$dir/glass.so" && "$dir" != *" "* ]]; then
 export ORBITA_TITLE_SCHEME="$dir/OrbitaGlass.colors"
 exec /lib64/ld-linux-x86-64.so.2 --preload "$dir/glass.so" /usr/bin/dolphin -stylesheet "$dir/glass.qss" --new-window "${1:-$HOME}"
fi
exec dolphin -stylesheet "$dir/opaque.qss" --new-window "${1:-$HOME}"
