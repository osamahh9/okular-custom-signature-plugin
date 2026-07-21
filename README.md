# Okular Custom Signature Suite (Qt6 / KF6) 🖋️

A complete plugin and UI extension suite for **KDE Okular 6** (Qt6 / KF6) that gives you full control over the visual presentation of PDF digital signatures — both while editing on the canvas and in the final saved PDF document.

By default, stock Okular forces a hardcoded gray background box with a solid border and text overlay on every signature, even when you provide a clean handwritten image. This suite removes all of that, giving you three precisely controlled signature modes.

---

## ✨ The Problem with Stock Okular

| Stock Okular (Default) |
|---|
| ![Stock Okular Default](docs/stock_default.jpg) |
| Gray background, solid black border, and text overlaid on top of your handwritten image. Not professional looking. |

---

## 🌟 The Three Signature Modes

### Mode 1: Image Only (`image_only`) — *Default*

| Result |
|---|
| ![Mode 1 - Image Only](docs/mode1_image_only.jpg) |
| Clean transparent background, zero border, zero text overlay. Your handwritten signature image appears as if physically signed — while remaining cryptographically secured. |

---

### Mode 2: Image + Text (`image_and_text`)

| Result |
|---|
| ![Mode 2 - Image and Text](docs/mode2_image_and_text.jpg) |
| Signature image occupies the top portion, with auto-fitting "Signed by" and "Date" text cleanly rendered below. No gray box, no border. |

---

### Mode 3: Upstream Standard (`standard`)

| Result |
|---|
| ![Mode 3 - Standard](docs/mode3_standard.jpg) |
| Executes the 100% untouched, upstream KDE Okular code path. Identical to stock behavior. Useful if you want the plugin installed but need factory behavior for a specific document. |

---

## ⚡ Quick Start

```bash
# 1. Clone the repo
git clone https://github.com/your-username/okular-custom-signature-plugin.git
cd okular-custom-signature-plugin

# 2. Build the PDF generator plugin
mkdir -p build && cd build && cmake .. && make -j$(nproc) && cd ..

# 3. Build the Okular GUI part
./build_okularpart.sh

# 4. Install both to your system
sudo ./install.sh
```

Then open Okular and sign a PDF — Mode 1 is active by default.

---

## ⚙️ Configuration

Edit `~/.config/okular-custom-signature.conf`:

```ini
[CustomSignature]
# Options: image_only | image_and_text | standard
Mode=image_only

# Used in Mode 2 for the "Signed by:" text (optional, falls back to certificate CN)
SignerName=Your Full Name Here
```

Changes take effect the next time you start a signing operation. No Okular restart needed.

---

## 🛠️ Build Dependencies

### Arch Linux / EndeavourOS / Manjaro:
```bash
sudo pacman -S cmake extra-cmake-modules qt6-base okular poppler-qt6 gcc git
```

### Fedora:
```bash
sudo dnf install cmake extra-cmake-modules qt6-qtbase-devel okular-devel poppler-qt6-devel gcc-c++ git
```

### Ubuntu 24.04+ / Debian:
```bash
sudo apt install cmake extra-cmake-modules qt6-base-dev okular-dev libpoppler-qt6-dev build-essential git
```

---

## 🔧 After a System Update

On rolling distributions (Arch, EndeavourOS, etc.), a system update that upgrades `poppler` or `qt6` will break the installed plugin with:

```
libpoppler.so.XXX: cannot open shared object file: No such file or directory
```

Fix it by rebuilding against the new libraries:

```bash
cd build && cmake .. && make -j$(nproc) && cd ..
./build_okularpart.sh
sudo ./install.sh
```

---

## 🏗️ Architecture & Code Map

For developers who want to refine or extend the plugin:

| File | Responsibility |
|---|---|
| `src/imagescaling.cpp` | `SignatureAppearanceBuilder` — deterministic rendering of the 3 modes into a `QImage`. |
| `src/generator_pdf.cpp` | `PDFGenerator::okularToPoppler()` — bridges Okular signature metadata into Poppler's `NewSignatureData` struct for PDF serialization. |
| `src/annots.cpp` | Low-level Okular→Poppler annotation conversion. Kept **100% upstream** — no custom branching. |
| `src/pageviewannotator.cpp` | Canvas rendering during GUI signature creation. Handles `Qt::transparent` overlays and font size initialization. |
| `src/signaturepartutils.cpp` | Signature dialog UI with the 3-mode combo selector. |
| `build_okularpart.sh` | Clones the Okular source tree into `/tmp/okular-src`, injects our modified files, builds `okularpart.so`, copies to `bin/`. |

### Why Two Build Steps?

- **`okularGenerator_poppler.so`** is built from our own `CMakeLists.txt` directly — it only patches the PDF generator.
- **`okularpart.so`** is the Okular GUI viewer itself. It cannot be built standalone; it requires the entire Okular source tree with our patched files injected into it. The `build_okularpart.sh` script handles this automatically.

### Key Design Decision: `annots.cpp` is Untouched

The architecture places all mode-branching logic in `generator_pdf.cpp` and `imagescaling.cpp`. `annots.cpp` is deliberately kept identical to upstream Okular. This means:
- Mode 3 (Standard) literally runs the stock code path — no approximation.
- Future Okular upstream merges into `annots.cpp` will not conflict with our changes.

### Poppler 26.07+ Compatibility Notes

Poppler 26.07 (`libpoppler.so.162`) introduced stricter null pointer checks inside `AnnotWidget::generateFieldAppearance()`. The key constraints are:
- `fontColor` **must not** be an invalid `QColor()` — use `Qt::black` even when text is a space `" "`.
- `fontSize` **must not** be `0` — use a fallback of `10.0`.
- Background/border colors **can** be `QColor()` (invalid) to signal "no color" to Poppler's PDF serializer.

---

## ✅ Tested On

| Distro | Okular | Poppler | KF6 | Status |
|---|---|---|---|---|
| EndeavourOS (Arch) | 24.12+ | 26.07.0 | 6.28.0 | ✅ Working |

---

## 🗑️ Uninstallation

To fully revert Okular to stock factory defaults:

```bash
sudo ./uninstall.sh
```

---

## 📄 License

Distributed under the GNU General Public License v2 (GPL-2.0-or-later) — same as Okular itself.
