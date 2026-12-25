#!/bin/bash
set -eu
cd "$(dirname "$0")"
python3 -c 'import json;print("u"+json.dumps(open("surfaces.js").read()))' > surfaces.inc
gcc -Wall -O2 -fPIC -shared glass.c -o glass.so.new -Wl,-z,defs,-z,now -l:libQt6Widgets.so.6 -l:libQt6Gui.so.6 -l:libQt6Core.so.6 -l:libKF6WindowSystem.so.6 -l:libstdc++.so.6 -l:libQt6QuickWidgets.so.6 -l:libQt6Quick.so.6 -l:libQt6Qml.so.6
mv glass.so.new glass.so
