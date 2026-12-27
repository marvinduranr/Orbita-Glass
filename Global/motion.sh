#!/bin/bash
set -eu
source "$(dirname "$0")/dbus.sh"
bash "$(dirname "$0")/wallpaper.sh"
if [[ -f $(dirname "$0")/Session/sync.py ]]; then
    python3 "$(dirname "$0")/Session/sync.py" || echo "Session styling unavailable" >&2
fi
bash "$(dirname "$0")/effects.sh"
bash "$(dirname "$0")/panel.sh"
