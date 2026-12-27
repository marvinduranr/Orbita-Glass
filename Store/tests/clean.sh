#!/bin/bash
set -eu
cd /tmp
exec podman unshare setpriv --reuid=1000 --regid=1000 --clear-groups env -i PATH=/usr/bin:/bin LANG=C.UTF-8 QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software DBUS_SYSTEM_BUS_ADDRESS=unix:path=/nonexistent bash -ec '
umask 077
export HOME=$(mktemp -d /tmp/orbita-user.XXXXXXXX)
export XDG_CONFIG_HOME="$HOME/.config" XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state" XDG_CACHE_HOME="$HOME/.cache" XDG_RUNTIME_DIR="$HOME/run" XDG_DATA_DIRS=/usr/local/share:/usr/share XDG_CONFIG_DIRS="$HOME/.config/kdedefaults:/etc/xdg"
mkdir "$XDG_RUNTIME_DIR"; cd "$HOME"; id; echo "$HOME"
touch "$HOME/.orbita-disposable"; cat /proc/self/uid_map
trap '\''sleep 2; cd /tmp; rm -rf -- "$HOME"'\'' EXIT
dbus-run-session -- "$@"
' bash "$@"
