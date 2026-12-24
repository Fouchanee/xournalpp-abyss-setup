<#
.SYNOPSIS
    Prints diagnostics and troubleshooting info for xournalpp-abyss-setup.
.DESCRIPTION
    Reports Windows version, architecture, PowerShell version, Admin status,
    Xournal++ path/version, winget status, .NET csc.exe path, AutoHotkey v2 status,
    plugin status, and MouseSpeedToggle status.
    Author: Fouchane (https://github.com/fouchanee)
#>

. (Join-Path $PSScriptRoot "common.ps1")

$envInfo = Get-EnvironmentInfo
$xpp = Find-XournalppInstallation
$winget = Get-Command "winget" -ErrorAction SilentlyContinue
$csc = Find-CscPath

$userPluginIni = Join-Path $env:LOCALAPPDATA "xournalpp\plugins\ColorShortcuts\plugin.ini"
$userPluginLua = Join-Path $env:LOCALAPPDATA "xournalpp\plugins\ColorShortcuts\main.lua"
$settingsPath = Join-Path $env:LOCALAPPDATA "xournalpp\settings.xml"
$mouseExe = Join-Path $env:LOCALAPPDATA "xournalpp-abyss\MouseSpeedToggle.exe"
$mouseRunning = Get-Process -Name "MouseSpeedToggle" -ErrorAction SilentlyContinue
$ahkScript = Join-Path $env:LOCALAPPDATA "xournalpp-abyss\xournalpp_abyss_hotkeys.ahk"

$ahkExe = @(
    "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe",
    "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey32.exe",
    "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe"
) | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1

Write-Host ""
Write-Host "  ================ ABYSS // Diagnostics ================" -ForegroundColor Cyan
Write-Host ("  {0,-24} : {1}" -f "Windows Version", $envInfo.WindowsVersion)
Write-Host ("  {0,-24} : {1}" -f "Architecture", $envInfo.Architecture)
Write-Host ("  {0,-24} : {1}" -f "PowerShell Version", $envInfo.PowerShellVersion)
Write-Host ("  {0,-24} : {1}" -f "Running as Admin", $envInfo.IsAdmin)
Write-Host ("  {0,-24} : {1}" -f "Xournal++ Installed", $xpp.Installed)
if ($xpp.Installed) {
    Write-Host ("  {0,-24} : {1}" -f "Xournal++ Path", $xpp.ExePath)
    if ($xpp.Version) {
        Write-Host ("  {0,-24} : {1}" -f "Xournal++ Version", $xpp.Version)
    }
}
Write-Host ("  {0,-24} : {1}" -f "winget Status", $(if ($winget) { "Available ($($winget.Source))" } else { "Not found" }))
Write-Host ("  {0,-24} : {1}" -f ".NET csc.exe Path", $(if ($csc) { $csc } else { "Not found" }))
Write-Host ("  {0,-24} : {1}" -f "AutoHotkey v2", $(if ($ahkExe) { $ahkExe } else { "Not found" }))
Write-Host ("  {0,-24} : {1}" -f "AHK Bridge Script", (Test-Path -LiteralPath $ahkScript))
Write-Host ("  {0,-24} : {1}" -f "settings.xml Exists", (Test-Path -LiteralPath $settingsPath))
Write-Host ("  {0,-24} : {1}" -f "ColorShortcuts Plugin", ((Test-Path -LiteralPath $userPluginIni) -and (Test-Path -LiteralPath $userPluginLua)))
Write-Host ("  {0,-24} : {1}" -f "MouseSpeedToggle.exe", (Test-Path -LiteralPath $mouseExe))
Write-Host ("  {0,-24} : {1}" -f "MouseSpeedToggle Active", [bool]$mouseRunning)
Write-Host ("  {0,-24} : {1}" -f "Log File", $script:LogFile)
Write-Host "  ========================================================" -ForegroundColor Cyan
Write-Host ""
