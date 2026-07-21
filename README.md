# Okular Custom Signature Plugin 🖋️

A plugin for **KDE Okular** (Qt6 / KF6) that gives you full control over the visual appearance of encrypted digital PDF signatures.

By default, Okular forces a hardcoded text overlay (`Signed by: <Name>\nDate: <Date>`) over background images when digitally signing PDFs. This plugin fixes that by providing customizable signature modes, including **100% Clean Image-Only Handwritten Signatures**, custom font colors, font sizes, date formatting, and text positioning.

---

## ✨ Features

- **Clean Handwritten Mode (`image_only`)**: Removes text overlay completely when a background signature image is selected, leaving only your clean handwritten signature backed by cryptographic RSA security.
- **Custom Font Colors & Sizes**: Easily change the text color (HEX code) and font size of the signature text.
- **Customizable Date Format**: Change the date format (e.g. `yyyy-MM-dd hh:mm:ss`, `dd/MM/yyyy`).
- **Custom Text Template**: Support for placeholders `%NAME%`, `%DATE%`, `%REASON%`, and `%LOCATION%`.
- **Non-Destructive & Safe**: Installs to your user directory (`~/.local/lib/qt6/plugins/okular_generators/`) without modifying system files.

---

## 🛠️ Prerequisites & Build Dependencies

Make sure you have build tools and development libraries installed:

### **Arch Linux / EndeavourOS / Manjaro:**
```bash
sudo pacman -S cmake extra-cmake-modules qt6-base okular poppler-qt6 gcc
```

### **Fedora:**
```bash
sudo dnf install cmake extra-cmake-modules qt6-qtbase-devel okular-devel poppler-qt6-devel gcc-c++
```

### **Ubuntu 24.04+ / Debian:**
```bash
sudo apt install cmake extra-cmake-modules qt6-base-dev okular-dev libpoppler-qt6-dev build-essential
```

---

## 🚀 Quick Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/okular-custom-signature-plugin.git
   cd okular-custom-signature-plugin
   ```

2. **Run the installer script:**
   ```bash
   ./install.sh
   ```

3. **Restart Okular** to apply the custom plugin!

---

## ⚙️ Configuration Guide

The plugin is configured via `~/.config/okular-custom-signature.conf`.

### Example Configuration:
```ini
[Signature]
# Appearance Modes:
#   image_only        : Clean handwritten signature with NO text overlay (default)
#   image_and_subtext  : Handwritten image + custom text
#   text_only         : Standard text signing (no image)
Mode=image_only

# Font Options
FontColor=#000000
FontSize=9
DateFormat=yyyy-MM-dd hh:mm:ss

# Custom Text Template (optional)
# Placeholders: %NAME%, %DATE%, %REASON%, %LOCATION%
CustomText=
```

---

## 🗑️ Uninstallation

To revert Okular back to standard factory default behavior, simply run:

```bash
./uninstall.sh
```

---

## 📄 License

Distributed under the GNU General Public License v2 (GPL-2.0-or-later).
