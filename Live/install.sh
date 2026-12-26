#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
data=${XDG_DATA_HOME:-$HOME/.local/share}
config=${XDG_CONFIG_HOME:-$HOME/.config}
root=$data/orbita-glass
widget=com.marvinnation.glassdivider
units=$config/systemd/user
test -f "$root/dolphin/glass.qss"
test -f "$root/launch"
test -f Live/live.so
b=$(mktemp -d "$root/live-backup.XXXXXXXX")
echo "$b"
cp -a "$root/launch" "$root/motion.sh" "$units/orbita-motion.path" "$data/plasma/plasmoids/$widget" "$config/plasma-org.kde.plasma.desktop-appletsrc" "$b/"
for f in live.so panel.sh;do if [[ -f "$root/$f" ]];then cp "$root/$f" "$b";fi;done
install -m755 Live/live.so "$root/live.new"
mv "$root/live.new" "$root/live.so"
install -m755 Global/{launch,panel.sh,motion.sh} "$root/"
cp -r "$widget/contents" "$data/plasma/plasmoids/$widget/"
cp Global/orbita-motion.path "$units/"
systemctl --user daemon-reload
systemctl --user restart plasma-plasmashell.service
sleep 3
systemctl --user restart orbita-motion.path
systemctl --user start orbita-motion.service
