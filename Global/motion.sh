#!/bin/bash
set -eu
q=/usr/lib64/qt6/bin/qdbus
flag="$XDG_RUNTIME_DIR/orbita-glass-wobbly"
effect() { "$q" org.kde.KWin /Effects "org.kde.kwin.Effects.$1" wobblywindows; }
if [[ $(kreadconfig6 --file plasmarc --group Theme --key name) == OrbitaGlassDark ]]; then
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
