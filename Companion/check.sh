#!/bin/bash
set -eu
test -f "$HOME/.orbita-disposable"
ORB_CAPTURE=${1:-}
pkg=$(dirname "$0")
mkdir -p "$XDG_DATA_HOME"
cd "$XDG_DATA_HOME"
mkdir icons
cp -r "$pkg/Orbita-Libre" icons/
unpack(){ mkdir -p "$1"; tar xf "$pkg/$2.tar.gz" -C "$1"; }
unpack plasma/look-and-feel Orbita-Glass-Dark-1.0.2
unpack color-schemes colorschemes
unpack aurorae/themes aurorae
unpack kwin/tabbox kwinswitcher
unpack plasma/desktoptheme plasma-themes
unpack wallpapers wallpaper
cd "$HOME"
tar xf "$pkg/apps.tar.gz"
setup(){ python3 Orbita-Glass-Apps-*/setup.py "$@"; }
setup check
setup install
cmp Orbita-Glass-Apps-*/glass.qss "$XDG_DATA_HOME/orbita-glass-apps/dolphin/glass.qss"
if setup install; then exit 1; fi
export QT_QPA_PLATFORM=wayland WAYLAND_DISPLAY=orbita-test XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=KDE KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 LIBGL_ALWAYS_SOFTWARE=1
unset QT_QUICK_BACKEND
env -u WAYLAND_DISPLAY kwin_wayland --virtual --width 1440 --height 900 --socket orbita-test >kwin.log 2>&1 &
kw=$!
trap 'kill "$kw" 2>/dev/null || :' EXIT
sleep 2
plasmashell --no-respawn >shell.log 2>&1 &
sleep 5
full=com.marvinnation.orbitaglass.apps.desktop
apply(){ plasma-apply-lookandfeel -k -a "$1"; sleep 2; }
apply "$full"
cat .config/kdedefaults/kdeglobals
for key in LookAndFeelPackage widgetStyle unionStyle; do echo "$key=$(kreadconfig6 --file kdeglobals --group KDE --key "$key")"; done
start(){
 grep -q "^Exec=\"$XDG_DATA_HOME/orbita-glass-apps/launch\" $1" "$XDG_DATA_HOME/applications/$2.desktop"
 "$XDG_DATA_HOME/orbita-glass-apps/launch" "$1" >"$1.log" 2>&1 &
 pid=$!
 sleep 4
 grep -q '/orbita-glass-apps/live.so' "/proc/$pid/maps" || { tail "$1.log"; exit 1; }
 grep -q UnionWidgetsStyle "/proc/$pid/maps"
 echo "LIVE $1 $pid"
}
capture(){
 timeout 12 spectacle -b -n -f -o "$HOME/$1.png"
 if [[ -n ${ORB_CAPTURE:-} ]]; then echo "IMG$1 $(base64 -w0 "$HOME/$1.png")"; fi
}
start dolphin org.kde.dolphin
dp=$pid
capture Dolphin
start systemsettings systemsettings
sp=$pid
capture Settings
apply org.kde.breezedark.desktop
kill -0 "$dp" "$sp"
apply "$full"
kill -0 "$dp" "$sp"
test "$(kreadconfig6 --file kdeglobals --group KDE --key widgetStyle)" = Union
test "$(kreadconfig6 --file kdeglobals --group KDE --key unionStyle)" = orbitaglassapps
apply org.kde.breezedark.desktop
kill "$dp" "$sp"
setup uninstall
test -z "$(kreadconfig6 --file kdeglobals --group KDE --key unionStyle)"
test ! -e "$XDG_DATA_HOME/orbita-glass-apps"
test ! -e "$XDG_DATA_HOME/applications/org.kde.dolphin.desktop"
test ! -e "$XDG_DATA_HOME/plasma/look-and-feel/$full"
test -s "$XDG_DATA_HOME/plasma/look-and-feel/com.marvinnation.orbitaglass.desktop/metadata.json"
echo PASS
