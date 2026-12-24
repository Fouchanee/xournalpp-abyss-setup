@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul 2>&1
title Xournal++ Dracula Writing Setup - by Fouchane

set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"
set "SRC_DIR=%ROOT_DIR%\src"
set "LOG_FILE=%TEMP%\xournalpp_dracula_setup.log"

where powershell >nul 2>&1
if errorlevel 1 (
    echo [X] PowerShell was not found on PATH. Windows PowerShell 5.1+ is required.
    pause
    exit /b 1
)

:MENU
cls
echo ============================================================================
echo   Xournal++ Dracula Writing Setup
echo   Author: Fouchane (https://github.com/fouchanee)
echo ============================================================================
echo.
echo   [1] All-in-One Setup (Install + Dracula Config + Plugin + Mouse Hotkeys)
echo   [2] Install / Update Xournal++ only
echo   [3] Apply Dracula Theme ^& Writing Settings only (with backup)
echo   [4] Install ColorShortcuts Lua Plugin (AZERTY / QWERTY)
echo   [5] Install / Configure Mouse Speed Hotkeys (Ctrl+1 Slow / Ctrl+2 Normal)
echo   [6] Uninstall / Restore Defaults
echo   [7] Diagnostics ^& Troubleshooting
echo   [0] Exit
echo.
set "CHOICE="
set /p "CHOICE=  Select an option [0-7]: "

if "%CHOICE%"=="1" goto ALL_IN_ONE
if "%CHOICE%"=="2" goto INSTALL_XPP
if "%CHOICE%"=="3" goto CONFIG_XPP
if "%CHOICE%"=="4" goto INSTALL_PLUGIN
if "%CHOICE%"=="5" goto INSTALL_MOUSE
if "%CHOICE%"=="6" goto UNINSTALL
if "%CHOICE%"=="7" goto DIAGNOSTICS
if "%CHOICE%"=="0" goto END

echo.
echo   [!] Invalid selection. Please enter a number from 0 to 7.
timeout /t 2 >nul
goto MENU

:ALL_IN_ONE
echo.
echo   [*] Starting All-in-One Setup...
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-xournalpp.ps1"
if errorlevel 1 (
    echo   [!] Xournal++ installation did not complete. Continuing with remaining steps...
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\configure-xournalpp.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-plugin.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-mouse-tool.ps1"
echo.
echo   [+] All-in-One Setup finished. Log saved to: %LOG_FILE%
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
echo   [!] This will restore your latest settings.xml backup, remove ColorShortcuts,
echo       stop/remove MouseSpeedToggle, and restore your original Windows pointer speed.
set /p "CONFIRM_UN=  Are you sure? [y/N]: "
if /I not "%CONFIRM_UN%"=="y" goto MENU
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\configure-xournalpp.ps1" -Restore
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-plugin.ps1" -Uninstall
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\install-mouse-tool.ps1" -Uninstall
echo.
echo   [+] Uninstall / Restore complete.
pause
goto MENU

:DIAGNOSTICS
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC_DIR%\diagnostics.ps1"
pause
goto MENU

:END
echo.
echo   Goodbye!
exit /b 0
