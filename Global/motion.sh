#!/bin/bash
set -eu
q=/usr/lib64/qt6/bin/qdbus
flag="$XDG_RUNTIME_DIR/orbita-glass-wobbly"
bash "$(dirname "$0")/panel.sh"
effect() { "$q" org.kde.KWin /Effects "org.kde.kwin.Effects.$1" wobblywindows; }
if [[ $(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) == com.marvinnation.orbitaglass.desktop ]]; then
    # Optional per-user panel preference. Plasma can resize the panel during a style change.
    panel=$(kreadconfig6 --file orbitaglassrc --group Panel --key Id || :)
    height=$(kreadconfig6 --file orbitaglassrc --group Panel --key Height || :)
    if [[ $panel =~ ^[1-9][0-9]*$ && $height =~ ^[1-9][0-9]{1,2}$ ]]; then
        sleep 1
        if [[ $(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) == com.marvinnation.orbitaglass.desktop ]]; then
            "$q" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "var p=panelById($panel); if(p && p.location===\"bottom\" && p.height!=$height) p.height=$height;"
        fi
    fi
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
