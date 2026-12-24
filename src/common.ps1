<#
.SYNOPSIS
    Shared utilities for xournalpp-abyss-setup.
.DESCRIPTION
    Provides logging, Windows/environment detection, Xournal++ discovery,
    process checks, and .NET compiler discovery.
    Author: Fouchane (https://github.com/fouchanee)
#>

Set-StrictMode -Version Latest

$script:LogFile = Join-Path $env:TEMP "xournalpp_abyss_setup.log"

function Write-Log {
    param(
        [Parameter(Mandatory = $true)][string]$Message,
        [ValidateSet("INFO", "OK", "WARN", "ERROR")][string]$Level = "INFO",
        [switch]$Silent
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] [$Level] $Message"
    try {
        Add-Content -LiteralPath $script:LogFile -Value $line -Encoding UTF8 -ErrorAction SilentlyContinue
    } catch {
        # Ignore logging failures if TEMP is read-only
    }

    if ($Silent) { return }

    switch ($Level) {
        "INFO"  { Write-Host "  [*] $Message" -ForegroundColor Cyan }
        "OK"    { Write-Host "  [+] $Message" -ForegroundColor Green }
        "WARN"  { Write-Host "  [!] $Message" -ForegroundColor Yellow }
        "ERROR" { Write-Host "  [X] $Message" -ForegroundColor Red }
    }
}

function Test-IsAdmin {
    try {
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch {
        return $false
    }
}

function Get-EnvironmentInfo {
    $osReg = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -ErrorAction SilentlyContinue
    $build = 0
    if ($osReg -and $osReg.CurrentBuild) {
        [int]::TryParse($osReg.CurrentBuild, [ref]$build) | Out-Null
    }
    if ($build -eq 0) {
        $build = [System.Environment]::OSVersion.Version.Build
    }

    $winName = if ($build -ge 22000) { "Windows 11" } elseif ($build -ge 10240) { "Windows 10" } else { "Windows (Build $build)" }
    $displayVer = if ($osReg -and $osReg.DisplayVersion) { $osReg.DisplayVersion } elseif ($osReg -and $osReg.ReleaseId) { $osReg.ReleaseId } else { "" }

    $arch = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) { $arch = $env:PROCESSOR_ARCHITEW6432 }
    switch ($arch.ToUpperInvariant()) {
        "AMD64" { $archLabel = "x64" }
        "ARM64" { $archLabel = "ARM64" }
        "X86"   { $archLabel = "x86" }
        default { $archLabel = $arch }
    }

    return [PSCustomObject]@{
        WindowsVersion    = if ($displayVer) { "$winName $displayVer (Build $build)" } else { "$winName (Build $build)" }
        Build             = $build
        Architecture      = $archLabel
        PowerShellVersion = $PSVersionTable.PSVersion.ToString()
        IsAdmin           = Test-IsAdmin
    }
}

function Find-XournalppInstallation {
    $candidates = New-Object System.Collections.Generic.List[string]

    # 1. Registry Uninstall keys
    $regRoots = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    foreach ($root in $regRoots) {
        try {
            $entries = Get-ItemProperty $root -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*Xournal++*" }
            foreach ($entry in $entries) {
                if ($entry.InstallLocation) {
                    $loc = "$($entry.InstallLocation)".Trim('"', "'", ' ')
                    if (-not [string]::IsNullOrWhiteSpace($loc)) {
                        try {
                            $candidates.Add((Join-Path $loc "bin\xournalpp.exe"))
                            $candidates.Add((Join-Path $loc "xournalpp.exe"))
                        } catch {}
                    }
                }
                if ($entry.DisplayIcon) {
                    $iconPath = ($entry.DisplayIcon -split ",")[0].Trim('"', "'", ' ')
                    if ($iconPath -like "*xournalpp.exe") {
                        $candidates.Add($iconPath)
                    }
                }
            }
        } catch {}
    }

    # 2. Standard directories, Scoop, Chocolatey
    $candidates.Add("$env:ProgramFiles\Xournal++\bin\xournalpp.exe")
    $candidates.Add("$env:ProgramFiles\Xournal++\xournalpp.exe")
    if (${env:ProgramFiles(x86)}) {
        $candidates.Add("${env:ProgramFiles(x86)}\Xournal++\bin\xournalpp.exe")
    }
    $candidates.Add("$env:LOCALAPPDATA\Programs\Xournal++\bin\xournalpp.exe")
    $candidates.Add("$env:LOCALAPPDATA\Programs\Xournal++\xournalpp.exe")
    $candidates.Add("$env:USERPROFILE\scoop\apps\xournalpp\current\bin\xournalpp.exe")
    $candidates.Add("$env:USERPROFILE\scoop\apps\xournalpp\current\xournalpp.exe")

    # 3. PATH
    $cmd = Get-Command "xournalpp" -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Source) {
        $candidates.Add($cmd.Source)
    }

    # 4. Chocolatey lib check
    $chocoLib = "$env:ProgramData\chocolatey\lib"
    if (Test-Path -LiteralPath $chocoLib) {
        $chocoDirs = Get-ChildItem -LiteralPath $chocoLib -Filter "xournalpp*" -Directory -ErrorAction SilentlyContinue
        foreach ($d in $chocoDirs) {
            $candidates.Add((Join-Path $d.FullName "tools\bin\xournalpp.exe"))
        }
    }

    foreach ($path in ($candidates | Select-Object -Unique)) {
        if (-not [string]::IsNullOrWhiteSpace($path) -and (Test-Path -LiteralPath $path -PathType Leaf)) {
            $binDir = Split-Path -Parent $path
            $installDir = if ((Split-Path -Leaf $binDir) -ieq "bin") { Split-Path -Parent $binDir } else { $binDir }
            $ver = $null
            try {
                $ver = (Get-Item -LiteralPath $path).VersionInfo.ProductVersion
            } catch {}
            return [PSCustomObject]@{
                Installed  = $true
                ExePath    = $path
                InstallDir = $installDir
                Version    = $ver
            }
        }
    }

    return [PSCustomObject]@{
        Installed  = $false
        ExePath    = $null
        InstallDir = $null
        Version    = $null
    }
}

