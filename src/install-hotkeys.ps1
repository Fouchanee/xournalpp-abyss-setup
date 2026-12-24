<#
.SYNOPSIS
    Installs, configures, starts, or uninstalls the AutoHotkey v2 bridge for Xournal++ Abyss Setup.
.DESCRIPTION
    Keeps xournalpp_abyss_hotkeys.ahk as a plain readable .ahk script (no unsigned .exe).
    Auto-detects AutoHotkey v2 or installs silently via winget (with manual fallback).
    Manages Windows Startup shortcut and warns if Xournal++ is elevated (UIPI).
    Author: Fouchane (https://github.com/fouchanee)
#>

param(
    [ValidateSet("AZERTY", "QWERTY", "")]
    [string]$Layout = "",

    [switch]$Uninstall
)

. (Join-Path $PSScriptRoot "common.ps1")

$appDir = Join-Path $env:LOCALAPPDATA "xournalpp-abyss"
$ahkDst = Join-Path $appDir "xournalpp_abyss_hotkeys.ahk"
$startupShortcut = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Startup\XournalppAbyssHotkeys.lnk"

function Find-AutoHotkeyV2 {
    $candidates = @(
        "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe",
        "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey32.exe",
        "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey.exe",
        "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe",
        "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey32.exe",
        "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey.exe"
    )

    foreach ($p in $candidates) {
        if ($p -and (Test-Path -LiteralPath $p -PathType Leaf)) {
            return $p
        }
    }

    foreach ($cmdName in @("AutoHotkey64.exe", "AutoHotkey32.exe", "AutoHotkey.exe")) {
        $cmd = Get-Command $cmdName -ErrorAction SilentlyContinue
        if ($cmd -and $cmd.Source -and (Test-Path -LiteralPath $cmd.Source)) {
            try {
                $ver = (Get-Item -LiteralPath $cmd.Source).VersionInfo.FileVersion
                if ($ver -match '^2\.') {
                    return $cmd.Source
                }
            } catch {}
        }
    }

    return $null
}

function Stop-AbyssAhkScript {
    try {
        $ahkProcs = Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%.exe'" -ErrorAction SilentlyContinue |
            Where-Object { $_.CommandLine -like "*xournalpp_abyss_hotkeys.ahk*" }
        foreach ($proc in $ahkProcs) {
            Stop-Process -Id $proc.ProcessId -Force -ErrorAction SilentlyContinue
        }
    } catch {}
}

if ($Uninstall) {
    Stop-AbyssAhkScript

    if (Test-Path -LiteralPath $startupShortcut) {
        Remove-Item -LiteralPath $startupShortcut -Force -ErrorAction SilentlyContinue
        Write-Log "Removed AutoHotkey Startup shortcut." -Level OK
    }

    if (Test-Path -LiteralPath $ahkDst) {
        Remove-Item -LiteralPath $ahkDst -Force -ErrorAction SilentlyContinue
        Write-Log "Removed $ahkDst" -Level OK
    }
    exit 0
}

$ahkSrc = Join-Path $PSScriptRoot "xournalpp_abyss_hotkeys.ahk"
if (-not (Test-Path -LiteralPath $ahkSrc)) {
    Write-Log "Missing AutoHotkey script at $ahkSrc" -Level ERROR
    exit 1
}

if ([string]::IsNullOrWhiteSpace($Layout)) {
    Write-Host ""
    Write-Host "  Select your keyboard layout for AutoHotkey v2 single-key shortcuts:" -ForegroundColor White
    Write-Host "    [1] AZERTY (A/Z/E/R & Q/S/D/F)" -ForegroundColor Cyan
    Write-Host "    [2] QWERTY (Q/W/E/R & A/S/D/F)" -ForegroundColor Cyan
    $lChoice = Read-Host "  Choice [1/2] (default 1)"
    $Layout = if ($lChoice -eq "2") { "QWERTY" } else { "AZERTY" }
}

$ahkExe = Find-AutoHotkeyV2
if (-not $ahkExe) {
    Write-Log "AutoHotkey v2 was not detected. Attempting silent install via winget..." -Level INFO
    $winget = Get-Command "winget" -ErrorAction SilentlyContinue
    if ($winget) {
        try {
            $proc = Start-Process -FilePath $winget.Source -ArgumentList @(
                "install", "--id", "AutoHotkey.AutoHotkey", "-e", "--silent",
                "--accept-package-agreements", "--accept-source-agreements"
            ) -Wait -NoNewWindow -PassThru
            if ($proc.ExitCode -eq 0) {
                $ahkExe = Find-AutoHotkeyV2
            }
        } catch {}
    }

    if (-not $ahkExe) {
        Write-Log "Could not install AutoHotkey v2 automatically." -Level WARN
        Write-Host "  Download AutoHotkey v2 manually from: https://www.autohotkey.com/" -ForegroundColor Cyan
        Write-Host "  Then re-run option [4] or double-click: $ahkDst" -ForegroundColor White
    } else {
        Write-Log "Installed AutoHotkey v2: $ahkExe" -Level OK
    }
} else {
    Write-Log "Found AutoHotkey v2: $ahkExe" -Level OK
}

if (-not (Test-Path -LiteralPath $appDir)) {
    New-Item -ItemType Directory -Path $appDir -Force | Out-Null
}

Stop-AbyssAhkScript

$ahkContent = Get-Content -LiteralPath $ahkSrc -Raw -Encoding UTF8
$ahkContent = $ahkContent -replace 'global Layout := "(AZERTY|QWERTY)"', "global Layout := `"$Layout`""
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($ahkDst, $ahkContent, $utf8NoBom)
Write-Log "Installed AutoHotkey v2 script ($Layout) to: $ahkDst" -Level OK

$startupChoice = Read-Host "  Add AutoHotkey v2 bridge to Windows Startup? [Y/n]"
if ($startupChoice -notmatch '^[Nn]') {
    try {
        $shell = New-Object -ComObject WScript.Shell
        $shortcut = $shell.CreateShortcut($startupShortcut)
        if ($ahkExe) {
            $shortcut.TargetPath = $ahkExe
            $shortcut.Arguments = "`"$ahkDst`""
        } else {
            $shortcut.TargetPath = $ahkDst
        }
        $shortcut.WorkingDirectory = $appDir
        $shortcut.Description = "ABYSS // Xournal++ AutoHotkey v2 Bridge"
        $shortcut.Save()
        Write-Log "Added Startup shortcut: $startupShortcut" -Level OK
    } catch {
        Write-Log "Could not create Startup shortcut: $($_.Exception.Message)" -Level WARN
    }
}

if ($ahkExe) {
    try {
        Start-Process -FilePath $ahkExe -ArgumentList "`"$ahkDst`"" -WorkingDirectory $appDir
        Write-Log "Launched AutoHotkey v2 bridge (press F9 in Xournal++ to toggle Typing Mode)." -Level OK
    } catch {
        Write-Log "Failed to launch AutoHotkey v2 bridge: $($_.Exception.Message)" -Level WARN
    }
}

# UIPI elevation check
$xppProc = Get-Process -Name "xournalpp" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($xppProc -and -not (Test-IsAdmin)) {
    Write-Log "Note: If Xournal++ is running as Administrator while AutoHotkey is not, Windows UIPI blocks hotkeys." -Level WARN
}

exit 0
