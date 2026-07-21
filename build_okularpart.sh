#!/bin/bash
set -e
if [ ! -d "/tmp/okular-src" ]; then
    git clone --depth 1 https://invent.kde.org/graphics/okular.git /tmp/okular-src
fi

mkdir -p /tmp/okular-build
cd /tmp/okular-build

# Copy the modified files from the plugin repo to the okular source tree
cp /home/osamahh9/Projects/okular-custom-signature-plugin/src/pageviewannotator.cpp /tmp/okular-src/part/
cp /home/osamahh9/Projects/okular-custom-signature-plugin/src/signaturepartutils.cpp /tmp/okular-src/part/
cp /home/osamahh9/Projects/okular-custom-signature-plugin/src/selectcertificatedialog.ui /tmp/okular-src/part/

# Re-run cmake just in case and build okularpart
cmake /tmp/okular-src -DFORCE_NOT_REQUIRED_DEPENDENCIES=KF6DocTools
make -j$(nproc) okularpart

# Copy the built okularpart.so back to the plugin's bin folder
cp bin/kf6/parts/okularpart.so /home/osamahh9/Projects/okular-custom-signature-plugin/bin/
echo "okularpart.so successfully built and copied!"
