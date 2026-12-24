# ABYSS // Xournal++ Setup — Windows 7 Legacy Edition

An **offline-friendly**, zero-dependency edition of [`xournalpp-abyss-setup`](https://github.com/fouchanee/xournalpp-abyss-setup) built specifically for **Windows 7** (`cmd.exe` + `.NET 3.5 / 4.x`).

> [!IMPORTANT]
> **Xournal++ Compatibility Note:** Modern official Xournal++ releases require Windows 10 or newer. On Windows 7, install a compatible older Xournal++ build first (e.g., Xournal++ 1.1.x), then run `setup-win7.bat`.

---

## Quick Start

### Option A: Simple Offline Install (Recommended for Stock Windows 7)
1. Download **`xournalpp-abyss-win7-legacy.zip`** from the [GitHub Releases](https://github.com/fouchanee/xournalpp-abyss-setup/releases) page.
2. Extract the zip file to any folder.
3. Double-click **`setup-win7.bat`** and choose **`[1] Install / Apply Abyss Setup`**.

### Option B: One-Command Quick Start (Requires PowerShell 3+ & TLS 1.2)
```powershell
powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest 'https://github.com/fouchanee/xournalpp-abyss-setup/releases/download/v1.0-win7-legacy/xournalpp-abyss-win7-legacy.zip' -OutFile '$env:TEMP\win7.zip'; Expand-Archive '$env:TEMP\win7.zip' '$env:USERPROFILE\Desktop\xpp-win7' -Force; Start-Process '$env:USERPROFILE\Desktop\xpp-win7\setup-win7.bat'"
```

---

## What It Configures

1. **Pre-Patched Abyss `settings.xml`** (backs up existing `settings.xml` to `settings.xml.bak`):
   - Canvas background: `#13141a` (`backgroundType=plain`, 6-digit `#RRGGBB` to prevent blue tinting)
   - Dark UI theme (`darkTheme="true"`, `themeVariant="forceDark"`)
   - `BIG_PEN` cursor icon with `highlightPosition="false"` (no yellow circle)
   - Fullscreen (`F11`) sidebar disabled (`showSidebar="false"`)
   - Right-click bound to `eraser` (`deleteStroke` mode)
   - Default pen color `#e6edf3` and `ColorShortcuts` auto-enabled
2. **ColorShortcuts Lua Plugin** (`%LOCALAPPDATA%\xournalpp\plugins\ColorShortcuts\` + optional Admin copy to `Program Files`):
   - Conflict-free `<Alt>` left-hand color cluster (**AZERTY** & **QWERTY**) + Zen tool/shape/thickness shortcuts
3. **Mouse Speed Hotkeys (`Ctrl+1` / `Ctrl+2`)**:
   - Compiled locally from `MouseSpeedToggle.win7.cs` (`.NET 3.5 / C# 3.0`) using Windows' built-in `csc.exe`
   - `Ctrl + 1`: Slow writing speed (`3`)
   - `Ctrl + 2`: Normal speed (preserves your original Windows pointer speed)
   - Optional Windows Startup shortcut + system tray menu

---

## Abyss Color Keymap (`<Alt>` + Left-Hand Cluster)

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

---

## Author

**Fouchane** — [https://github.com/fouchanee](https://github.com/fouchanee)
