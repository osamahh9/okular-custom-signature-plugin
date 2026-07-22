#!/usr/bin/env bash
set -e

PART_DEST="/usr/lib/qt6/plugins/kf6/parts/okularpart.so"
GEN_DEST="/usr/lib/qt6/plugins/okular_generators/okularGenerator_poppler.so"

echo "=== Uninstalling Okular Custom Signature Suite ==="

if [ -f "$PART_DEST.orig" ]; then
    sudo cp "$PART_DEST.orig" "$PART_DEST"
    sudo rm -f "$PART_DEST.orig"
    echo "Restored original okularpart.so."
fi

if [ -f "$GEN_DEST.orig" ]; then
    sudo cp "$GEN_DEST.orig" "$GEN_DEST"
    sudo rm -f "$GEN_DEST.orig"
    echo "Restored original okularGenerator_poppler.so."
fi

# Remove any stale local user override plugin
LOCAL_GEN_DEST="$HOME/.local/lib/qt6/plugins/okular_generators/okularGenerator_poppler.so"
if [ -f "$LOCAL_GEN_DEST" ]; then
    rm -f "$LOCAL_GEN_DEST"
    echo "Removed local user plugin override."
fi

echo "=== Uninstall Complete! ==="
echo "Okular has been restored to factory default behavior."
