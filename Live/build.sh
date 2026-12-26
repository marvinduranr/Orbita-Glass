#!/bin/bash
set -eu
cd "$(dirname "$0")"
inc=${QT_INCLUDE:-/usr/include/qt6}
flags=()
for m in Core Gui Widgets Quick QuickWidgets Qml Network; do flags+=("-I$inc/Qt$m" "-l:libQt6$m.so.6"); done
${CXX:-g++} -std=c++20 -O2 -fPIC -shared -Wall -I"$inc" live.cpp "${flags[@]}" -l:libKF6WindowSystem.so.6 -Wl,-z,defs -o live.so.new
mv live.so.new live.so
