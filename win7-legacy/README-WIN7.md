# Xournal++ Dracula Setup — Windows 7 Legacy Edition

An **offline-friendly**, zero-dependency edition of [`xournalpp-dracula-setup`](https://github.com/fouchanee/xournalpp-dracula-setup) built specifically for **Windows 7** (`cmd.exe` + `.NET 3.5 / 4.x`).

> [!IMPORTANT]
> **Xournal++ Compatibility Note:** Modern official Xournal++ releases require Windows 10 or newer. On Windows 7, install a compatible older Xournal++ build first (e.g., Xournal++ 1.1.x), then run `setup-win7.bat`.

---

## Quick Start

### Option A: Simple Offline Install (Recommended for Stock Windows 7)
1. Download **`xournalpp-dracula-win7-legacy.zip`** from the [GitHub Releases](https://github.com/fouchanee/xournalpp-dracula-setup/releases) page.
2. Extract the zip file to any folder.
3. Double-click **`setup-win7.bat`** and choose **`[1] Install / Apply Dracula Setup`**.

### Option B: One-Command Quick Start (Requires PowerShell 3+ & TLS 1.2)
```powershell
powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest 'https://github.com/fouchanee/xournalpp-dracula-setup/releases/download/v1.0-win7-legacy/xournalpp-dracula-win7-legacy.zip' -OutFile '$env:TEMP\win7.zip'; Expand-Archive '$env:TEMP\win7.zip' '$env:USERPROFILE\Desktop\xpp-win7' -Force; Start-Process '$env:USERPROFILE\Desktop\xpp-win7\setup-win7.bat'"
```

---

## What It Configures

1. **Pre-Patched Dracula `settings.xml`** (backs up existing `settings.xml` to `settings.xml.bak`):
   - Canvas background: `#282a36ff` (Dracula dark slate)
   - Dark UI theme (`darkTheme="true"`)
   - `BIG_PEN` cursor icon + cursor position highlight
   - Fullscreen (`F11`) sidebar disabled (`showSidebar="false"`)
   - Default pen color `#f8f8f2ff` and `ColorShortcuts` auto-enabled
2. **ColorShortcuts Lua Plugin** (`%LOCALAPPDATA%\xournalpp\plugins\ColorShortcuts\` + optional Admin copy to `Program Files`):
   - **AZERTY** (`²`, `&`, `é`, `"`, `'`, `(`, `-`, `è`, `_`)
   - **QWERTY** (`1`–`9` or `<Alt>1`–`<Alt>9` for Text tool compatibility)
3. **Mouse Speed Hotkeys (`Ctrl+1` / `Ctrl+2`)**:
   - Compiled locally from `MouseSpeedToggle.win7.cs` (`.NET 3.5 / C# 3.0`) using Windows' built-in `csc.exe`
   - `Ctrl + 1`: Slow writing speed (`3`)
   - `Ctrl + 2`: Normal speed (preserves your original Windows pointer speed)
   - Optional Windows Startup shortcut + system tray menu

---

## Dracula Color Keymap

| Color | Hex | AZERTY Key | QWERTY Key |
| :--- | :--- | :--- | :--- |
| **White** | `#f8f8f2` | `²` (`twosuperior`) | `1` / `<Alt>1` |
| **Cyan** | `#8be9fd` | `&` (`ampersand`) | `2` / `<Alt>2` |
| **Yellow** | `#f1fa8c` | `é` (`eacute`) | `3` / `<Alt>3` |
| **Green** | `#50fa7b` | `"` (`quotedbl`) | `4` / `<Alt>4` |
| **Orange** | `#ffb86c` | `'` (`apostrophe`) | `5` / `<Alt>5` |
| **Pink** | `#ff79c6` | `(` (`parenleft`) | `6` / `<Alt>6` |
| **Purple** | `#bd93f9` | `-` (`minus`) | `7` / `<Alt>7` |
| **Red** | `#ff5555` | `è` (`egrave`) | `8` / `<Alt>8` |
| **Comment** | `#6272a4` | `_` (`underscore`) | `9` / `<Alt>9` |

---

## Author

**Fouchane** — [https://github.com/fouchanee](https://github.com/fouchanee)
