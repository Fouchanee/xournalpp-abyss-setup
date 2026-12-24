<#
.SYNOPSIS
    One-line remote bootstrapper for ABYSS // Xournal++ Setup.
.DESCRIPTION
    Downloads xournalpp-abyss-setup main branch archive to %TEMP%\xournalpp-abyss-run,
    extracts it, launches setup.bat in the same console, and cleans up on exit.
    Usage:
      irm https://raw.githubusercontent.com/fouchanee/xournalpp-abyss-setup/main/bootstrap.ps1 | iex
    Author: Fouchane (https://github.com/fouchanee)
#>

$ErrorActionPreference = "Stop"

$workDir = Join-Path $env:TEMP "xournalpp-abyss-run"
$zipPath = Join-Path $workDir "main.zip"
$zipUrl  = "https://github.com/fouchanee/xournalpp-abyss-setup/archive/refs/heads/main.zip"

Write-Host ""
Write-Host "  [*] ABYSS // Xournal++ Setup - Remote Bootstrap" -ForegroundColor Cyan

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    if (Test-Path -LiteralPath $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    New-Item -ItemType Directory -Path $workDir -Force | Out-Null

    Write-Host "  [*] Downloading xournalpp-abyss-setup..." -ForegroundColor Cyan
    try {
        Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath -UseBasicParsing -TimeoutSec 60
    } catch {
        Write-Host "  [X] Unable to reach GitHub ($($_.Exception.Message))." -ForegroundColor Red
        Write-Host "      Check your internet connection, proxy, or firewall and try again." -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path -LiteralPath $zipPath) -or ((Get-Item -LiteralPath $zipPath).Length -lt 1024)) {
        Write-Host "  [X] Downloaded archive is empty or invalid." -ForegroundColor Red
        return
    }

    Write-Host "  [*] Extracting..." -ForegroundColor Cyan
    Expand-Archive -LiteralPath $zipPath -DestinationPath $workDir -Force

    $setupBat = Get-ChildItem -Path $workDir -Filter "setup.bat" -Recurse | Select-Object -First 1
    if (-not $setupBat) {
        Write-Host "  [X] setup.bat was not found in the extracted archive." -ForegroundColor Red
        return
    }

    Write-Host "  [+] Launching setup.bat..." -ForegroundColor Green
    & cmd.exe /c "`"$($setupBat.FullName)`""
} finally {
    if (Test-Path -LiteralPath $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
