<#
.SYNOPSIS
    Installs or removes the ColorShortcuts Lua plugin for Xournal++ (Abyss & Classic Light).
.DESCRIPTION
    Installs main.lua with Alt-free internal chords (<Primary><Shift>...) paired with
    the AutoHotkey v2 bridge. Defaults to %LOCALAPPDATA%\xournalpp\plugins\ColorShortcuts
    only on Xournal++ 1.3.x+ (removing any duplicate in Program Files to avoid double loading).
    Author: Fouchane (https://github.com/fouchanee)
#>

param(
    [ValidateSet("Abyss", "Light", "")]
    [string]$Theme = "",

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

$isModern13Plus = $false
if ($xppInfo.Installed -and $xppInfo.Version) {
    try {
        $parsedVer = [version](($xppInfo.Version -split '[-+ ]')[0])
        if ($parsedVer -ge [version]"1.3.0") {
            $isModern13Plus = $true
        }
    } catch {}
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
$luaSrc = Join-Path $pluginSrcDir "main.lua"

if (-not (Test-Path -LiteralPath $iniSrc) -or -not (Test-Path -LiteralPath $luaSrc)) {
    Write-Log "Missing plugin.ini or main.lua in $pluginSrcDir" -Level ERROR
    exit 1
}

if ([string]::IsNullOrWhiteSpace($Theme)) {
    Write-Host ""
    Write-Host "  Select palette theme to match your canvas:" -ForegroundColor White
    Write-Host "    [1] Abyss (8 high-contrast colors for #13141a dark canvas)" -ForegroundColor Cyan
    Write-Host "    [2] Classic Light (8 high-contrast inks for #ffffff white paper)" -ForegroundColor Cyan
    $tChoice = Read-Host "  Choice [1/2] (default 1)"
    $Theme = if ($tChoice -eq "2") { "Light" } else { "Abyss" }
}

$luaContent = Get-Content -LiteralPath $luaSrc -Raw -Encoding UTF8
if ($Theme -eq "Light") {
    $luaContent = $luaContent -replace 'local activeTheme = "abyss"', 'local activeTheme = "light"'
} else {
    $luaContent = $luaContent -replace 'local activeTheme = "light"', 'local activeTheme = "abyss"'
}

try {
    if (-not (Test-Path -LiteralPath $userPluginDir)) {
        New-Item -ItemType Directory -Path $userPluginDir -Force | Out-Null
    }
    Copy-Item -LiteralPath $iniSrc -Destination (Join-Path $userPluginDir "plugin.ini") -Force
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $userPluginDir "main.lua"), $luaContent, $utf8NoBom)

    Write-Log "Installed ColorShortcuts ($Theme palette, Alt-free chords) to: $userPluginDir" -Level OK
} catch {
    Write-Log "Failed to install plugin to ${userPluginDir}: $($_.Exception.Message)" -Level ERROR
    exit 1
}

# Remove any old duplicate in system plugins on Xournal++ 1.3.x+ to prevent double loading
if ($isModern13Plus -and (Test-Path -LiteralPath $systemPluginDir)) {
    Write-Log "Detected duplicate ColorShortcuts in $systemPluginDir (Xournal++ 1.3+ loads both)." -Level WARN
    try {
        Remove-Item -LiteralPath $systemPluginDir -Recurse -Force -ErrorAction Stop
        Write-Log "Removed duplicate system plugin directory: $systemPluginDir" -Level OK
    } catch {
        Write-Log "Could not remove duplicate $systemPluginDir without Admin. Requesting elevation..." -Level INFO
        try {
            Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"Remove-Item -LiteralPath '$systemPluginDir' -Recurse -Force`"" -Wait
            if (-not (Test-Path -LiteralPath $systemPluginDir)) {
                Write-Log "Removed duplicate system plugin directory." -Level OK
            }
        } catch {
            Write-Log "Please manually delete $systemPluginDir to avoid duplicate plugin loading." -Level WARN
        }
    }
} elseif (-not $isModern13Plus) {
    Write-Host ""
    Write-Host "  Note: Older Xournal++ builds may ignore %LOCALAPPDATA% plugins." -ForegroundColor DarkGray
    $sysChoice = Read-Host "  Also copy to Program Files (Admin) if your version ignores user plugins? [y/N]"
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
                }
            } catch {
                Write-Log "Elevation cancelled or failed: $($_.Exception.Message)" -Level WARN
            }
        }
        Remove-Item -LiteralPath $tempPluginStage -Recurse -Force -ErrorAction SilentlyContinue
    }
}

exit 0
