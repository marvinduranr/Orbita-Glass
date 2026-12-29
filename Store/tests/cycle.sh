#!/bin/bash
set -eu
test -f "$HOME/.orbita-disposable" || exit 2
packages=$(dirname "$0")
theme=com.marvinnation.orbitaglass.desktop
test ! -e "$XDG_DATA_HOME"
test "$HOME" != "/" && [[ "$HOME" == /tmp/orbita-user.* ]]
if [[ ${1:-} == --live ]]; then
    (cd "$packages" && sha256sum -c Orbita-Glass-Dark-1.0.2.tar.gz.sha256)
    test ! -e "$XDG_DATA_HOME/plasma/plasmoids/com.marvinnation.glassdivider"
    timeout 240 kpackagetool6 -t Plasma/LookAndFeel -i "$packages/Orbita-Glass-Dark-1.0.2.tar.gz"
else
    export KPACKAGE_DEP_RESOLVERS_PATH="$packages"
    timeout 60 kpackagetool6 -t Plasma/LookAndFeel -i "$packages/TEST-ONLY.tar.gz"
    cat resolved
    test "$(sort -u resolved | wc -l)" = 6
fi
for notice in contents/previews/splash.png contents/splash/Splash.qml contents/previews/fullscreenpreview.jpg INSTALL.md CREDITS.md LICENSES/{MIT.txt,CC-BY-4.0.txt,GPL-3.0-only.txt,Aurora-CREDITS.md}; do
 test -s "$XDG_DATA_HOME/plasma/look-and-feel/$theme/$notice"
done
for path in icons/Orbita-Libre/index.theme plasma/desktoptheme/OrbitaGlassDark/metadata.json kwin/tabbox/orbitaglassdark/metadata.json aurorae/themes/OrbitaGlassDark/decoration.svg color-schemes/OrbitaGlassDark.colors wallpapers/OrbitaGlassMarea/contents/images/3840x2160.png; do
 test -s "$XDG_DATA_HOME/$path" || { echo "Missing $path"; exit 1; }
done
expected=org.kde.plasma.panelspacer
if [[ ${1:-} != --live ]]; then
    kpackagetool6 -t Plasma/Applet -i "$packages"/Orbita-Glass-Divider-*.plasmoid
    expected=com.marvinnation.glassdivider
fi
export QT_QPA_PLATFORM=wayland WAYLAND_DISPLAY=orbita-test XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=KDE KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 LIBGL_ALWAYS_SOFTWARE=1
env -u WAYLAND_DISPLAY kwin_wayland --virtual --width 1920 --height 1080 --socket orbita-test >kwin.log 2>&1 &
kw=$!
trap 'tail -6 kwin.log; tail -12 shell.log; kill "$pl" "$kw" 2>/dev/null || :' EXIT
sleep 2
plasmashell --no-respawn >shell.log 2>&1 & pl=$!
sleep 5
qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'print(JSON.stringify(panels().map(function(p){return [p.height,p.widgets().length]})))'
inspect() {
 qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'print(JSON.stringify(panels().map(function(p){return [p.id,p.height,p.widgets().length]}))); desktops().forEach(function(d){d.currentConfigGroup=["Wallpaper","org.kde.image","General"];print(d.readConfig("Image"));})'
}
plasma-apply-lookandfeel -k -a org.kde.breezedark.desktop
sleep 2
python3 "$packages/layout.py" backup previous
inspect >before
plasma-apply-lookandfeel -k -a "$theme"
sleep 3
inspect >appearance
cat before appearance
diff before appearance
plasma-apply-lookandfeel -k -a "$theme" --resetLayout
sleep 5
inspect >layout
cat layout
qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'panels().forEach(function(p){p.widgets().forEach(function(w){w.currentConfigGroup=["General"];print(w.type+" "+w.readConfig("length","-")+" "+w.readConfig("expanding","-"));});})' >widgets
cat widgets
test "$(grep -oF "$expected" widgets | wc -l)" = 2
if [[ $expected == org.kde.plasma.panelspacer ]]; then
    test "$(grep -oF "$expected 23 false" widgets | wc -l)" = 2
fi
cp .config/kdedefaults/kwinrc orbita-kwinrc
cp .config/kdedefaults/kdeglobals orbita-kdeglobals
cat .config/kdedefaults/{package,kdeglobals,kwinrc,plasmarc}
grep -q ',56,9' layout
grep -q 'OrbitaGlassMarea' layout
plasma-apply-lookandfeel -k -a org.kde.breezedark.desktop
sleep 2
kpackagetool6 -t Plasma/LookAndFeel -r "$theme"
test ! -e "$XDG_DATA_HOME/plasma/look-and-feel/$theme"
test -s "$XDG_DATA_HOME/icons/Orbita-Libre/index.theme"
kill "$pl"; wait "$pl" || true
python3 "$packages/layout.py" restore previous --offline
plasmashell --no-respawn >shell.log 2>&1 & pl=$!
sleep 5
inspect >restored; cat restored; diff before restored
grep -q "LayoutName=orbitaglassdark" orbita-kwinrc
grep -q "^ColorScheme=OrbitaGlassDark" orbita-kdeglobals
echo PASS
