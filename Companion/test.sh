#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
stage=$(mktemp -d /tmp/orbita-appqa.XXXXXXXX)
trap 'rm -rf -- "$stage"' EXIT
python3 Store/build.py release "$stage/pkg"
cp "$1" "$stage/pkg/apps.tar.gz"
cp Companion/check.sh "$stage/pkg/"
cp -r "${XDG_DATA_HOME:-$HOME/.local/share}/icons/Orbita-Libre" "$stage/pkg/"
chmod 755 "$stage" "$stage/pkg"
chmod 644 "$stage/pkg/"{*.tar.gz,check.sh}
bash Store/tests/clean.sh bash "$stage/pkg/check.sh" "${2:-}"
