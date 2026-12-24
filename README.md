# ABYSS // Xournal++ Setup

[![Platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011-0078D6?logo=windows)](https://github.com/fouchanee/xournalpp-abyss-setup)
[![Theme](https://img.shields.io/badge/theme-Abyss%20%2F%20Classic%20Light-6ce5ff)](https://github.com/fouchanee/xournalpp-abyss-setup)
[![AutoHotkey](https://img.shields.io/badge/hotkeys-AutoHotkey%20v2-56f09f)](https://www.autohotkey.com/)
[![License: MIT](https://img.shields.io/badge/license-MIT-c49bff.svg)](LICENSE)

A zero-bloat, resilient Windows setup toolkit that transforms **Xournal++** into a distraction-free **Abyss** (or **Classic Light**) handwriting and note-taking studio with a window-scoped **AutoHotkey v2** shortcut bridge, smart mouse bindings, and a zero-dependency mouse speed toggle.

---

## Installation

### One-Line Quick Start (Windows 10 / 11)

Run directly in **PowerShell** (no manual download or `git clone` required):

```powershell
irm https://raw.githubusercontent.com/fouchanee/xournalpp-abyss-setup/main/bootstrap.ps1 | iex
```

Or from **CMD**:

```bat
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/fouchanee/xournalpp-abyss-setup/main/bootstrap.ps1 | iex"
```

> **Note:** The one-line bootstrapper requires **Windows 10 / 11** (PowerShell 5.1+). For **Windows 7**, use the offline [`win7-legacy`](win7-legacy/README-WIN7.md) release zip.

### Manual Download / Clone

```powershell
git clone https://github.com/fouchanee/xournalpp-abyss-setup.git
cd xournalpp-abyss-setup
.\setup.bat
```

> Administrator privileges are **not** required unless you opt to copy the plugin into `Program Files`.

---

## Features

| Component | What It Does | Highlights |
| :--- | :--- | :--- |
| **Multi-Tier Installer** | Installs or updates Xournal++ | Auto-detects existing installs, tries `winget`, falls back to GitHub Releases API (TLS 1.2), or opens manual download |
| **Two Theme Profiles** | **Abyss** (dark `#13141a`) & **Classic Light** (`#ffffff`) | Uses PowerShell `[xml]` DOM, creates `settings.xml.bak.<timestamp>`, disables `highlightPosition` yellow circle, hides `F11` sidebar |
| **Upgraded Mouse Bindings** | Right-click & Middle-click actions | **Right Click** → `eraser` (`deleteStroke`); **Middle Click** → `laserPointerPen` on Xournal++ 1.3.0+ (safe `hand` fallback on older builds) |
| **AutoHotkey v2 Bridge** | Conflict-free single-key shortcuts | Maps single keys (only inside Xournal++) to hidden `<Primary><Shift><Alt>` Lua chords; **`F9` toggles Typing Mode** |
| **Mouse Speed Hotkeys** | `Ctrl+1` (slow) / `Ctrl+2` (normal) | Zero external dependencies; compiled locally via Windows `.NET csc.exe` with system tray menu & original speed backup |
| **Clean Uninstall** | Reverts everything safely | Restores `settings.xml` backup, removes plugin & AHK bridge, stops & removes mouse helper, restores original Windows pointer speed |

---

## Theme Profiles & Color Palettes

### 1. **Abyss** (Default Dark — `#13141a` Plain Canvas)
Deep charcoal canvas (`#13141a`), `darkTheme = true`, `BIG_PEN` cursor, `highlightPosition = false` (no yellow circle), `F11` sidebar hidden.

| # | Color Name | Hex | AZERTY Key | QWERTY Key |
| :-: | :--- | :--- | :---: | :---: |
| 1 | **Chalk White** | `#e6edf3` | `A` | `Q` |
| 2 | **Electric Cyan** | `#6ce5ff` | `Z` | `W` |
| 3 | **Mint Green** | `#56f09f` | `E` | `E` |
| 4 | **Warm Gold** | `#ffd479` | `R` | `R` |
| 5 | **Soft Orange** | `#ff9f5a` | `Q` | `A` |
| 6 | **Coral Red** | `#ff6b6b` | `S` | `S` |
| 7 | **Soft Purple** | `#c49bff` | `D` | `D` |
| 8 | **Muted Gray** | `#6e7681` | `F` | `F` |

### 2. **Classic Light** (Standard White — `#ffffff` Plain Canvas)
Crisp white paper (`#ffffff`), `darkTheme = false`, `BIG_PEN` cursor, `highlightPosition = false`, `F11` sidebar hidden.

| # | Color Name | Hex | AZERTY Key | QWERTY Key |
| :-: | :--- | :--- | :---: | :---: |
| 1 | **Ink Black** | `#111827` | `A` | `Q` |
| 2 | **Royal Blue** | `#1d4ed8` | `Z` | `W` |
| 3 | **Emerald Green** | `#059669` | `E` | `E` |
| 4 | **Amber Gold** | `#b45309` | `R` | `R` |
| 5 | **Burnt Orange** | `#ea580c` | `Q` | `A` |
| 6 | **Crimson Red** | `#dc2626` | `S` | `S` |
| 7 | **Deep Purple** | `#7c3aed` | `D` | `D` |
| 8 | **Slate Gray** | `#4b5563` | `F` | `F` |

---

## AutoHotkey v2 Workflow & Zen Shortcuts

Instead of `<Alt>` shortcuts (which can trigger Windows/GTK menu bars), **ColorShortcuts** binds to hidden internal chords (`<Primary><Shift><Alt>...`) and **`xournalpp_abyss_hotkeys.ahk`** translates single keys **only when Xournal++ is active and Typing Mode is OFF**:

- **`F9`:** Toggle **Typing Mode ON / OFF** (shows a 1-second tooltip).
- **Pressing `T` (Text Tool):** Automatically switches to the Text tool **and** enables Typing Mode so you can type immediately. Press `F9` when done to resume pen shortcuts.

| Action | Key | Action | Key |
| :--- | :---: | :--- | :---: |
| **Pen Tool** | `C` | **Line (Ruler)** | `L` |
| **Text Tool** *(auto-pauses shortcuts)* | `T` | **Rectangle** | `G` |
| **Select Rect** | `X` | **Ellipse** | `B` |
| **Shape Recognizer** | `H` | **Pen Fine / Medium / Thick** | `1` / `2` / `3` |

*(Reserved keys never touched by AHK: `Ctrl+1` / `Ctrl+2` for Mouse Speed Toggle, `F11` / `F12` for Xournal++.)*

---

## Mouse Bindings & Speed Toggle

- **Right Click:** `eraser` in `deleteStroke` mode (deletes an entire stroke in one click).
- **Middle Click (Wheel):** `laserPointerPen` (temporary fading pen) on Xournal++ **1.3.0+**, or `hand` tool on older versions.
- **`Ctrl + 1` / `Ctrl + 2`:** Global pointer speed toggle (`MouseSpeedToggle.exe`, compiled locally from C#) for switching between slow precision writing (`3`) and normal desktop speed.

---

## Windows 7 Legacy Edition

Need an **offline-friendly** setup for **Windows 7** (`cmd.exe` + `.NET 3.5 / 4.x`, no `winget` or PowerShell 5.1 required)? Grab the **`v1.0-win7-legacy`** pack from [Releases](https://github.com/fouchanee/xournalpp-abyss-setup/releases/tag/v1.0-win7-legacy) or see [`win7-legacy/README-WIN7.md`](win7-legacy/README-WIN7.md).

---

## Known Conflicts & Troubleshooting

- **Blue page background bug (fixed):**
  Earlier setups wrote 8-digit `#RRGGBBAA` inside `pageTemplate`, which Xournal++'s parser misinterpreted with shifted color channels (causing blue tinting). `configure-xournalpp.ps1` now writes exact 6-digit `#RRGGBB` (`#13141a` / `#ffffff`) with `backgroundType=plain` and matching `backgroundColor` ARGB integer.
- **Hotkeys don't respond in Xournal++ (UIPI / Admin mismatch):**
  If you run Xournal++ **as Administrator** while AutoHotkey v2 is running as a standard user, Windows UIPI blocks synthetic keystrokes. Run both as a standard user (recommended) or both elevated.
- **Text tool typing:**
  Press **`F9`** at any time to pause/resume single-key shortcuts. Pressing `T` also enables Typing Mode automatically.
- **AutoHotkey v2 installation:**
  If `winget` is unavailable on your system, install AutoHotkey v2 from [autohotkey.com](https://www.autohotkey.com/) and re-run option `[4]` in `setup.bat`. `xournalpp_abyss_hotkeys.ahk` is shipped as a plain readable `.ahk` file (never an unsigned `.exe`) to avoid SmartScreen/AV false positives.
- **Fullscreen (`F11`) still shows the sidebar:**
  Ensure Xournal++ is closed before running option `[3]`. Xournal++ overwrites `settings.xml` on exit.

---

## Author

**Fouchane** — [https://github.com/fouchanee](https://github.com/fouchanee)

Licensed under the [MIT License](LICENSE).
