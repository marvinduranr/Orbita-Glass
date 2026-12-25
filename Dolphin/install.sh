#!/bin/bash
set -eu
cd -- "$(dirname -- "$0")"
data=${XDG_DATA_HOME:-$HOME/.local/share}
dir="$data/orbita-glass/dolphin"
install -Dm644 glass.qss "$dir/glass.qss"
install -Dm644 OrbitaGlass.colors "$dir/OrbitaGlass.colors"
install -Dm644 opaque.qss "$dir/opaque.qss"
./build.sh
install -Dm755 glass.so "$dir/bridge.new"
mv "$dir/bridge.new" "$dir/glass.so"
install -Dm755 try.sh "$dir/try.sh"
mkdir -p "$data/applications"
cat > "$data/applications/com.marvinnation.OrbitaDolphin.desktop" <<ENTRY
[Desktop Entry]
Type=Application
Name=Dolphin — Órbita Glass
Comment=Open a new Dolphin window with the Glass Dark style
Icon=org.kde.dolphin
Exec="$dir/try.sh" %u
Categories=Qt;KDE;System;FileManager;
Terminal=false
ENTRY
