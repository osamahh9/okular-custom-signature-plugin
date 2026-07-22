#!/bin/bash
set -e

PLUGIN_DIR="/home/osamahh9/Projects/okular-custom-signature-plugin"
OKULAR_SRC="/tmp/okular-src"
OKULAR_BUILD="/tmp/okular-build"

# Always clone the EXACT installed version tag (26.04.3) — not master
# This ensures libokularGenerator_poppler.json matches what the installed binary expects
if [ ! -d "$OKULAR_SRC" ]; then
    echo "Cloning okular v26.04.3 (exact installed version)..."
    git clone --depth 1 --branch v26.04.3 https://invent.kde.org/graphics/okular.git "$OKULAR_SRC"
fi

# Sanity check: confirm the cloned source has the correct JSON key
if ! grep -q "okularHasInternalSettings" "$OKULAR_SRC/generators/poppler/libokularGenerator_poppler.json" 2>/dev/null; then
    echo "ERROR: $OKULAR_SRC is wrong/stale (missing X-KDE-okularHasInternalSettings in JSON)."
    echo "Removing stale source and re-cloning v26.04.3..."
    rm -rf "$OKULAR_SRC" "$OKULAR_BUILD"
    git clone --depth 1 --branch v26.04.3 https://invent.kde.org/graphics/okular.git "$OKULAR_SRC"
fi

mkdir -p "$OKULAR_BUILD"
cd "$OKULAR_BUILD"

# Copy our custom files into the correct version of the source tree
echo "Patching okular v26.04.3 source with custom signature plugin files..."

# part/ changes (Signature Style dropdown + canvas preview)
cp "$PLUGIN_DIR/src/pageviewannotator.cpp"   "$OKULAR_SRC/part/"
cp "$PLUGIN_DIR/src/signaturepartutils.cpp"  "$OKULAR_SRC/part/"
cp "$PLUGIN_DIR/src/selectcertificatedialog.ui" "$OKULAR_SRC/part/"

# generators/poppler/ changes (imagescaling renderer; generator_pdf.cpp is 100% upstream)
cp "$PLUGIN_DIR/src/generator_pdf.cpp"  "$OKULAR_SRC/generators/poppler/"
cp "$PLUGIN_DIR/src/generator_pdf.h"    "$OKULAR_SRC/generators/poppler/"
cp "$PLUGIN_DIR/src/annots.cpp"         "$OKULAR_SRC/generators/poppler/"
cp "$PLUGIN_DIR/src/formfields.cpp"     "$OKULAR_SRC/generators/poppler/"
cp "$PLUGIN_DIR/src/imagescaling.cpp"   "$OKULAR_SRC/generators/poppler/"
cp "$PLUGIN_DIR/src/imagescaling.h"     "$OKULAR_SRC/generators/poppler/"

# Build both plugins inside the proper source tree
cmake "$OKULAR_SRC" -DFORCE_NOT_REQUIRED_DEPENDENCIES=KF6DocTools
make -j$(nproc) okularGenerator_poppler okularpart

# Verify the critical JSON key is embedded in the compiled binary
echo "=== Verifying embedded metadata in okularGenerator_poppler.so ==="
BUILT_GEN=""
if [ -f "bin/okular_generators/okularGenerator_poppler.so" ]; then
    BUILT_GEN="bin/okular_generators/okularGenerator_poppler.so"
elif [ -f "bin/okularGenerator_poppler.so" ]; then
    BUILT_GEN="bin/okularGenerator_poppler.so"
fi

if [ -n "$BUILT_GEN" ]; then
    if strings "$BUILT_GEN" | grep -q "okularHasInternalSettings"; then
        echo "✅ X-KDE-okularHasInternalSettings: FOUND in binary (Configure Backends will appear)"
    else
        echo "❌ X-KDE-okularHasInternalSettings: MISSING from binary — rebuild will break Configure Backends!"
        exit 1
    fi
fi

# Copy binaries back to plugin's bin folder
cp "$BUILT_GEN" "$PLUGIN_DIR/bin/okularGenerator_poppler.so"
cp bin/kf6/parts/okularpart.so "$PLUGIN_DIR/bin/"
echo "okularGenerator_poppler.so and okularpart.so successfully built and copied!"
