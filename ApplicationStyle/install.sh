#!/bin/bash
set -eu
cd "$(dirname "$0")"
python3 build.py
data=${XDG_DATA_HOME:-$HOME/.local/share}
mkdir -p "$data/union/styles" "$data/color-schemes"
cp -r stage/union/styles/orbitaglassdark "$data/union/styles/"
cp stage/color-schemes/OrbitaGlassDark.colors "$data/color-schemes/"
