@echo off
setlocal EnableExtensions
title Xournal++ Dracula Setup - Windows 7 Legacy Edition (by Fouchane)

set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"

set "XPP_DIR=%LOCALAPPDATA%\xournalpp"
set "PLUGIN_DST=%XPP_DIR%\plugins\ColorShortcuts"
set "SYS_PLUGIN_DST=%ProgramFiles%\Xournal++\share\xournalpp\plugins\ColorShortcuts"
set "MOUSE_DIR=%LOCALAPPDATA%\xournalpp-dracula"
set "MOUSE_EXE=%MOUSE_DIR%\MouseSpeedToggle.exe"
set "STARTUP_LNK=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\XournalppMouseSpeed.lnk"

:MAIN_MENU
cls
echo ============================================================================
echo   Xournal++ Dracula Writing Setup - Windows 7 Legacy Edition (Offline)
echo   Author: Fouchane (https://github.com/fouchanee)
echo ============================================================================
echo.
echo   [1] Install / Apply Dracula Setup (Config + Plugin + Mouse Hotkeys)
echo   [2] Uninstall / Restore Defaults
echo   [0] Exit
echo.
set "CHOICE="
set /p "CHOICE=  Select an option [0-2]: "

if "%CHOICE%"=="1" goto DO_INSTALL
if "%CHOICE%"=="2" goto DO_UNINSTALL
if "%CHOICE%"=="0" goto END_SCRIPT

echo.
echo   [!] Invalid choice. Please enter 0, 1, or 2.
pause
goto MAIN_MENU

:CHECK_XPP_RUNNING
tasklist /FI "IMAGENAME eq xournalpp.exe" 2>nul | find /I "xournalpp.exe" >nul
if errorlevel 1 goto :eof

echo.
echo   [!] WARNING: Xournal++ is currently running.
echo       Closing it prevents settings.xml from being overwritten on exit.
set "KCHOICE="
set /p "KCHOICE=  Close Xournal++ and press [Enter], [K] to force-close, or [C] to cancel: "
if /I "%KCHOICE%"=="C" exit /b 1
if /I "%KCHOICE%"=="K" (
    taskkill /IM xournalpp.exe /F >nul 2>&1
    ping -n 2 127.0.0.1 >nul
)
goto CHECK_XPP_RUNNING

:DO_INSTALL
call :CHECK_XPP_RUNNING
if errorlevel 1 goto MAIN_MENU

echo.
echo   [*] Preparing Xournal++ configuration directory...
if not exist "%XPP_DIR%" mkdir "%XPP_DIR%"

if exist "%XPP_DIR%\settings.xml" (
    if exist "%XPP_DIR%\settings.xml.bak" (
        copy /Y "%XPP_DIR%\settings.xml.bak" "%XPP_DIR%\settings.xml.bak.prev" >nul 2>&1
    )
    copy /Y "%XPP_DIR%\settings.xml" "%XPP_DIR%\settings.xml.bak" >nul
    if errorlevel 1 (
        echo   [X] Failed to back up existing settings.xml.
        pause
        goto MAIN_MENU
    )
    echo   [+] Backed up existing settings.xml to settings.xml.bak
)

echo.
echo   Select your keyboard layout for ColorShortcuts:
echo     [1] AZERTY (unshifted: twosuperior, &, eacute, ", ', (, -, egrave, _)
echo     [2] QWERTY (unshifted: 1 - 9)
echo     [3] QWERTY with Alt (^<Alt^>1 - ^<Alt^>9, safe for Text tool)
echo.
set "LAY_CHOICE="
set /p "LAY_CHOICE=  Choice [1/2/3] (default 1): "

set "LUA_SRC=%ROOT_DIR%\plugins\ColorShortcuts\main.azerty.lua"
if "%LAY_CHOICE%"=="2" set "LUA_SRC=%ROOT_DIR%\plugins\ColorShortcuts\main.qwerty.lua"
if "%LAY_CHOICE%"=="3" set "LUA_SRC=%ROOT_DIR%\plugins\ColorShortcuts\main.qwerty.alt.lua"

if not exist "%PLUGIN_DST%" mkdir "%PLUGIN_DST%"
copy /Y "%ROOT_DIR%\plugins\ColorShortcuts\plugin.ini" "%PLUGIN_DST%\plugin.ini" >nul
copy /Y "%LUA_SRC%" "%PLUGIN_DST%\main.lua" >nul
if errorlevel 1 (
    echo   [X] Failed to copy ColorShortcuts plugin files.
    pause
    goto MAIN_MENU
)
echo   [+] Installed ColorShortcuts plugin to: %PLUGIN_DST%

echo.
set "SYS_COPY="
set /p "SYS_COPY=  Also copy plugin to Program Files (Admin) for older Xournal++ builds? [y/N]: "
if /I "%SYS_COPY%"=="y" call :COPY_PLUGIN_ADMIN

echo.
echo   [*] Applying Dracula settings.xml...
copy /Y "%ROOT_DIR%\config\settings.xml" "%XPP_DIR%\settings.xml" >nul
if errorlevel 1 (
    echo   [X] Failed to copy settings.xml.
    pause
    goto MAIN_MENU
)
echo   [+] Applied Dracula settings.xml (#282a36 canvas, dark UI, BIG_PEN, F11 sidebar off)

echo.
echo   [*] Setting up Mouse Speed Hotkeys (Ctrl+1 slow / Ctrl+2 normal)...
call :SETUP_MOUSE_TOOL

echo.
echo   ==========================================================================
echo   [+] Windows 7 Dracula Setup complete!
echo   ==========================================================================
echo.
pause
goto MAIN_MENU

:COPY_PLUGIN_ADMIN
net session >nul 2>&1
if not errorlevel 1 (
    if not exist "%SYS_PLUGIN_DST%" mkdir "%SYS_PLUGIN_DST%"
    xcopy /Y /I "%PLUGIN_DST%\*.*" "%SYS_PLUGIN_DST%\" >nul
    echo   [+] Copied plugin to %SYS_PLUGIN_DST%
    goto :eof
)

set "ELEV_VBS=%TEMP%\xpp_elevate.vbs"
echo Set UAC = CreateObject("Shell.Application") > "%ELEV_VBS%"
echo UAC.ShellExecute "cmd.exe", "/c if not exist ""%SYS_PLUGIN_DST%"" mkdir ""%SYS_PLUGIN_DST%"" & xcopy /Y /I ""%PLUGIN_DST%\*.*"" ""%SYS_PLUGIN_DST%\""", "", "runas", 1 >> "%ELEV_VBS%"
cscript //nologo "%ELEV_VBS%"
del /F /Q "%ELEV_VBS%" >nul 2>&1
echo   [+] Requested Administrator copy to %SYS_PLUGIN_DST%
goto :eof

:SETUP_MOUSE_TOOL
set "CSC_EXE="
for /d %%D in ("%WINDIR%\Microsoft.NET\Framework64\v4.*") do (
    if exist "%%~fD\csc.exe" set "CSC_EXE=%%~fD\csc.exe"
)
if not defined CSC_EXE (
    for /d %%D in ("%WINDIR%\Microsoft.NET\Framework\v4.*") do (
        if exist "%%~fD\csc.exe" set "CSC_EXE=%%~fD\csc.exe"
    )
)
if not defined CSC_EXE (
    if exist "%WINDIR%\Microsoft.NET\Framework\v3.5\csc.exe" (
        set "CSC_EXE=%WINDIR%\Microsoft.NET\Framework\v3.5\csc.exe"
    )
)

if not defined CSC_EXE (
    echo   [!] .NET Framework csc.exe was not found. Skipping MouseSpeedToggle compilation.
    echo       You can still use Xournal++ with the Dracula theme and ColorShortcuts.
    goto :eof
)

echo   [*] Found compiler: %CSC_EXE%
taskkill /IM MouseSpeedToggle.exe /F >nul 2>&1
ping -n 2 127.0.0.1 >nul

if not exist "%MOUSE_DIR%" mkdir "%MOUSE_DIR%"
"%CSC_EXE%" /nologo /target:winexe /optimize+ /out:"%MOUSE_EXE%" /reference:System.Windows.Forms.dll /reference:System.Drawing.dll "%ROOT_DIR%\MouseSpeedToggle.win7.cs"
if errorlevel 1 (
    echo   [!] Compilation failed. Skipping MouseSpeedToggle.
    goto :eof
)
echo   [+] Compiled MouseSpeedToggle.exe

set "ADD_STARTUP="
set /p "ADD_STARTUP=  Add MouseSpeedToggle to Windows Startup (Ctrl+1 / Ctrl+2 on boot)? [Y/n]: "
if /I not "%ADD_STARTUP%"=="n" (
    set "LNK_VBS=%TEMP%\xpp_shortcut.vbs"
    echo Set sh = CreateObject("WScript.Shell") > "%LNK_VBS%"
    echo Set sc = sh.CreateShortcut("%STARTUP_LNK%") >> "%LNK_VBS%"
    echo sc.TargetPath = "%MOUSE_EXE%" >> "%LNK_VBS%"
    echo sc.WorkingDirectory = "%MOUSE_DIR%" >> "%LNK_VBS%"
    echo sc.Description = "Xournal++ Mouse Speed Toggle (Ctrl+1 / Ctrl+2)" >> "%LNK_VBS%"
    echo sc.Save >> "%LNK_VBS%"
    cscript //nologo "%LNK_VBS%"
    del /F /Q "%LNK_VBS%" >nul 2>&1
    echo   [+] Added Startup shortcut.
)

start "" "%MOUSE_EXE%"
echo   [+] MouseSpeedToggle.exe started in the system tray.
goto :eof

:DO_UNINSTALL
echo.
set "CONF_UN="
set /p "CONF_UN=  Restore settings.xml backup, remove plugin, and remove MouseSpeedToggle? [y/N]: "
if /I not "%CONF_UN%"=="y" goto MAIN_MENU

call :CHECK_XPP_RUNNING
if errorlevel 1 goto MAIN_MENU

if exist "%XPP_DIR%\settings.xml.bak" (
    copy /Y "%XPP_DIR%\settings.xml.bak" "%XPP_DIR%\settings.xml" >nul
    echo   [+] Restored settings.xml from settings.xml.bak
) else (
    echo   [!] No settings.xml.bak found to restore.
)

if exist "%PLUGIN_DST%" (
    rmdir /S /Q "%PLUGIN_DST%" >nul 2>&1
    echo   [+] Removed ColorShortcuts plugin from %PLUGIN_DST%
)

taskkill /IM MouseSpeedToggle.exe /F >nul 2>&1
if exist "%MOUSE_EXE%" (
    "%MOUSE_EXE%" --restore >nul 2>&1
)
if exist "%STARTUP_LNK%" (
    del /F /Q "%STARTUP_LNK%" >nul 2>&1
    echo   [+] Removed Startup shortcut.
)
if exist "%MOUSE_DIR%" (
    rmdir /S /Q "%MOUSE_DIR%" >nul 2>&1
    echo   [+] Removed MouseSpeedToggle directory and restored pointer speed.
)

echo.
echo   [+] Uninstall / Restore complete.
pause
goto MAIN_MENU

:END_SCRIPT
echo.
echo   Goodbye!
exit /b 0
