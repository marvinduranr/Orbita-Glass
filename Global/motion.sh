#!/bin/bash
set -eu
source "$(dirname "$0")/dbus.sh"
flag="$XDG_RUNTIME_DIR/orbita-glass-wobbly"
bash "$(dirname "$0")/panel.sh"
effect() { "$q" org.kde.KWin /Effects "org.kde.kwin.Effects.$1" wobblywindows; }
if [[ $(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) == com.marvinnation.orbitaglass.desktop ]]; then
    if [[ $(effect isEffectLoaded) == true ]]; then
        effect unloadEffect
        touch "$flag"
    fi
elif [[ -f $flag ]]; then
    if [[ $(kreadconfig6 --file kwinrc --group Plugins --key wobblywindowsEnabled) == true && $(effect isEffectLoaded) == false ]]; then
        effect loadEffect
    fi
    rm -f "$flag"
fi
