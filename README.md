# Okular Custom Signature Suite (Qt6 / KF6) 🖋️

A complete plugin and UI extension suite for **KDE Okular 6** (Qt6 / KF6) that gives you full control over the visual presentation of PDF digital signatures — both while editing on the canvas and in the final saved PDF document.

By default, stock Okular forces a hardcoded gray background box with a solid border and text overlay on every signature, even when you provide a clean handwritten image. This suite removes all of that, giving you three precisely controlled signature modes — selectable directly from the signing dialog.

---

## 🔄 Before & After

The suite adds a **Signature Style** dropdown directly to Okular's signing dialog:

| Before (Stock Okular) | After (This Plugin) |
|---|---|
| ![Before](docs/before.png) | ![After](docs/after.png) |
| No style control. Single fixed appearance. | Choose between 3 signature styles before signing. |

---

## 🌟 The Three Signature Modes

### ❌ Stock Okular (No Plugin)

![Stock](docs/stock.png)

Gray background, solid black border, and certificate name text overlaid on top of your handwritten image. The signature box is cluttered and reveals certificate metadata visually.

---

### ✅ Mode 1: Image Only (`image_only`) — *Default*

![Mode 1](docs/mode_1.png)

Clean transparent background, zero border, zero text overlay. Your handwritten signature appears as if physically hand-signed on the page — while remaining fully cryptographically secured.

---

### ✅ Mode 2: Image + Text (`image_and_text`)

![Mode 2](docs/mode_2.png)

Signature image in the upper portion, with auto-fitting "Signed by" name and "Date" text rendered cleanly below. No gray box, no border.

---

### ⚙️ Mode 3: Upstream Factory Standard (`standard`)

![Mode 3](docs/mode_3.png)

Executes the 100% untouched, upstream KDE Okular code path. Identical to stock behavior. Useful when you need guaranteed parity with the upstream Okular implementation.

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

Then open Okular, sign a PDF, and choose your style from the **Signature Style** dropdown. Mode 1 is active by default.

---

## ⚙️ Configuration

The active mode is also controllable via `~/.config/okular-custom-signature.conf`:

```ini
[CustomSignature]
# Options: image_only | image_and_text | standard
Mode=image_only

# Used in Mode 2 for the "Signed by:" text
# (optional — falls back to the certificate Common Name)
SignerName=Your Full Name Here
```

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
| `src/imagescaling.cpp` | `SignatureAppearanceBuilder` — deterministic rendering of all 3 modes into a `QImage`. |
| `src/generator_pdf.cpp` | `PDFGenerator::okularToPoppler()` — bridges Okular signature metadata into Poppler's `NewSignatureData` struct for PDF serialization. |
| `src/annots.cpp` | Low-level Okular→Poppler annotation conversion. Kept **100% upstream** — no custom branching. |
| `src/pageviewannotator.cpp` | Canvas rendering during GUI signature creation. Handles `Qt::transparent` overlays and font size initialization. |
| `src/signaturepartutils.cpp` | Signature dialog UI — adds the **Signature Style** combo box with the 3 mode options. |
| `build_okularpart.sh` | Clones the Okular source tree into `/tmp/okular-src`, injects our modified files, builds `okularpart.so`, copies to `bin/`. |

### Why Two Build Steps?

- **`okularGenerator_poppler.so`** is built from our own `CMakeLists.txt` — it patches the PDF generator and rendering engine.
- **`okularpart.so`** is the Okular GUI viewer itself. It cannot be built standalone; it requires the full Okular source tree with our patched files injected. The `build_okularpart.sh` script handles this automatically.

### Key Design Decision: `annots.cpp` is Untouched

All mode-branching logic lives in `generator_pdf.cpp` and `imagescaling.cpp`. `annots.cpp` is kept identical to upstream Okular. This means:
- Mode 3 (Standard) literally runs the stock code path — no approximation.
- Future Okular upstream merges into `annots.cpp` will not conflict.

### Poppler 26.07+ Compatibility Notes

Poppler 26.07 (`libpoppler.so.162`) introduced stricter null pointer checks inside `AnnotWidget::generateFieldAppearance()`. Key constraints for contributors:
- `fontColor` **must not** be an invalid `QColor()` — always use a valid color (e.g. `Qt::black`) even when rendering a space character.
- `fontSize` **must not** be `0` — use a fallback minimum of `10.0`.
- Background/border colors **can** safely be `QColor()` (invalid/null) to tell Poppler's PDF serializer to omit those color entries.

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
