# ABYSS // Xournal++ Setup

[![Platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011-0078D6?logo=windows)](https://github.com/fouchanee/xournalpp-abyss-setup)
[![Theme](https://img.shields.io/badge/theme-Abyss%20%2F%20Classic%20Light-6ce5ff)](https://github.com/fouchanee/xournalpp-abyss-setup)
[![License: MIT](https://img.shields.io/badge/license-MIT-56f09f.svg)](LICENSE)

A zero-bloat, resilient Windows setup toolkit that transforms **Xournal++** into a distraction-free **Abyss** (or **Classic Light**) handwriting and note-taking studio with conflict-free `<Alt>` left-hand shortcuts, smart mouse bindings, and a zero-dependency mouse speed toggle.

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
| **Alt Color & Zen Plugin** | Conflict-free `<Alt>` left-hand shortcuts | **AZERTY** & **QWERTY** clusters + Pen/Text/Select/Shapes/Thickness shortcuts that never block typing in Text tool |
| **Mouse Speed Hotkeys** | `Ctrl+1` (slow) / `Ctrl+2` (normal) | Zero external dependencies; compiled locally via Windows `.NET csc.exe` with system tray menu & original speed backup |
| **Clean Uninstall** | Reverts everything safely | Restores `settings.xml` backup, removes plugin, stops & removes mouse helper, restores original Windows pointer speed |

---

## Theme Palettes & `<Alt>` Color Shortcuts

All color shortcuts use `<Alt>` so typing inside the Text tool is never interrupted.

### 1. **Abyss** (Default Dark — `#13141a` Plain Canvas)

| Color | Hex | AZERTY | QWERTY |
| :--- | :--- | :--- | :--- |
| **Chalk White** | `#e6edf3` | `Alt + A` | `Alt + Q` |
| **Electric Cyan** | `#6ce5ff` | `Alt + Z` | `Alt + W` |
| **Mint Green** | `#56f09f` | `Alt + E` | `Alt + E` |
| **Warm Gold** | `#ffd479` | `Alt + R` | `Alt + R` |
| **Soft Orange** | `#ff9f5a` | `Alt + Q` | `Alt + A` |
| **Coral Red** | `#ff6b6b` | `Alt + S` | `Alt + S` |
| **Soft Purple** | `#c49bff` | `Alt + D` | `Alt + D` |
| **Muted Gray** | `#6e7681` | `Alt + F` | `Alt + F` |

### 2. **Classic Light** (Standard White — `#ffffff` Plain Canvas)

| Color | Hex | AZERTY | QWERTY |
| :--- | :--- | :--- | :--- |
| **Ink Black** | `#111827` | `Alt + A` | `Alt + Q` |
| **Royal Blue** | `#1d4ed8` | `Alt + Z` | `Alt + W` |
| **Emerald Green** | `#059669` | `Alt + E` | `Alt + E` |
| **Amber Gold** | `#b45309` | `Alt + R` | `Alt + R` |
| **Burnt Orange** | `#ea580c` | `Alt + Q` | `Alt + A` |
| **Crimson Red** | `#dc2626` | `Alt + S` | `Alt + S` |
| **Deep Purple** | `#7c3aed` | `Alt + D` | `Alt + D` |
| **Slate Gray** | `#4b5563` | `Alt + F` | `Alt + F` |

### Zen / Toolbar-Free Shortcuts (AZERTY & QWERTY)

| Action | Shortcut | Action | Shortcut |
| :--- | :--- | :--- | :--- |
| **Pen Tool** | `Alt + C` | **Line (Ruler)** | `Alt + L` |
| **Text Tool** | `Alt + T` | **Rectangle** | `Alt + G` |
| **Select Rect** | `Alt + X` | **Ellipse** | `Alt + B` |
| **Shape Recognizer** | `Alt + H` | **Pen Fine / Medium / Thick** | `Alt + 1` / `2` / `3` |

---

## Mouse Bindings & Speed Toggle

- **Right Click:** `eraser` in `deleteStroke` mode (deletes an entire stroke in one click).
- **Middle Click (Wheel):** `laserPointerPen` (temporary fading pen) on Xournal++ **1.3.0+**, or `hand` tool on older versions.
- **`Ctrl + 1` / `Ctrl + 2`:** Global pointer speed toggle (`MouseSpeedToggle.exe`, compiled locally from C#) for switching between slow precision writing (`3`) and normal desktop speed.

---

## Windows 7 Legacy Edition

Need an **offline-friendly** setup for **Windows 7** (`cmd.exe` + `.NET 3.5 / 4.x`, no `winget` or PowerShell 5.1 required)? Grab the **`v1.0-win7-legacy`** pack from [Releases](https://github.com/fouchanee/xournalpp-abyss-setup/releases/tag/v1.0-win7-legacy) or see [`win7-legacy/README-WIN7.md`](win7-legacy/README-WIN7.md).

---

## Troubleshooting & FAQ

- **Windows SmartScreen / Antivirus warning:**
  This repository ships **zero** pre-compiled `.exe` binaries. `MouseSpeedToggle.exe` is compiled locally on your machine from `src/MouseSpeedToggle.cs` using Microsoft's built-in `.NET Framework` compiler (`csc.exe`).
- **`winget` is missing or fails (older Windows 10 / LTSC):**
  The installer automatically falls back to the official Xournal++ GitHub Releases API over TLS 1.2, downloads the matching architecture installer, and runs `/S` silently.
- **Fullscreen (`F11`) still shows the sidebar:**
  Make sure Xournal++ was closed before running option `[3]`. Xournal++ overwrites `settings.xml` on exit, so patching while it is open will be lost when you close it.
- **Razer Synapse / Gaming Mouse users:**
  If you prefer hardware-level DPI switching instead of `Ctrl+1` / `Ctrl+2`, you can skip option `[5]` and bind a DPI Clutch or profile switch in Razer Synapse.

---

## Author

**Fouchane** — [https://github.com/fouchanee](https://github.com/fouchanee)

Licensed under the [MIT License](LICENSE).
