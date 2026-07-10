@echo off
REM PIIRemover Installation Batch File
REM This script sets up PIIRemover for easy access

setlocal enabledelayedexpansion

echo.
echo =====================================================
echo     PIIRemover Installation
echo =====================================================
echo.

REM Get the current directory
set INSTALL_DIR=%~dp0

echo Installation Location: %INSTALL_DIR%
echo.

REM Create shortcuts on Desktop
set DESKTOP=%USERPROFILE%\Desktop

REM Create shortcut for GUI version
echo Creating Desktop shortcut...

if exist "%INSTALL_DIR%dist\PIIRemover.exe" (
    powershell -NoProfile -Command ^
        "$WshShell = New-Object -ComObject WScript.Shell; " ^
        "$Shortcut = $WshShell.CreateShortcut('%DESKTOP%\PIIRemover.lnk'); " ^
        "$Shortcut.TargetPath = '%INSTALL_DIR%dist\PIIRemover.exe'; " ^
        "$Shortcut.WorkingDirectory = '%INSTALL_DIR%dist'; " ^
        "$Shortcut.Description = 'PII Remover - GUI Application'; " ^
        "$Shortcut.Save()"

    echo ✓ Created: PIIRemover.lnk on Desktop
) else (
    echo ✗ PIIRemover.exe not found!
    pause
    exit /b 1
)

REM Create shortcut for CLI version (optional)
if exist "%INSTALL_DIR%dist\pii-remover-cli.exe" (
    powershell -NoProfile -Command ^
        "$WshShell = New-Object -ComObject WScript.Shell; " ^
        "$Shortcut = $WshShell.CreateShortcut('%DESKTOP%\PIIRemover CLI.lnk'); " ^
        "$Shortcut.TargetPath = '%INSTALL_DIR%dist\pii-remover-cli.exe'; " ^
        "$Shortcut.WorkingDirectory = '%INSTALL_DIR%dist'; " ^
        "$Shortcut.Description = 'PII Remover - Command Line'; " ^
        "$Shortcut.Save()"

    echo ✓ Created: PIIRemover CLI.lnk on Desktop
)

echo.
echo =====================================================
echo     Installation Complete!
echo =====================================================
echo.
echo You can now:
echo   1. Double-click "PIIRemover" on your desktop
echo   2. Open a file to process
echo   3. Detect and remove PII
echo.
echo No other setup needed - everything is included!
echo.
pause
