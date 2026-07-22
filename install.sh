#!/usr/bin/env bash
set -e

echo "=== Installing Complete Okular Custom Signature Suite ==="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$SCRIPT_DIR/bin"

PART_DEST="/usr/lib/qt6/plugins/kf6/parts/okularpart.so"
GEN_DEST="/usr/lib/qt6/plugins/okular_generators/okularGenerator_poppler.so"

REAL_HOME="${HOME}"
if [ -n "$SUDO_USER" ]; then
    REAL_HOME=$(eval echo "~$SUDO_USER")
fi

LOCAL_GEN_DIR="$REAL_HOME/.local/lib/qt6/plugins/okular_generators"
LOCAL_GEN_DEST="$LOCAL_GEN_DIR/okularGenerator_poppler.so"

# Backup original system files if backups don't exist
if [ -f "$PART_DEST" ] && [ ! -f "$PART_DEST.orig" ]; then
    echo "Backing up original okularpart.so to $PART_DEST.orig..."
    sudo cp "$PART_DEST" "$PART_DEST.orig"
fi

if [ -f "$GEN_DEST" ] && [ ! -f "$GEN_DEST.orig" ]; then
    echo "Backing up original okularGenerator_poppler.so to $GEN_DEST.orig..."
    sudo cp "$GEN_DEST" "$GEN_DEST.orig"
fi

# Copy patched binaries to system path
echo "Installing patched okularpart.so to $PART_DEST..."
sudo cp "$BIN_DIR/okularpart.so" "$PART_DEST"

echo "Installing patched okularGenerator_poppler.so to $GEN_DEST..."
sudo cp "$BIN_DIR/okularGenerator_poppler.so" "$GEN_DEST"

# Clean up any stale local user plugin copies that cause plugin path collisions
if [ -f "$LOCAL_GEN_DEST" ]; then
    echo "Removing stale local user plugin override at $LOCAL_GEN_DEST..."
    rm -f "$LOCAL_GEN_DEST"
fi

# Create default config if not exists
CONFIG_PATH="$HOME/.config/okular-custom-signature.conf"
if [ ! -f "$CONFIG_PATH" ]; then
    cp "$SCRIPT_DIR/okular-custom-signature.conf.example" "$CONFIG_PATH"
    echo "Created default config file at $CONFIG_PATH"
fi

echo "Closing any running Okular instances..."
killall okular 2>/dev/null || true

echo "Refreshing KDE plugin cache..."
kbuildsycoca6 --noincremental 2>/dev/null || true

echo "=== Installation Complete! ==="
echo "Both Okular GUI viewer and PDF signature engine are updated."
