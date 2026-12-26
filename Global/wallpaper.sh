#!/bin/bash
set -eu
file="${XDG_CONFIG_HOME:-$HOME/.config}/kdedefaults/kscreenlockerrc"
image="${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers/OrbitaGlassObservatorio/contents/images/3840x2160.png"
# Manage only our exact defaults. User preferences remain in kscreenlockerrc.
defaults=$(printf '[Greeter][Wallpaper][org.kde.image][General]\nImage=%s\nPreviewImage=%s\n' "$image" "$image")
if [[ -L $file ]]; then exit 0; fi
legacy=${defaults//3840x2160/1672x941}
if [[ -f $file ]] && printf "%s\n" "$legacy" | cmp -s - "$file"; then
    unlink "$file"
fi
if [[ $(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) == com.marvinnation.orbitaglass.desktop && -f $image ]]; then
    if [[ ! -e $file ]]; then
        mkdir -p "$(dirname "$file")"
        ( set -C; printf '%s\n' "$defaults" > "$file" )
    fi
elif [[ -f $file ]] && printf '%s\n' "$defaults" | cmp -s - "$file"; then
    unlink "$file"
fi
