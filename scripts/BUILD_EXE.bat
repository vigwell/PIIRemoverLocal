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

REM ---------------------------------------------------------------------
REM Locate a working Python interpreter.
REM "python" is frequently NOT on PATH even when Python is installed (the
REM py.exe launcher or a direct install path may be all that's available),
REM so try several fallbacks instead of failing on the first miss.
REM Set PYTHON_EXE beforehand to force a specific interpreter.
REM ---------------------------------------------------------------------
echo [1/6] Locating Python...
echo.

set PYTHON_CMD=

if defined PYTHON_EXE (
    "%PYTHON_EXE%" --version >nul 2>nul
    if !errorlevel! equ 0 set PYTHON_CMD="%PYTHON_EXE%"
)

if not defined PYTHON_CMD (
    py -3 --version >nul 2>nul
    if !errorlevel! equ 0 set PYTHON_CMD=py -3
)

if not defined PYTHON_CMD (
    python --version >nul 2>nul
    if !errorlevel! equ 0 set PYTHON_CMD=python
)

if not defined PYTHON_CMD (
    for %%P in (
        "%LocalAppData%\Programs\Python\Python313\python.exe"
        "%LocalAppData%\Programs\Python\Python312\python.exe"
        "%LocalAppData%\Programs\Python\Python311\python.exe"
        "%LocalAppData%\Programs\Python\Python310\python.exe"
        "%LocalAppData%\Programs\Python\Python39\python.exe"
        "%LocalAppData%\Programs\Python\Python38\python.exe"
        "C:\Python313\python.exe"
        "C:\Python312\python.exe"
        "C:\Python311\python.exe"
        "C:\Python310\python.exe"
    ) do (
        if not defined PYTHON_CMD (
            if exist %%P (
                set PYTHON_CMD="%%~P"
            )
        )
    )
)

if not defined PYTHON_CMD (
    echo [ERROR] Python not found!
    echo.
    echo Tried: py -3 / python / common install locations under
    echo   %%LocalAppData%%\Programs\Python\Python3xx\python.exe
    echo.
    echo Fix options:
    echo   1. Install Python 3.8+ from https://python.org and check
    echo      "Add python.exe to PATH" during setup, OR
    echo   2. Set PYTHON_EXE to your python.exe before running this script:
    echo        set PYTHON_EXE=C:\path\to\python.exe
    echo        scripts\BUILD_EXE.bat
    pause
    exit /b 1
)

echo [OK] Using Python: %PYTHON_CMD%
%PYTHON_CMD% --version
echo [OK] Tesseract folder found

REM Install project dependencies + PyInstaller.
REM Done unconditionally: whichever interpreter was found above may be a
REM different install than the one used last time (e.g. "py -3" resolving
REM to a newer default Python), so it can't be assumed to already have
REM pandas/PIL/pytesseract/chardet/etc. installed.
echo.
echo Installing project dependencies...
%PYTHON_CMD% -m pip install --upgrade -r requirements.txt
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install requirements.txt dependencies!
    pause
    exit /b 1
)

echo Installing/updating PyInstaller...
%PYTHON_CMD% -m pip install --upgrade pyinstaller
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install PyInstaller!
    pause
    exit /b 1
)

REM tkinter ships with the Python interpreter itself (not pip-installable),
REM so verify it's actually present before spending minutes on a build that
REM can only produce a CLI fallback instead of the GUI.
echo.
echo Verifying required modules import correctly...
%PYTHON_CMD% -c "import PIL, pytesseract, chardet, pandas, numpy" 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] One or more required packages failed to import after install!
    echo Run this to see the actual error:
    echo   %PYTHON_CMD% -c "import PIL, pytesseract, chardet, pandas, numpy"
    pause
    exit /b 1
)
%PYTHON_CMD% -c "import tkinter" 2>nul
if %errorlevel% neq 0 (
    echo [WARNING] tkinter is not available for this Python interpreter.
    echo The GUI exe will fall back to CLI mode at runtime.
    echo To fix: reinstall Python from python.org with "tcl/tk and IDLE" checked,
    echo or set PYTHON_EXE to an interpreter that has tkinter.
) else (
    echo [OK] All required modules import correctly
)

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

%PYTHON_CMD% -m PyInstaller ^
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

%PYTHON_CMD% -m PyInstaller ^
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
