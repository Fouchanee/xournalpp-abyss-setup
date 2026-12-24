# Xournal++ Dracula Writing Setup

[![Platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011-0078D6?logo=windows)](https://github.com/fouchanee/xournalpp-dracula-setup)
[![Theme](https://img.shields.io/badge/theme-Dracula-bd93f9)](https://draculatheme.com/)
[![License: MIT](https://img.shields.io/badge/license-MIT-50fa7b.svg)](LICENSE)

A zero-bloat, resilient Windows setup toolkit that transforms **Xournal++** into a dark-mode **Dracula** handwriting and note-taking studio with instant color hotkeys and a zero-dependency mouse speed toggle.

---

## Features

| Component | What It Does | Highlights |
| :--- | :--- | :--- |
| **Multi-Tier Installer** | Installs or updates Xournal++ | Auto-detects existing installs, tries `winget`, falls back to GitHub Releases API (TLS 1.2), or opens manual download |
| **Safe XML Configurator** | Applies Dracula theme & writing defaults | Uses PowerShell `[xml]` DOM, creates `settings.xml.bak.<timestamp>`, sets `#282a36` canvas, dark UI, big pen cursor, hides `F11` sidebar |
| **ColorShortcuts Plugin** | 9-color Dracula palette shortcuts | Supports **AZERTY** & **QWERTY**, unshifted keys or `<Alt>` modifier for Text tool compatibility |
| **Mouse Speed Hotkeys** | `Ctrl+1` (slow) / `Ctrl+2` (normal) | Zero external dependencies; compiled locally via Windows `.NET csc.exe` with system tray menu & original speed backup |
| **Clean Uninstall** | Reverts everything safely | Restores `settings.xml` backup, removes plugin, stops & removes mouse helper, restores original Windows pointer speed |

---

## Quick Start

1. **Download or clone** this repository:
   ```powershell
   git clone https://github.com/fouchanee/xournalpp-dracula-setup.git
   cd xournalpp-dracula-setup
   ```
2. **Run `setup.bat`** (double-click or run from terminal) and choose **`[1] All-in-One Setup`**.

> **Note:** Administrator privileges are **not** required unless you opt to copy the plugin into `Program Files`.

### Windows 7 Legacy Edition

Need an **offline-friendly** setup for **Windows 7** (`cmd.exe` + `.NET 3.5 / 4.x`, no `winget` or PowerShell 5.1 required)? Grab the **`v1.0-win7-legacy`** pack from [Releases](https://github.com/fouchanee/xournalpp-dracula-setup/releases/tag/v1.0-win7-legacy) or see [`win7-legacy/README-WIN7.md`](win7-legacy/README-WIN7.md).

---

## Dracula Color Keymap

| Color | Hex | AZERTY Key (GTK Keysym) | QWERTY Key |
| :--- | :--- | :--- | :--- |
| **White** | `#f8f8f2` | `²` (`twosuperior`) | `1` |
| **Cyan** | `#8be9fd` | `&` (`ampersand`) | `2` |
| **Yellow** | `#f1fa8c` | `é` (`eacute`) | `3` |
| **Green** | `#50fa7b` | `"` (`quotedbl`) | `4` |
| **Orange** | `#ffb86c` | `'` (`apostrophe`) | `5` |
| **Pink** | `#ff79c6` | `(` (`parenleft`) | `6` |
| **Purple** | `#bd93f9` | `-` (`minus`) | `7` |
| **Red** | `#ff5555` | `è` (`egrave`) | `8` |
| **Comment** | `#6272a4` | `_` (`underscore`) | `9` |

*(If you select `<Alt>` mode during plugin installation, each shortcut becomes `<Alt> + key`.)*

---

## Repository Structure

```text
xournalpp-dracula-setup/
├── setup.bat                      # Interactive menu-driven launcher
├── src/
│   ├── common.ps1                 # Logging, OS/arch detection, Xournal++ & csc.exe discovery
│   ├── install-xournalpp.ps1      # Multi-tier installer (detect -> winget -> GitHub -> manual)
│   ├── configure-xournalpp.ps1    # Safe [xml] backup & Dracula settings.xml patcher
│   ├── install-plugin.ps1         # AZERTY/QWERTY ColorShortcuts installer
│   ├── MouseSpeedToggle.cs        # Zero-dependency Win32 hotkey & tray utility
│   ├── install-mouse-tool.ps1     # Local csc.exe compiler, Startup manager & uninstaller
│   └── diagnostics.ps1            # Environment & plugin status report
├── plugins/
│   └── ColorShortcuts/
│       ├── plugin.ini             # Plugin metadata
│       ├── main.azerty.lua        # AZERTY Dracula color shortcuts
│       └── main.qwerty.lua        # QWERTY Dracula color shortcuts
├── LICENSE                        # MIT License
└── README.md
```

---

## Troubleshooting & FAQ

- **Windows SmartScreen / Antivirus warning:**
  This repository ships **zero** pre-compiled `.exe` binaries. `MouseSpeedToggle.exe` is compiled locally on your machine from `src/MouseSpeedToggle.cs` using Microsoft's built-in `.NET Framework` compiler (`csc.exe`).
- **`winget` is missing or fails (older Windows 10 / LTSC):**
  The installer automatically falls back to the official Xournal++ GitHub Releases API over TLS 1.2, downloads the matching architecture installer, and runs `/S` silently.
- **Fullscreen (`F11`) still shows the sidebar:**
  Make sure Xournal++ was closed before running option `[3]`. Xournal++ overwrites `settings.xml` on exit, so patching while it is open will be lost when you close it.
- **Color shortcuts trigger while typing with the Text tool:**
  Re-run option `[4]` and choose **`[2] <Alt> + key`** mode so single keys still type normally inside text boxes.
- **Razer Synapse / Gaming Mouse users:**
  If you prefer hardware-level DPI switching instead of `Ctrl+1` / `Ctrl+2`, you can skip option `[5]` and bind a DPI Clutch or profile switch in Razer Synapse, or use `MouseSpeedToggle` alongside it—`MouseSpeedToggle` automatically preserves your original Windows pointer speed.

---

## Author

**Fouchane** — [https://github.com/fouchanee](https://github.com/fouchanee)

Licensed under the [MIT License](LICENSE).
