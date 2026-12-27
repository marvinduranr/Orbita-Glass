#!/bin/bash
set -eu
cd "$(dirname "$0")"
stage=$(mktemp -d /tmp/orbita-qa.XXXXXXXX)
trap 'rm -rf -- "$stage"' EXIT
if [[ ${1:-} == --live ]]; then
    python3 ../build.py release "$stage/packages"
    cp cycle.sh ../layout.py "$stage/packages/"
    chmod 755 "$stage" "$stage/packages"
    chmod 644 "$stage/packages/"{*.tar.gz,*.sha256,layout.py,cycle.sh}
    bash clean.sh bash "$stage/packages/cycle.sh" --live
    exit
fi
python3 ../build.py test "$stage/packages"
cp knshandler cycle.sh ../layout.py "$stage/packages/"
chmod 755 "$stage" "$stage/packages" "$stage/packages/knshandler" "$stage/packages/cycle.sh"
chmod 644 "$stage/packages/"*.plasmoid "$stage/packages/"*.tar.gz "$stage/packages/layout.py"
bash clean.sh "$stage/packages/cycle.sh"
