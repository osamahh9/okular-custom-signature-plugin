# Okular Custom Signature Suite (Qt6 / KF6) 🖋️

A complete plugin and UI extension suite for **KDE Okular 6** (Qt6 / KF6) that gives you full architectural control over the visual presentation and serialization of PDF digital signatures (both during editing on canvas and in saved PDF documents).

By default, stock Okular forces a hardcoded text box (`Signed by: <Name>\nDate: <Date>`) with a gray background and solid border over any background signature image. This suite solves that problem by implementing clean transparent background image rendering, custom text layout options, and a deterministic 3-mode appearance engine while preserving 100% upstream code parity for stock mode.

---

## 🌟 Highlights & Features

- **Mode 1: Image Only (`image_only`)**:
  Renders a 100% clean, borderless, transparent signature image on canvas and saved PDFs. Eliminates background boxes, solid borders, and default text overlays.
- **Mode 2: Image and Text (`image_and_text`)**:
  Combines your handwritten signature image with clean, auto-fitting text layout (Signer Name + Timestamp) positioned underneath the image.
- **Mode 3: Upstream Factory Standard (`standard`)**:
  Executes the untouched, stock Okular & Poppler code path. Guarantees 100% parity with upstream KDE Okular behavior when desired.
- **Decoupled Architecture**:
  Centralized rendering pipeline using `SignatureAppearanceBuilder` in `imagescaling.cpp` with dependency injection.
- **Poppler 26.07+ Compatible**:
  Handles invalid color pointers (`QColor()`) and space character placeholders to prevent `generateFieldAppearance()` segfaults across KDE/Linux rolling updates.

---

## ⚙️ Configuration Guide

Configuration is controlled via `~/.config/okular-custom-signature.conf`.

### Example `okular-custom-signature.conf`:

```ini
[CustomSignature]
# Signature Appearance Modes:
#   image_only     : Clean transparent signature image with NO text overlay (Default)
#   image_and_text : Transparent signature image + formatted signer name & date below
#   standard       : Original untouched upstream Okular factory default
Mode=image_only

# Optional custom signer name for Mode 2 (defaults to certificate Common Name or System User)
SignerName=OSAMA SULAIMAN DAWOOD MOHAMMED
```

---

## 🛠️ Prerequisites & Dependencies

### **Arch Linux / EndeavourOS / Manjaro:**
```bash
sudo pacman -S cmake extra-cmake-modules qt6-base okular poppler-qt6 gcc git
```

### **Fedora:**
```bash
sudo dnf install cmake extra-cmake-modules qt6-qtbase-devel okular-devel poppler-qt6-devel gcc-c++ git
```

### **Ubuntu 24.04+ / Debian:**
```bash
sudo apt install cmake extra-cmake-modules qt6-base-dev okular-dev libpoppler-qt6-dev build-essential git
```

---

## 🚀 Build & Installation Guide

The suite consists of two components:
1. `okularGenerator_poppler.so` (PDF Poppler signature generator plugin)
2. `okularpart.so` (Okular GUI canvas viewer part)

### 1. Build `okularGenerator_poppler.so`:
```bash
mkdir -p build && cd build
cmake ..
make -j$(nproc)
cd ..
```

### 2. Build `okularpart.so`:
```bash
./build_okularpart.sh
```

### 3. Install Binaries to System:
```bash
sudo ./install.sh
```

---

## 🏗️ Architecture & Code Overview

For developers looking to refine or extend the plugin:

- **`src/imagescaling.cpp`**: Contains `SignatureAppearanceBuilder`. Responsible for deterministic rendering of custom signatures into `QImage` canvases.
- **`src/generator_pdf.cpp`**: Implements `PDFGenerator::okularToPoppler()` and `PDFGenerator::sign()`. Bridges Okular signature metadata into Poppler's `NewSignatureData` struct.
- **`src/pageviewannotator.cpp`**: Handles canvas rendering while creating and editing signature annotations in the Okular GUI.
- **`src/annots.cpp`**: Low-level conversion layer between Okular and Poppler annotations. Kept 100% upstream for `standard` mode parity.
- **`build_okularpart.sh`**: Helper script that clones Okular source headers into `/tmp/okular-src`, injects our modified `pageviewannotator.cpp` and `signaturepartutils.cpp`, builds `okularpart.so`, and copies it to `bin/`.

---

## 🔧 Troubleshooting System & Rolling Updates

If you perform a Linux system update (e.g. on Arch Linux / EndeavourOS) that upgrades `poppler` or `qt6`, Okular might throw a shared library mismatch error (`libpoppler.so.XXX: cannot open shared object file`):

To resolve after system updates, simply re-run:
```bash
cd build && cmake .. && make -j$(nproc) && cd ..
./build_okularpart.sh
sudo ./install.sh
```

---

## 🗑️ Uninstallation

To revert Okular completely back to stock factory defaults:

```bash
sudo ./uninstall.sh
```

---

## 📄 License

Distributed under the GNU General Public License v2 (GPL-2.0-or-later).
