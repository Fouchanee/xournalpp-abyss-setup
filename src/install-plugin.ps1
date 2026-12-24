<#
.SYNOPSIS
    Installs or removes the ColorShortcuts Lua plugin for Xournal++.
.DESCRIPTION
    Supports AZERTY and QWERTY layouts, plus optional <Alt> modifier for Text tool compatibility.
    Installs to %LOCALAPPDATA%\xournalpp\plugins\ColorShortcuts by default, with an
    Admin-elevated fallback to Program Files if requested.
    Author: Fouchane (https://github.com/fouchanee)
#>

param(
    [ValidateSet("AZERTY", "QWERTY", "")]
    [string]$Layout = "",

    [ValidateSet("Unshifted", "Alt", "")]
    [string]$Modifier = "",

    [switch]$Uninstall
)

. (Join-Path $PSScriptRoot "common.ps1")

$userPluginDir = Join-Path $env:LOCALAPPDATA "xournalpp\plugins\ColorShortcuts"
$xppInfo = Find-XournalppInstallation
$systemPluginDir = if ($xppInfo.Installed) {
    Join-Path $xppInfo.InstallDir "share\xournalpp\plugins\ColorShortcuts"
} else {
    "$env:ProgramFiles\Xournal++\share\xournalpp\plugins\ColorShortcuts"
}

if ($Uninstall) {
    $removed = $false
    if (Test-Path -LiteralPath $userPluginDir) {
        Remove-Item -LiteralPath $userPluginDir -Recurse -Force -ErrorAction SilentlyContinue
        Write-Log "Removed user plugin directory: $userPluginDir" -Level OK
        $removed = $true
    }
    if (Test-Path -LiteralPath $systemPluginDir) {
        try {
            Remove-Item -LiteralPath $systemPluginDir -Recurse -Force -ErrorAction Stop
            Write-Log "Removed system plugin directory: $systemPluginDir" -Level OK
            $removed = $true
        } catch {
            Write-Log "Could not remove $systemPluginDir without Admin privileges." -Level WARN
        }
    }
    if (-not $removed) {
        Write-Log "ColorShortcuts plugin was not found in user or system plugin folders." -Level INFO
    }
    exit 0
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$pluginSrcDir = Join-Path $repoRoot "plugins\ColorShortcuts"
$iniSrc = Join-Path $pluginSrcDir "plugin.ini"

if (-not (Test-Path -LiteralPath $iniSrc)) {
    Write-Log "Missing plugin.ini at $iniSrc" -Level ERROR
    exit 1
}

if ([string]::IsNullOrWhiteSpace($Layout)) {
    Write-Host ""
    Write-Host "  Select your keyboard layout:" -ForegroundColor White
    Write-Host "    [1] AZERTY (French: ², &, `", ', (, -, è, _)" -ForegroundColor Cyan
    Write-Host "    [2] QWERTY (US/Intl: 1 - 9)" -ForegroundColor Cyan
    $lChoice = Read-Host "  Choice [1/2] (default 1)"
    $Layout = if ($lChoice -eq "2") { "QWERTY" } else { "AZERTY" }
}

if ([string]::IsNullOrWhiteSpace($Modifier)) {
    Write-Host ""
    Write-Host "  Select shortcut key mode:" -ForegroundColor White
    Write-Host "    [1] Unshifted single keys (fastest for pen/handwriting; may trigger while typing in Text tool)" -ForegroundColor Cyan
    Write-Host "    [2] <Alt> + key (safe for Text tool typing)" -ForegroundColor Cyan
    $mChoice = Read-Host "  Choice [1/2] (default 1)"
    $Modifier = if ($mChoice -eq "2") { "Alt" } else { "Unshifted" }
}

$luaSrc = if ($Layout -eq "QWERTY") {
    Join-Path $pluginSrcDir "main.qwerty.lua"
} else {
    Join-Path $pluginSrcDir "main.azerty.lua"
}

if (-not (Test-Path -LiteralPath $luaSrc)) {
    Write-Log "Missing Lua script at $luaSrc" -Level ERROR
    exit 1
}

$luaContent = Get-Content -LiteralPath $luaSrc -Raw -Encoding UTF8
if ($Modifier -eq "Alt") {
    $luaContent = $luaContent -replace 'key\s*=\s*"([^"<][^"]*)"', 'key = "<Alt>$1"'
    $luaContent = $luaContent -replace '\["accelerator"\]\s*=\s*"([^"<][^"]*)"', '["accelerator"] = "<Alt>$1"'
    Write-Log "Configured <Alt> modifier for Text tool compatibility." -Level INFO
}

try {
    if (-not (Test-Path -LiteralPath $userPluginDir)) {
        New-Item -ItemType Directory -Path $userPluginDir -Force | Out-Null
    }
    Copy-Item -LiteralPath $iniSrc -Destination (Join-Path $userPluginDir "plugin.ini") -Force
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $userPluginDir "main.lua"), $luaContent, $utf8NoBom)

    Write-Log "Installed ColorShortcuts ($Layout, $Modifier) to: $userPluginDir" -Level OK
} catch {
    Write-Log "Failed to install plugin to ${userPluginDir}: $($_.Exception.Message)" -Level ERROR
    exit 1
}

# Offer Program Files fallback if needed
Write-Host ""
Write-Host "  Note: Most modern Xournal++ builds load plugins from %LOCALAPPDATA%." -ForegroundColor DarkGray
$sysChoice = Read-Host "  Also copy to Program Files (Admin) in case your version ignores user plugins? [y/N]"
if ($sysChoice -match '^[Yy]') {
    $tempPluginStage = Join-Path $env:TEMP "ColorShortcuts_stage"
    New-Item -ItemType Directory -Path $tempPluginStage -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $userPluginDir "plugin.ini") -Destination (Join-Path $tempPluginStage "plugin.ini") -Force
    Copy-Item -LiteralPath (Join-Path $userPluginDir "main.lua") -Destination (Join-Path $tempPluginStage "main.lua") -Force

    if (Test-IsAdmin) {
        New-Item -ItemType Directory -Path $systemPluginDir -Force | Out-Null
        Copy-Item -Path (Join-Path $tempPluginStage "*") -Destination $systemPluginDir -Force
        Write-Log "Copied ColorShortcuts to system plugins: $systemPluginDir" -Level OK
    } else {
        Write-Log "Requesting Administrator elevation to copy plugin to $systemPluginDir..." -Level INFO
        $cmd = "New-Item -ItemType Directory -Path '$systemPluginDir' -Force | Out-Null; Copy-Item -Path '$tempPluginStage\*' -Destination '$systemPluginDir' -Force"
        try {
            Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"$cmd`"" -Wait
            if (Test-Path -LiteralPath (Join-Path $systemPluginDir "main.lua")) {
                Write-Log "Copied ColorShortcuts to system plugins: $systemPluginDir" -Level OK
            } else {
                Write-Log "System plugin copy did not complete." -Level WARN
            }
        } catch {
            Write-Log "Elevation cancelled or failed: $($_.Exception.Message)" -Level WARN
        }
    }
    Remove-Item -LiteralPath $tempPluginStage -Recurse -Force -ErrorAction SilentlyContinue
}

exit 0
