#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
python3 build.py
data=${XDG_DATA_HOME:-$HOME/.local/share}
conf=${XDG_CONFIG_HOME:-$HOME/.config}
id=com.marvinnation.orbitaglass.desktop
defaults="$data/plasma/look-and-feel/$id/contents/defaults"
test -f "$defaults"
backup=$(mktemp -d "$data/orbita-glass/style-backup.XXXXXXXX")
echo "$backup"
cp "$defaults" "$backup/defaults"
cp "$conf/kdeglobals" "$backup/kdeglobals"
cp "$conf/kdedefaults/kdeglobals" "$backup/kdedefaults"
mkdir -p "$data/union/styles" "$data/color-schemes"
cp -r stage/union/styles/orbitaglassdark "$data/union/styles/"
cp stage/color-schemes/OrbitaGlassDark.colors "$data/color-schemes/"
union-styletool list 2>&1 | grep orbitaglassdark
cp "../Global/$id/contents/defaults" "$defaults"
kwriteconfig6 --file "$conf/kdedefaults/kdeglobals" --group KDE --key unionStyle orbitaglassdark
if [[ $(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) == "$id" ]]; then
  kwriteconfig6 --file "$conf/kdedefaults/kdeglobals" --group KDE --key widgetStyle Union
  plasma-apply-colorscheme OrbitaGlassDark
  kwriteconfig6 --file "$conf/kdedefaults/kdeglobals" --group General --key ColorScheme OrbitaGlassDark
fi
