#!/bin/bash
set -eu
dir=$(cd -- "$(dirname -- "$0")" && pwd)
export ORBITA_TITLE_SCHEME="$dir/OrbitaGlass.colors"
exec /lib64/ld-linux-x86-64.so.2 --preload "$dir/glass.so" /usr/bin/systemsettings "${1:-kcm_colors}"
