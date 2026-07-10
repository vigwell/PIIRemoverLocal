@echo off
REM Bundle Tesseract OCR with PIIRemover application
REM This script copies tesseract.exe, DLLs, and downloads Hebrew & Russian training data

setlocal enabledelayedexpansion

echo.
echo ==========================================
echo Bundling Tesseract with PIIRemover
echo ==========================================
echo.

REM Set paths
set TESSERACT_SRC=C:\Program Files\Tesseract-OCR
set TESSERACT_DEST=%~dp0tesseract
set TESSDATA_DEST=%TESSERACT_DEST%\tessdata

REM Check if source Tesseract exists
if not exist "%TESSERACT_SRC%\tesseract.exe" (
    echo Error: Tesseract not found at %TESSERACT_SRC%
    echo Please install Tesseract first from: https://github.com/UB-Mannheim/tesseract/wiki
    pause
    exit /b 1
)

echo Step 1: Creating directories...
if not exist "%TESSERACT_DEST%" mkdir "%TESSERACT_DEST%"
if not exist "%TESSDATA_DEST%" mkdir "%TESSDATA_DEST%"

echo Step 2: Copying tesseract.exe and required DLLs...
copy "%TESSERACT_SRC%\tesseract.exe" "%TESSERACT_DEST%\" >nul
copy "%TESSERACT_SRC%\libtesseract-5.dll" "%TESSERACT_DEST%\" >nul
copy "%TESSERACT_SRC%\libleptonica-6.dll" "%TESSERACT_DEST%\" >nul

REM Copy all DLL files
echo Copying dependency DLLs...
for %%F in ("%TESSERACT_SRC%\*.dll") do (
    copy "%%F" "%TESSERACT_DEST%\" >nul 2>&1
)

echo Step 3: Copying existing training data (eng, osd)...
copy "%TESSERACT_SRC%\tessdata\eng.traineddata" "%TESSDATA_DEST%\" >nul
copy "%TESSERACT_SRC%\tessdata\osd.traineddata" "%TESSDATA_DEST%\" >nul

echo Step 4: Downloading Hebrew and Russian training data...
echo This may take a few minutes...
echo.

REM Download Hebrew training data
if not exist "%TESSDATA_DEST%\heb.traineddata" (
    echo Downloading Hebrew training data (heb.traineddata)...
    powershell -NoProfile -Command "Invoke-WebRequest -Uri 'https://github.com/tesseract-ocr/tessdata/raw/main/heb.traineddata' -OutFile '%TESSDATA_DEST%\heb.traineddata'" >nul 2>&1
    if exist "%TESSDATA_DEST%\heb.traineddata" (
        echo ✓ Hebrew data downloaded
    ) else (
        echo ⚠ Hebrew data - download failed, get manually from:
        echo   https://github.com/tesseract-ocr/tessdata/raw/main/heb.traineddata
    )
)

REM Download Russian training data
if not exist "%TESSDATA_DEST%\rus.traineddata" (
    echo Downloading Russian training data (rus.traineddata)...
    powershell -NoProfile -Command "Invoke-WebRequest -Uri 'https://github.com/tesseract-ocr/tessdata/raw/main/rus.traineddata' -OutFile '%TESSDATA_DEST%\rus.traineddata'" >nul 2>&1
    if exist "%TESSDATA_DEST%\rus.traineddata" (
        echo ✓ Russian data downloaded
    ) else (
        echo ⚠ Russian data - download failed, get manually from:
        echo   https://github.com/tesseract-ocr/tessdata/raw/main/rus.traineddata
    )
)

echo.
echo Step 5: Verifying bundle...
if exist "%TESSERACT_DEST%\tesseract.exe" (
    echo ✓ tesseract.exe
) else (
    echo ✗ tesseract.exe - MISSING
)

if exist "%TESSDATA_DEST%\eng.traineddata" (
    echo ✓ eng.traineddata
) else (
    echo ✗ eng.traineddata - MISSING
)

if exist "%TESSDATA_DEST%\heb.traineddata" (
    echo ✓ heb.traineddata
) else (
    echo ⚠ heb.traineddata - NOT FOUND
)

if exist "%TESSDATA_DEST%\rus.traineddata" (
    echo ✓ rus.traineddata
) else (
    echo ⚠ rus.traineddata - NOT FOUND
)

if exist "%TESSDATA_DEST%\osd.traineddata" (
    echo ✓ osd.traineddata
) else (
    echo ✗ osd.traineddata - MISSING
)

echo.
echo ==========================================
echo Bundle Summary
echo ==========================================
echo Location: %TESSERACT_DEST%
echo.
dir /s "%TESSERACT_DEST%"
echo.
echo ==========================================
echo Bundle Complete!
echo ==========================================
echo.
echo Your application can now use bundled Tesseract.
echo Update your code to use: .\tesseract\tesseract.exe
echo.
pause
