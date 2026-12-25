#!/bin/bash
set -eu
cd -- "$(dirname "$0")"
data=${XDG_DATA_HOME:-$HOME/.local/share}
dir="$data/orbita-glass/settings"
./build.sh
install -d "$dir" "$data/applications"
install -m644 glass.qss OrbitaGlass.colors "$dir/"
install -m755 try.sh "$dir/"
install -m755 glass.so "$dir/bridge.new"
mv "$dir/bridge.new" "$dir/glass.so"
cat > "$data/applications/com.marvinnation.OrbitaSettings.desktop" <<ENTRY
[Desktop Entry]
Type=Application
Name=System Settings — Órbita Glass
Name[es]=Preferencias del sistema — Órbita Glass
Comment=Open the KDE color settings with a translucent window
Icon=systemsettings
Exec="$dir/try.sh"
Categories=Qt;KDE;Settings;
Terminal=false
ENTRY
