@echo off
REM PIIRemover Installer Builder
REM This script automatically builds the MSI-style installer

setlocal enabledelayedexpansion

echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║          PIIRemover Installer Builder                       ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

REM Get current directory
set SCRIPT_DIR=%~dp0
cd /d "%SCRIPT_DIR%"

REM Check if Inno Setup is installed
echo [1/4] Checking for Inno Setup...
echo.

set INNO_PATH=C:\Program Files (x86)\Inno Setup 6
set INNO_EXE=%INNO_PATH%\iscc.exe

if not exist "%INNO_EXE%" (
    echo ╔══════════════════════════════════════════════════════════════╗
    echo ║  Inno Setup Not Found - Installation Required              ║
    echo ╚══════════════════════════════════════════════════════════════╝
    echo.
    echo Inno Setup is needed to build the installer.
    echo.
    echo Download from: https://jrsoftware.org/isdl.php
    echo.
    echo Steps:
    echo 1. Visit the link above
    echo 2. Download latest version
    echo 3. Run the installer
    echo 4. Accept default settings
    echo 5. Run this script again
    echo.
    pause
    exit /b 1
)

echo ✓ Inno Setup found at: %INNO_PATH%
echo.

REM Check if PIIRemover.iss exists
echo [2/4] Checking installer script...
echo.

if not exist "PIIRemover.iss" (
    echo ✗ Error: PIIRemover.iss not found!
    echo.
    echo This file should be in: %SCRIPT_DIR%
    pause
    exit /b 1
)

echo ✓ PIIRemover.iss found
echo.

REM Check if executables exist
echo [3/4] Checking executables...
echo.

if not exist "dist\PIIRemover.exe" (
    echo ✗ Error: dist\PIIRemover.exe not found!
    pause
    exit /b 1
)
echo ✓ PIIRemover.exe found

if not exist "dist\pii-remover-cli.exe" (
    echo ✗ Error: dist\pii-remover-cli.exe not found!
    pause
    exit /b 1
)
echo ✓ pii-remover-cli.exe found

if not exist "dist\tesseract\tesseract.exe" (
    echo ✗ Error: dist\tesseract\tesseract.exe not found!
    pause
    exit /b 1
)
echo ✓ Tesseract OCR found
echo.

REM Create output directory
echo [4/4] Building installer...
echo.

if not exist "dist\installer" (
    mkdir "dist\installer"
    echo ✓ Created dist\installer folder
)

echo.
echo Building... (this may take 1-2 minutes)
echo.

REM Compile the installer
"%INNO_EXE%" "PIIRemover.iss"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ╔══════════════════════════════════════════════════════════════╗
    echo ║                   ✓ BUILD SUCCESSFUL!                       ║
    echo ╚══════════════════════════════════════════════════════════════╝
    echo.
    echo Installer created:
    echo   dist\installer\PIIRemover-Setup-v1.0.0.exe
    echo.
    echo File size: 250-300 MB
    echo.
    echo Next steps:
    echo   1. Test the installer by double-clicking it
    echo   2. Verify installation works correctly
    echo   3. Upload to GitHub Releases or distribution channel
    echo.
    echo Users can now:
    echo   1. Download PIIRemover-Setup-v1.0.0.exe
    echo   2. Run the installer
    echo   3. Have both exe files fully working!
    echo.
) else (
    echo.
    echo ╔══════════════════════════════════════════════════════════════╗
    echo ║                   ✗ BUILD FAILED                            ║
    echo ╚══════════════════════════════════════════════════════════════╝
    echo.
    echo Check the error messages above.
    echo Common issues:
    echo   - File paths incorrect
    echo   - Missing executables
    echo   - Inno Setup not properly installed
    echo.
)

pause
