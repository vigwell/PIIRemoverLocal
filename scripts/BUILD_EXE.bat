@echo off
REM Build PIIRemover executables with PyInstaller
REM This script rebuilds both the GUI and CLI versions with tesseract bundled

setlocal enabledelayedexpansion

echo.
echo ====================================================================
echo          PIIRemover Executable Builder
echo ====================================================================
echo.

cd /d "%~dp0\.."

REM Check for tesseract folder
if not exist "tesseract" (
    echo [ERROR] tesseract folder not found in root directory!
    echo Please ensure tesseract/ exists with all OCR files
    pause
    exit /b 1
)

REM Check for Python
where python >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Python not found!
    echo Please install Python 3.8+ and add to PATH
    pause
    exit /b 1
)

echo [OK] Python found
echo [OK] Tesseract folder found

REM Install PyInstaller if needed
echo.
echo Installing/updating PyInstaller...
pip install --upgrade pyinstaller >nul 2>nul

REM Clean previous builds
echo.
echo Cleaning previous builds...
if exist "build" rmdir /s /q build >nul 2>nul
if exist "dist" rmdir /s /q dist >nul 2>nul
if exist "*.spec" del /q *.spec >nul 2>nul

echo [OK] Build directory cleaned

REM Build CLI executable
echo.
echo ====================================================================
echo Building CLI executable (pii-remover-cli.exe)...
echo ====================================================================
echo.

pyinstaller ^
    --onefile ^
    --windowed ^
    --name pii-remover-cli ^
    --add-data "tesseract;tesseract" ^
    --add-data "LICENSE;." ^
    --add-data "README.md;." ^
    --collect-all chardet ^
    --collect-all PIL ^
    --collect-all pytesseract ^
    --hidden-import=chardet ^
    --hidden-import=pytesseract ^
    --hidden-import=PIL ^
    main.py

if %errorlevel% neq 0 (
    echo [ERROR] CLI build failed!
    pause
    exit /b 1
)

echo [OK] CLI executable built
move "dist\pii-remover-cli.exe" "dist\pii-remover-cli.exe.tmp" >nul 2>nul

REM Build GUI executable
echo.
echo ====================================================================
echo Building GUI executable (PIIRemover.exe)...
echo ====================================================================
echo.

pyinstaller ^
    --onefile ^
    --windowed ^
    --name PIIRemover ^
    --add-data "tesseract;tesseract" ^
    --add-data "LICENSE;." ^
    --add-data "README.md;." ^
    --collect-all chardet ^
    --collect-all PIL ^
    --collect-all pytesseract ^
    --collect-all tkinter ^
    --hidden-import=chardet ^
    --hidden-import=pytesseract ^
    --hidden-import=PIL ^
    --hidden-import=tkinter ^
    launcher.py

if %errorlevel% neq 0 (
    echo [ERROR] GUI build failed!
    pause
    exit /b 1
)

echo [OK] GUI executable built

REM Restore CLI (dist gets cleared during second build)
if exist "dist\pii-remover-cli.exe.tmp" (
    move "dist\pii-remover-cli.exe.tmp" "dist\pii-remover-cli.exe" >nul 2>nul
)

REM Copy tesseract to dist
echo.
echo Copying Tesseract to dist...
if exist "dist\tesseract" rmdir /s /q dist\tesseract >nul 2>nul
xcopy /E /I /Y "tesseract" "dist\tesseract" >nul 2>nul
echo [OK] Tesseract copied

REM Verify builds
echo.
echo ====================================================================
echo                    BUILD VERIFICATION
echo ====================================================================
echo.

set build_ok=1

if exist "dist\PIIRemover.exe" (
    for /f %%A in ('powershell -Command "(Get-Item 'dist\PIIRemover.exe').Length / 1MB"') do set gui_size=%%A
    echo [OK] PIIRemover.exe created (!gui_size:~0,5! MB^)
) else (
    echo [ERROR] PIIRemover.exe not created!
    set build_ok=0
)

if exist "dist\pii-remover-cli.exe" (
    for /f %%A in ('powershell -Command "(Get-Item 'dist\pii-remover-cli.exe').Length / 1MB"') do set cli_size=%%A
    echo [OK] pii-remover-cli.exe created (!cli_size:~0,5! MB^)
) else (
    echo [ERROR] pii-remover-cli.exe not created!
    set build_ok=0
)

if exist "dist\tesseract\tesseract.exe" (
    echo [OK] Tesseract OCR bundled
) else (
    echo [ERROR] Tesseract not bundled!
    set build_ok=0
)

echo.

if !build_ok! equ 1 (
    echo ====================================================================
    echo                    BUILD SUCCESSFUL!
    echo ====================================================================
    echo.
    echo Both executables are ready in dist/ folder
    echo.
    echo Next steps:
    echo   1. Test the executables with image files
    echo   2. Run BUILD_INSTALLER.bat to create the installer
    echo.
) else (
    echo ====================================================================
    echo                    BUILD FAILED
    echo ====================================================================
    echo.
    echo Check the error messages above.
    echo.
)

pause
