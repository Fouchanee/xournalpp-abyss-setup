@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul 2>&1
title ABYSS // Xournal++ Setup - by Fouchane

set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"
set "SRC_DIR=%ROOT_DIR%\src"
set "LOG_FILE=%TEMP%\xournalpp_abyss_setup.log"

where powershell >nul 2>&1
if errorlevel 1 (
    echo [X] PowerShell was not found on PATH. Windows PowerShell 5.1+ is required.
    pause
    exit /b 1
)

rem Enable 24-bit ANSI Virtual Terminal colors if supported by console
set "VT_OK=0"
for /f %%E in ('echo prompt $E^| cmd') do set "ESC=%%E"
powershell -NoProfile -Command "try { Add-Type -TypeDefinition 'using System;using System.Runtime.InteropServices;public class VT{[DllImport(\"kernel32.dll\")]public static extern IntPtr GetStdHandle(int n);[DllImport(\"kernel32.dll\")]public static extern bool GetConsoleMode(IntPtr h,out uint m);[DllImport(\"kernel32.dll\")]public static extern bool SetConsoleMode(IntPtr h,uint m);}' -ErrorAction Stop; $h=[VT]::GetStdHandle(-11); $m=0; if([VT]::GetConsoleMode($h,[ref]$m) -and [VT]::SetConsoleMode($h,$m -bor 4)){exit 0}else{exit 1} } catch { exit 1 }" >nul 2>&1
if not errorlevel 1 set "VT_OK=1"
if defined WT_SESSION set "VT_OK=1"

if "%VT_OK%"=="1" (
    set "BG_ABYSS=%ESC%[48;2;19;20;26m"
    set "FG_CYAN=%ESC%[38;2;108;229;255m"
    set "FG_PURPLE=%ESC%[38;2;196;155;255m"
    set "FG_GREEN=%ESC%[38;2;86;240;159m"
    set "FG_GOLD=%ESC%[38;2;255;212;121m"
    set "FG_RED=%ESC%[38;2;255;107;107m"
    set "FG_WHITE=%ESC%[38;2;230;237;243m"
    set "FG_MUTED=%ESC%[38;2;110;118;129m"
    set "RST=%ESC%[0m"
) else (
    color 0B
    set "BG_ABYSS="
    set "FG_CYAN="
    set "FG_PURPLE="
    set "FG_GREEN="
    set "FG_GOLD="
    set "FG_RED="
    set "FG_WHITE="
    set "FG_MUTED="
    set "RST="
)

