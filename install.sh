#!/bin/bash
set -eu
cd "$(dirname "$0")"
data=${XDG_DATA_HOME:-$HOME/.local/share}
conf=${XDG_CONFIG_HOME:-$HOME/.config}
id=com.marvinnation.orbitaglass.desktop
if [[ ! -f "$data/icons/Orbita-Libre/index.theme" && ! -f /usr/share/icons/Orbita-Libre/index.theme ]]; then
 echo "Install Órbita Libre first from https://www.opendesktop.org/p/2384935/" >&2
 exit 1
fi
ApplicationStyle/install.sh
mkdir -p "$data/plasma/plasmoids"
cp -R com.marvinnation.glassdivider "$data/plasma/plasmoids/"
mkdir -p "$data/wallpapers"
cp -R Wallpapers/OrbitaGlass* "$data/wallpapers/"
mkdir -p "$data/kwin/tabbox"
cp -R Switcher/orbitaglassdark "$data/kwin/tabbox/"
mkdir -p "$data/plasma/desktoptheme" "$data/aurorae/themes" "$data/plasma/look-and-feel" "$conf/kdedefaults"
cp -R OrbitaGlassDark "$data/plasma/desktoptheme/"
cp -R KWin/OrbitaGlassDark "$data/aurorae/themes/"
cp -R "Global/$id" "$data/plasma/look-and-feel/"
# Plasma sets widgetStyle, but some versions skip the Union package ID.
kwriteconfig6 --file "$conf/kdedefaults/kdeglobals" --group KDE --key unionStyle orbitaglassdark
echo "Installed Órbita Glass Dark. Select it in System Settings > Global Theme."
