#!/bin/bash
set -eu
source "$(dirname "$0")/dbus.sh"
effect() { "$q" org.kde.KWin /Effects "org.kde.kwin.Effects.$1" "$2"; }

# Older Live builds suppressed Wobbly Windows until the next theme switch.
legacy="$XDG_RUNTIME_DIR/orbita-glass-wobbly"
if [[ -f $legacy ]]; then
    if [[ $(kreadconfig6 --file kwinrc --group Plugins --key wobblywindowsEnabled) == true && $(effect isEffectLoaded wobblywindows) == false ]]; then
        effect loadEffect wobblywindows
    fi
    unlink "$legacy"
fi

# Keep explicit Desktop Effects choices. In automatic mode only unload
# the helper if this service was responsible for loading it.
id=orbitaglassmotion
flag="$XDG_RUNTIME_DIR/orbita-glass-motion-managed"
choice=$(kreadconfig6 --file kwinrc --group Plugins --key "${id}Enabled" --default auto)
theme=$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage)
if [[ $choice == true ]]; then
    if [[ -f $flag ]]; then unlink "$flag"; fi
elif [[ $choice == auto && $theme == com.marvinnation.orbitaglass.desktop ]]; then
    if [[ $(effect isEffectLoaded "$id") == false ]]; then
        if [[ $(effect loadEffect "$id") == true ]]; then
            touch "$flag"
        else
            echo "KWin could not load Órbita Glass Motion" >&2
        fi
    fi
elif [[ -f $flag ]]; then
    if [[ $(effect isEffectLoaded "$id") == true ]]; then effect unloadEffect "$id"; fi
    unlink "$flag"
fi
