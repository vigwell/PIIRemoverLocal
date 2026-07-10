@echo off
REM Installation script for PIIRemover with Hebrew and Russian support on Windows

echo.
echo ==========================================
echo PIIRemover Multi-Language Setup (Windows)
echo ==========================================
echo.

REM Check Python
echo Checking Python installation...
python --version >nul 2>&1
if errorlevel 1 (
    echo Error: Python not found!
    echo Please install Python from https://www.python.org/
    pause
    exit /b 1
)

REM Install dependencies
echo.
echo Installing Python dependencies...
pip install -r requirements.txt

echo.
echo ==========================================
echo Next Steps:
echo ==========================================
echo.
echo 1. Install Tesseract OCR:
echo.
echo    Option A - Using Installer (Recommended):
echo    - Download from: https://github.com/UB-Mannheim/tesseract/wiki
echo    - Run: tesseract-ocr-w64-setup-v5.x.x.exe
echo    - During installation, select:
echo      * English (eng)
echo      * Hebrew (heb)
echo      * Russian (rus)
echo.
echo    Option B - Using Chocolatey:
echo    - Run: choco install tesseract --params="/LangCodes:eng+heb+rus"
echo.
echo 2. Verify Tesseract installation:
echo    - Open PowerShell/Command Prompt
echo    - Run: tesseract --version
echo    - Run: tesseract --list-langs
echo    - Verify output includes: eng, heb, rus
echo.
echo 3. Test the installation:
echo    - Text file: python main.py hebrew_sample_input.txt -d
echo    - Image file: python main.py document.png -d
echo.
echo ==========================================
echo.
pause
