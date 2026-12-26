# Find the Qt 6 D-Bus client across distributions.
for candidate in qdbus6 qdbus-qt6 /usr/lib64/qt6/bin/qdbus /usr/lib/qt6/bin/qdbus qdbus; do
    if q=$(command -v "$candidate"); then return 0; fi
done
echo "Install the Qt D-Bus command line tool." >&2
exit 1
