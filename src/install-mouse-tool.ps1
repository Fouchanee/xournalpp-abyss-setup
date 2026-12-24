<#
.SYNOPSIS
    Compiles, configures, starts, and uninstalls MouseSpeedToggle.exe.
.DESCRIPTION
    Uses built-in .NET Framework csc.exe (zero external dependencies).
    Falls back to a one-shot PowerShell speed setter if csc.exe is missing.
    Author: Fouchane (https://github.com/fouchanee)
#>

param(
    [int]$SlowSpeed = 3,
    [int]$NormalSpeed = 0,
    [switch]$Uninstall
)

. (Join-Path $PSScriptRoot "common.ps1")

$appDir = Join-Path $env:LOCALAPPDATA "xournalpp-abyss"
$exePath = Join-Path $appDir "MouseSpeedToggle.exe"
$iniPath = Join-Path $appDir "mouse_speed.ini"
$startupShortcut = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Startup\XournalppMouseSpeed.lnk"

$mouseApiType = @"
using System;
using System.Runtime.InteropServices;
public static class XppMouseSpeedHelper {
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, ref int pvParam, uint fWinIni);
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, IntPtr pvParam, uint fWinIni);
}
"@

if (-not ([System.Management.Automation.PSTypeName]'XppMouseSpeedHelper').Type) {
    Add-Type -TypeDefinition $mouseApiType -ErrorAction SilentlyContinue | Out-Null
}

function Get-WindowsMouseSpeed {
    $speed = 10
    try {
        [XppMouseSpeedHelper]::SystemParametersInfo(0x0070, 0, [ref]$speed, 0) | Out-Null
    } catch {}
    return $speed
}

function Set-WindowsMouseSpeed {
    param([int]$Speed)
    try {
        [XppMouseSpeedHelper]::SystemParametersInfo(0x0071, 0, [IntPtr]$Speed, 3) | Out-Null
    } catch {}
}

function Stop-MouseToggleProcess {
    $procs = Get-Process -Name "MouseSpeedToggle" -ErrorAction SilentlyContinue
    if ($procs) {
        Write-Log "Stopping running MouseSpeedToggle instance..." -Level INFO
        $procs | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 400
    }
}

if ($Uninstall) {
    Stop-MouseToggleProcess

    if (Test-Path -LiteralPath $iniPath) {
        $origLine = Get-Content -LiteralPath $iniPath -ErrorAction SilentlyContinue | Where-Object { $_ -match '^original=' } | Select-Object -First 1
        if ($origLine -match '^original=(\d+)') {
            $origSpeed = [int]$Matches[1]
            Set-WindowsMouseSpeed -Speed $origSpeed
            Write-Log "Restored original Windows pointer speed ($origSpeed)." -Level OK
        }
    }

    if (Test-Path -LiteralPath $startupShortcut) {
        Remove-Item -LiteralPath $startupShortcut -Force -ErrorAction SilentlyContinue
        Write-Log "Removed Windows Startup shortcut." -Level OK
    }

    if (Test-Path -LiteralPath $appDir) {
        Remove-Item -LiteralPath $appDir -Recurse -Force -ErrorAction SilentlyContinue
        Write-Log "Removed mouse utility directory: $appDir" -Level OK
    }
    exit 0
}

Stop-MouseToggleProcess

if (-not (Test-Path -LiteralPath $appDir)) {
    New-Item -ItemType Directory -Path $appDir -Force | Out-Null
}

# Preserve original Windows mouse speed before modifying
$originalSpeed = Get-WindowsMouseSpeed
if (Test-Path -LiteralPath $iniPath) {
    $existingOrig = Get-Content -LiteralPath $iniPath -ErrorAction SilentlyContinue | Where-Object { $_ -match '^original=(\d+)' } | Select-Object -First 1
    if ($existingOrig -match '^original=(\d+)') {
        $originalSpeed = [int]$Matches[1]
    }
}

if ($NormalSpeed -le 0) {
    $NormalSpeed = $originalSpeed
}

$iniContent = @"
# MouseSpeedToggle configuration (1-20)
slow=$SlowSpeed
normal=$NormalSpeed
original=$originalSpeed
"@
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($iniPath, $iniContent, $utf8NoBom)
Write-Log "Saved mouse speed config (Slow=$SlowSpeed, Normal=$NormalSpeed, Original=$originalSpeed)." -Level OK

$cscPath = Find-CscPath
$csSource = Join-Path $PSScriptRoot "MouseSpeedToggle.cs"

if (-not $cscPath) {
    Write-Log ".NET Framework csc.exe was not found on this system." -Level WARN
    $fallbackScript = Join-Path $appDir "Set-MouseSpeed.ps1"
    $fallbackCode = @"
param([ValidateRange(1,20)][int]`$Speed = $SlowSpeed)
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class MouseSpeedApi {
    [DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint a, uint b, IntPtr c, uint d);
}
'@
[MouseSpeedApi]::SystemParametersInfo(0x0071, 0, [IntPtr]`$Speed, 3) | Out-Null
Write-Host "Pointer speed set to `$Speed"
"@
    [System.IO.File]::WriteAllText($fallbackScript, $fallbackCode, $utf8NoBom)
    Write-Log "Created one-shot PowerShell fallback at: $fallbackScript" -Level OK
    exit 0
}

Write-Log "Compiling MouseSpeedToggle.cs using $cscPath..." -Level INFO
$cscArgs = @(
    "/nologo",
    "/target:winexe",
    "/optimize+",
    "/out:$exePath",
    "/reference:System.Windows.Forms.dll",
    "/reference:System.Drawing.dll",
    $csSource
)

$compileProc = Start-Process -FilePath $cscPath -ArgumentList $cscArgs -Wait -NoNewWindow -PassThru
if ($compileProc.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $exePath)) {
    Write-Log "Compilation failed (exit code $($compileProc.ExitCode))." -Level ERROR
    exit 1
}

Write-Log "Compiled MouseSpeedToggle.exe to: $exePath" -Level OK

$startupChoice = Read-Host "  Add MouseSpeedToggle to Windows Startup so Ctrl+1/Ctrl+2 work automatically? [Y/n]"
if ($startupChoice -notmatch '^[Nn]') {
    try {
        $shell = New-Object -ComObject WScript.Shell
        $shortcut = $shell.CreateShortcut($startupShortcut)
        $shortcut.TargetPath = $exePath
        $shortcut.WorkingDirectory = $appDir
        $shortcut.Description = "Xournal++ Abyss Mouse Speed Hotkey Toggle (Ctrl+1 / Ctrl+2)"
        $shortcut.Save()
        Write-Log "Added Startup shortcut: $startupShortcut" -Level OK
    } catch {
        Write-Log "Could not create Startup shortcut: $($_.Exception.Message)" -Level WARN
    }
}

try {
    Start-Process -FilePath $exePath -WorkingDirectory $appDir
    Write-Log "MouseSpeedToggle.exe is now running in the system tray (Ctrl+1 = Slow [$SlowSpeed], Ctrl+2 = Normal [$NormalSpeed])." -Level OK
} catch {
    Write-Log "Failed to launch MouseSpeedToggle.exe: $($_.Exception.Message)" -Level WARN
}

exit 0