:MENU
if "%VT_OK%"=="1" (
    echo %BG_ABYSS%%FG_WHITE%
)
cls
echo %FG_CYAN%  +========================================================================+%RST%
echo %FG_CYAN%  ^|%RST%   %FG_CYAN%ABYSS // Xournal++ Setup%RST%                                            %FG_CYAN%^|%RST%
echo %FG_CYAN%  ^|%RST%   %FG_MUTED%Author: Fouchane (https://github.com/fouchanee)%RST%                       %FG_CYAN%^|%RST%
echo %FG_CYAN%  +========================================================================+%RST%
echo.
echo   %FG_PURPLE%[1]%RST% %FG_WHITE%All-in-One Setup%RST% %FG_MUTED%(Choose Abyss or Classic Light)%RST%
echo   %FG_PURPLE%[2]%RST% %FG_WHITE%Install / Update Xournal++%RST%
echo   %FG_PURPLE%[3]%RST% %FG_WHITE%Apply Theme ^& Mouse Bindings%RST% %FG_MUTED%(Abyss / Classic Light)%RST%
echo   %FG_PURPLE%[4]%RST% %FG_WHITE%Install AutoHotkey v2 + Color ^& Zen Shortcuts Plugin%RST% %FG_MUTED%(AZERTY / QWERTY)%RST%
echo   %FG_PURPLE%[5]%RST% %FG_WHITE%Install / Configure Mouse Speed Hotkeys%RST% %FG_MUTED%(Ctrl+1 Slow / Ctrl+2 Normal)%RST%
echo   %FG_PURPLE%[6]%RST% %FG_WHITE%Uninstall / Restore Defaults%RST%
echo   %FG_PURPLE%[7]%RST% %FG_WHITE%Diagnostics ^& Troubleshooting%RST%
echo   %FG_PURPLE%[0]%RST% %FG_MUTED%Exit%RST%
echo.
set "CHOICE="
set /p "CHOICE=  %FG_CYAN%Select an option [0-7]:%RST% "

if "%CHOICE%"=="1" goto ALL_IN_ONE
if "%CHOICE%"=="2" goto INSTALL_XPP
if "%CHOICE%"=="3" goto CONFIG_XPP
if "%CHOICE%"=="4" goto INSTALL_PLUGIN
if "%CHOICE%"=="5" goto INSTALL_MOUSE
if "%CHOICE%"=="6" goto UNINSTALL
if "%CHOICE%"=="7" goto DIAGNOSTICS
if "%CHOICE%"=="0" goto END

echo.
echo   %FG_GOLD%[!] Invalid selection. Please enter a number from 0 to 7.%RST%
timeout /t 2 >nul
goto MENU

:ALL_IN_ONE
echo.
echo   %FG_CYAN%[*] Starting All-in-One Setup...%RST%
echo.
echo   %FG_WHITE%Choose theme profile:%RST%
echo     %FG_PURPLE%[1]%RST% Abyss %FG_MUTED%(Default Dark: #13141a canvas, dark UI)%RST%
echo     %FG_PURPLE%[2]%RST% Classic Light %FG_MUTED%(#ffffff canvas, light UI)%RST%
set "THEME_IN="
set /p "THEME_IN=  Choice [1/2] (default 1): "
set "THEME_VAL=Abyss"
if "%THEME_IN%"=="2" set "THEME_VAL=Light"

powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-xournalpp.ps1"
if errorlevel 1 (
    echo   %FG_GOLD%[!] Xournal++ installation did not complete. Continuing with remaining steps...%RST%
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\configure-xournalpp.ps1" -Theme %THEME_VAL%
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-plugin.ps1" -Theme %THEME_VAL%
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-hotkeys.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-mouse-tool.ps1"
echo.
echo   %FG_GREEN%[OK] All-in-One Setup finished. Log saved to: %LOG_FILE%%RST%
pause
goto MENU

:INSTALL_XPP
echo.
set "UPD_FLAG="
set /p "UPD_ANS=  If Xournal++ is already installed, check for updates? [y/N]: "
if /I "%UPD_ANS%"=="y" set "UPD_FLAG=-Update"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-xournalpp.ps1" %UPD_FLAG%
echo.
pause
goto MENU

:CONFIG_XPP
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\configure-xournalpp.ps1"
echo.
pause
goto MENU

:INSTALL_PLUGIN
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-plugin.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-hotkeys.ps1"
echo.
pause
goto MENU

:INSTALL_MOUSE
echo.
set "SLOW_VAL=3"
set /p "SLOW_IN=  Enter Slow writing pointer speed (1-20, default 3): "
if not "%SLOW_IN%"=="" set "SLOW_VAL=%SLOW_IN%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-mouse-tool.ps1" -SlowSpeed %SLOW_VAL%
echo.
pause
goto MENU

:UNINSTALL
echo.
echo   %FG_GOLD%[!] This will restore your latest settings.xml backup, remove ColorShortcuts,%RST%
echo   %FG_GOLD%    stop/remove AutoHotkey v2 bridge and MouseSpeedToggle, and restore pointer speed.%RST%
set /p "CONFIRM_UN=  Are you sure? [y/N]: "
if /I not "%CONFIRM_UN%"=="y" goto MENU
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\configure-xournalpp.ps1" -Restore
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-plugin.ps1" -Uninstall
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-hotkeys.ps1" -Uninstall
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-mouse-tool.ps1" -Uninstall
echo.
echo   %FG_GREEN%[OK] Uninstall / Restore complete.%RST%
pause
goto MENU

:DIAGNOSTICS
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\diagnostics.ps1"
pause
goto MENU

:END
echo.
echo   %FG_CYAN%Goodbye!%RST%
if "%VT_OK%"=="1" echo %RST%
exit /b 0
