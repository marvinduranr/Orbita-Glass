#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
data=${XDG_DATA_HOME:-$HOME/.local/share}
config=${XDG_CONFIG_HOME:-$HOME/.config}
root=$data/orbita-glass
widget=com.marvinnation.glassdivider
units=$config/systemd/user
source Global/dbus.sh
test -f Live/live.so || Live/build.sh
mkdir -p "$root/dolphin" "$units" "$data/plasma/plasmoids"
install -m755 Live/live.so "$root/live.new"
mv "$root/live.new" "$root/live.so"
install -m644 Dolphin/glass.qss "$root/dolphin/"
mkdir -p "$root/Session"
install -m644 Session/{build.py,sync.py,OrbitaSurface.qml} "$root/Session/"
mkdir -p "$data/kwin/effects"
cp -R KWin/orbitaglassmotion "$data/kwin/effects/"
install -m755 Global/{dbus.sh,panel.sh,motion.sh,wallpaper.sh,effects.sh} "$root/"
cp -R "$widget" "$data/plasma/plasmoids/"
python3 Global/integrate.py
cp Global/orbita-motion.{service,path} "$units/"
systemctl --user daemon-reload
systemctl --user enable orbita-motion.service orbita-motion.path
systemctl --user restart plasma-plasmashell.service
sleep 3
systemctl --user restart orbita-motion.path
systemctl --user start orbita-motion.service
