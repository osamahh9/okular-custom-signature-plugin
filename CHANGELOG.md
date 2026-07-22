# Changelog

All notable changes to the Okular Custom Signature Suite project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-07-22

### Added
- **3 Signature Appearance Modes**:
  - `image_only`: Renders clean handwritten signature images with transparent background, removing the default gray box, border, and text overlays.
  - `image_and_text`: Renders signature image with formatted "Signed by" name and timestamp below.
  - `standard`: Native KDE Okular two-panel layout for standard certificate signatures.
- **UI Extension**: Added "Signature Style" selection dropdown directly inside Okular's digital signing dialog.
- **Canvas Preview Integration**: Real-time canvas annotation preview updated dynamically based on the selected signature mode.
- **Automated Build Tool (`build_okularpart.sh`)**:
  - Clones exact upstream Okular version tag matching installed distribution (`v26.04.3`).
  - Embeds binary-level Qt6/KF6 plugin metadata (`libokularGenerator_poppler.json`).
  - Includes automated pre-install metadata verification (`X-KDE-okularHasInternalSettings`).
- **Installer & Uninstaller**:
  - `install.sh`: Backs up original system binaries (`.orig`), installs custom `.so` plugins, cleans stale local user plugin overrides (`~/.local/lib/`), and refreshes KDE system cache (`kbuildsycoca6`).
  - `uninstall.sh`: Restores original system binaries cleanly.
- **Documentation**: Detailed `README.md` with real UI screenshots and quick-start guide.

### Fixed
- Fixed Okular Settings menu dropping **"Configure Backends..."** by ensuring complete KF6 plugin metadata embedding.
- Fixed plugin loading path collisions between system-level `/usr/lib/qt6/` and local user directories (`~/.local/lib/qt6/plugins/`).
- Preserved stock Okular backend initialization lifecycle and NSS Certificate Database validation.