function Assert-XournalppClosed {
    param([switch]$NonInteractive)

    while ($true) {
        $procs = Get-Process -Name "xournalpp" -ErrorAction SilentlyContinue
        if (-not $procs) {
            return $true
        }

        Write-Log "Xournal++ is currently running. Closing it prevents settings.xml from being overwritten." -Level WARN
        if ($NonInteractive) {
            return $false
        }

        $choice = Read-Host "  Close Xournal++ and press [Enter] to continue, [K] to force-close, or [C] to cancel"
        if ($choice -match '^[Cc]') {
            Write-Log "Operation cancelled by user because Xournal++ is running." -Level WARN
            return $false
        }
        if ($choice -match '^[Kk]') {
            try {
                $procs | Stop-Process -Force -ErrorAction Stop
                Start-Sleep -Milliseconds 600
                Write-Log "Closed Xournal++ process." -Level OK
            } catch {
                Write-Log "Failed to close Xournal++: $($_.Exception.Message)" -Level ERROR
            }
        }
    }
}

function Find-CscPath {
    $searchDirs = @(
        "$env:WINDIR\Microsoft.NET\Framework64\v4.*",
        "$env:WINDIR\Microsoft.NET\Framework\v4.*"
    )

    foreach ($pattern in $searchDirs) {
        $matches = Get-ChildItem -Path (Join-Path $pattern "csc.exe") -ErrorAction SilentlyContinue |
            Sort-Object FullName -Descending
        if ($matches) {
            return $matches[0].FullName
        }
    }
    return $null
}
