#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
out=$(realpath -m "${1:?Specify an output directory}")
mkdir -p "$out"
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
name=Orbita-Glass-Apps-0.1.1
pkg=$temp/$name
mkdir -p "$pkg"
cp Companion/{setup.py,README.md} Global/launch Live/{build.sh,live.cpp} Dolphin/glass.qss ApplicationStyle/glass.css Store/branding/{MIT,CC-BY-4.0}.txt "$pkg/"
sed -i 's/"com.marvinnation.orbitaglass.desktop"/"com.marvinnation.orbitaglass.apps.desktop"/' "$pkg/live.cpp"
grep -q 'theme=="com.marvinnation.orbitaglass.apps.desktop"' "$pkg/live.cpp"
bash "$pkg/build.sh"
tar -C "$temp" --owner=0 --group=0 -czf "$out/$name.tar.gz" "$name"
(cd "$out"; sha256sum "$name.tar.gz" > "$name.tar.gz.sha256")
