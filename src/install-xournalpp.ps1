<#
.SYNOPSIS
    Resilient multi-tier Xournal++ installer for Windows.
.DESCRIPTION
    Tier 0: Detect existing install (Registry, Program Files, LocalAppData, PATH, Scoop, Chocolatey).
    Tier 1: winget install/upgrade.
    Tier 2: GitHub Releases API latest asset download (TLS 1.2) + silent /S install.
    Tier 3: Clear manual fallback & open official Releases page.
    Author: Fouchane (https://github.com/fouchanee)
#>

param(
    [switch]$Update
)

. (Join-Path $PSScriptRoot "common.ps1")

$envInfo = Get-EnvironmentInfo
Write-Log "Environment: $($envInfo.WindowsVersion) | $($envInfo.Architecture) | PS $($envInfo.PowerShellVersion) | Admin=$($envInfo.IsAdmin)" -Silent

$existing = Find-XournalppInstallation
if ($existing.Installed -and -not $Update) {
    $verText = if ($existing.Version) { " (v$($existing.Version))" } else { "" }
    Write-Log "Xournal++ is already installed at: $($existing.ExePath)$verText" -Level OK
    exit 0
}

if ($existing.Installed -and $Update) {
    Write-Log "Existing Xournal++ found at $($existing.ExePath). Attempting update..." -Level INFO
} else {
    Write-Log "Xournal++ not detected. Starting installation..." -Level INFO
}

# Tier 1: winget
$wingetCmd = Get-Command "winget" -ErrorAction SilentlyContinue
if ($wingetCmd) {
    Write-Log "Tier 1: Trying winget..." -Level INFO
    $wingetAction = if ($existing.Installed -and $Update) { "upgrade" } else { "install" }
    $wingetArgs = @(
        $wingetAction,
        "--id", "Xournal++.Xournal++",
        "-e",
        "--silent",
        "--accept-package-agreements",
        "--accept-source-agreements"
    )

    try {
        $proc = Start-Process -FilePath $wingetCmd.Source -ArgumentList $wingetArgs -Wait -NoNewWindow -PassThru
        if ($proc.ExitCode -eq 0) {
            $check = Find-XournalppInstallation
            if ($check.Installed) {
                Write-Log "Xournal++ installed/updated successfully via winget: $($check.ExePath)" -Level OK
                exit 0
            }
        }
        Write-Log "winget exited with code $($proc.ExitCode). Falling back to GitHub Releases..." -Level WARN
    } catch {
        Write-Log "winget execution failed: $($_.Exception.Message). Falling back to GitHub Releases..." -Level WARN
    }
} else {
    Write-Log "winget is not available on this system. Proceeding to Tier 2 (GitHub Releases)..." -Level WARN
}

# Tier 2: Official GitHub Releases API
Write-Log "Tier 2: Querying official Xournal++ GitHub Releases..." -Level INFO
$releasesPageUrl = "https://github.com/xournalpp/xournalpp/releases/latest"

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $headers = @{ "User-Agent" = "xournalpp-dracula-setup" }
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/xournalpp/xournalpp/releases/latest" -Headers $headers -TimeoutSec 25

    $exeAssets = $release.assets | Where-Object {
        $_.name -match '\.exe$' -and $_.name -notmatch 'portable'
    }

    $selectedAsset = $null
    switch ($envInfo.Architecture) {
        "ARM64" {
            $selectedAsset = $exeAssets | Where-Object { $_.name -match 'arm64' } | Select-Object -First 1
            if (-not $selectedAsset) {
                $selectedAsset = $exeAssets | Where-Object { $_.name -match 'x86_64|x64|win64|setup' -and $_.name -notmatch 'x86\.exe|win32' } | Select-Object -First 1
            }
        }
        "x86" {
            $selectedAsset = $exeAssets | Where-Object { $_.name -match 'x86\.exe|win32|32bit' } | Select-Object -First 1
        }
        default {
            $selectedAsset = $exeAssets | Where-Object { $_.name -match 'x86_64|x64|win64|setup' -and $_.name -notmatch 'arm64|win32' } | Select-Object -First 1
        }
    }

    if (-not $selectedAsset) {
        $selectedAsset = $exeAssets | Select-Object -First 1
    }

    if (-not $selectedAsset) {
        throw "No suitable Windows .exe installer asset found in release $($release.tag_name)."
    }

    $installerPath = Join-Path $env:TEMP $selectedAsset.name
    Write-Log "Downloading $($selectedAsset.name) ($($release.tag_name))..." -Level INFO
    Invoke-WebRequest -Uri $selectedAsset.browser_download_url -OutFile $installerPath -Headers $headers -UseBasicParsing -TimeoutSec 120

    if (-not (Test-Path -LiteralPath $installerPath) -or ((Get-Item -LiteralPath $installerPath).Length -lt 1048576)) {
        throw "Downloaded installer is missing or unexpectedly small."
    }

    Write-Log "Running silent installer (/S)..." -Level INFO
    $installProc = Start-Process -FilePath $installerPath -ArgumentList "/S" -Wait -PassThru

    if ($installProc.ExitCode -eq 0) {
        $check = Find-XournalppInstallation
        if ($check.Installed) {
            Write-Log "Xournal++ installed successfully: $($check.ExePath)" -Level OK
            Remove-Item -LiteralPath $installerPath -Force -ErrorAction SilentlyContinue
            exit 0
        }
    }

    Write-Log "Silent installer exited with code $($installProc.ExitCode)." -Level WARN
} catch {
    Write-Log "GitHub Releases download/install failed: $($_.Exception.Message)" -Level ERROR
}

# Tier 3: Manual Fallback
Write-Host ""
Write-Log "Automatic installation could not complete (permissions, proxy, or firewall)." -Level WARN
Write-Host "  Please download and install Xournal++ manually from:" -ForegroundColor White
Write-Host "    $releasesPageUrl" -ForegroundColor Cyan
Write-Host ""

$openChoice = Read-Host "  Open the official Xournal++ Releases page in your browser now? [Y/N]"
if ($openChoice -match '^[Yy]') {
    try {
        Start-Process $releasesPageUrl
    } catch {
        Write-Log "Could not launch browser automatically. Please open the URL manually." -Level WARN
    }
}

exit 1
