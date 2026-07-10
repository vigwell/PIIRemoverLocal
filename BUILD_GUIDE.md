# Complete Build Guide - All Commands

## Quick Reference

```bash
# Build GUI exe with splash screen
.\scripts\BUILD_EXE.bat

# Build GUI exe (PowerShell)
powershell -ExecutionPolicy Bypass -File "scripts\BUILD_EXE.ps1"

# Build installer (MSI)
.\scripts\BUILD_INSTALLER.bat

# Build installer (PowerShell)
powershell -ExecutionPolicy Bypass -File "scripts\BUILD_INSTALLER.ps1"
```

---

## Prerequisites

Before building, ensure you have:

```powershell
# Check Python installation
python --version
# Should be Python 3.8+

# Check Inno Setup installation
"C:\Program Files (x86)\Inno Setup 6\iscc.exe"
# Should exist

# Install/update PyInstaller
pip install --upgrade pyinstaller
```

---

## Option 1: Build Executables (PyInstaller)

### Method A: Using Batch Script (Windows CMD)

```batch
cd C:\Users\vigens\Documents\GitHub\PIIRemoverLocal
.\scripts\BUILD_EXE.bat
```

**What it does:**
- Cleans previous builds
- Builds pii-remover-cli.exe (CLI)
- Builds PIIRemover.exe (GUI with splash screen)
- Bundles Tesseract OCR
- Verifies all files

**Output:**
- `dist\PIIRemover.exe` (128 MB)
- `dist\pii-remover-cli.exe` (123 MB)
- `dist\tesseract\*` (106 MB)

---

### Method B: Using PowerShell Script

```powershell
cd C:\Users\vigens\Documents\GitHub\PIIRemoverLocal
powershell -ExecutionPolicy Bypass -File "scripts\BUILD_EXE.ps1"
```

Same result as batch script, better error messages.

---

### Method C: Manual Build (Direct PyInstaller)

#### Build GUI Exe with Splash Screen

```bash
python -m PyInstaller `
    --onefile `
    --windowed `
    --name PIIRemover `
    --add-data "tesseract;tesseract" `
    --add-data "LICENSE;." `
    --add-data "README.md;." `
    --collect-all chardet `
    --collect-all PIL `
    --collect-all pytesseract `
    --collect-all tkinter `
    --hidden-import=chardet `
    --hidden-import=pytesseract `
    --hidden-import=PIL `
    --hidden-import=tkinter `
    launcher.py
```

#### Build CLI Exe

```bash
python -m PyInstaller `
    --onefile `
    --windowed `
    --name pii-remover-cli `
    --add-data "tesseract;tesseract" `
    --add-data "LICENSE;." `
    --add-data "README.md;." `
    --collect-all chardet `
    --collect-all PIL `
    --collect-all pytesseract `
    --hidden-import=chardet `
    --hidden-import=pytesseract `
    --hidden-import=PIL `
    main.py
```

#### Build Debug Exe (With Console)

```bash
python -m PyInstaller `
    --onefile `
    --console `
    --name PIIRemover-DEBUG `
    --add-data "tesseract;tesseract" `
    --add-data "LICENSE;." `
    --add-data "README.md;." `
    --collect-all chardet `
    --collect-all PIL `
    --collect-all pytesseract `
    --collect-all tkinter `
    --hidden-import=chardet `
    --hidden-import=pytesseract `
    --hidden-import=PIL `
    --hidden-import=tkinter `
    launcher.py
```

---

### After PyInstaller Build

Always copy Tesseract to dist:

```bash
# Copy Tesseract folder to dist
Copy-Item -Recurse "tesseract" "dist\tesseract" -Force
```

Or in Command Prompt:

```batch
xcopy /E /I /Y "tesseract" "dist\tesseract"
```

---

## Option 2: Build Installer (MSI with Inno Setup)

### Method A: Using Batch Script

```batch
cd C:\Users\vigens\Documents\GitHub\PIIRemoverLocal
.\scripts\BUILD_INSTALLER.bat
```

**Requirements:**
- Inno Setup 6+ installed
- Both exe files in `dist\` folder
- Tesseract in `dist\tesseract\`

**Output:**
- `dist\installer\PIIRemover-Setup-v1.0.0.exe` (282 MB)

---

### Method B: Using PowerShell Script

```powershell
cd C:\Users\vigens\Documents\GitHub\PIIRemoverLocal
powershell -ExecutionPolicy Bypass -File "scripts\BUILD_INSTALLER.ps1"
```

---

### Method C: Manual Build (Direct Inno Setup)

```bash
# Verify files exist first
Test-Path "dist\PIIRemover.exe"
Test-Path "dist\pii-remover-cli.exe"
Test-Path "dist\tesseract\tesseract.exe"

# Then compile
"C:\Program Files (x86)\Inno Setup 6\iscc.exe" "PIIRemover.iss"
```

---

## Complete Build Workflow (From Scratch)

### Step 1: Clean Previous Builds

```powershell
Remove-Item -Recurse -Force "build" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "dist" -ErrorAction SilentlyContinue
```

### Step 2: Build Executables

```powershell
.\scripts\BUILD_EXE.bat
```

Or manually:

```powershell
# Install PyInstaller
pip install --upgrade pyinstaller

# Build GUI
python -m PyInstaller --onefile --windowed --name PIIRemover `
    --add-data "tesseract;tesseract" `
    --collect-all chardet --collect-all PIL --collect-all pytesseract `
    --hidden-import=chardet --hidden-import=pytesseract launcher.py

# Build CLI
python -m PyInstaller --onefile --windowed --name pii-remover-cli `
    --add-data "tesseract;tesseract" `
    --collect-all chardet --collect-all PIL --collect-all pytesseract `
    --hidden-import=chardet --hidden-import=pytesseract main.py

# Copy Tesseract
Copy-Item -Recurse "tesseract" "dist\tesseract" -Force
```

### Step 3: Verify Exe Files

```powershell
Test-Path "dist\PIIRemover.exe"           # Should be True
Test-Path "dist\pii-remover-cli.exe"      # Should be True
Test-Path "dist\tesseract\tesseract.exe"  # Should be True
```

### Step 4: Build Installer

```powershell
.\scripts\BUILD_INSTALLER.bat
```

Or manually:

```powershell
"C:\Program Files (x86)\Inno Setup 6\iscc.exe" "PIIRemover.iss"
```

### Step 5: Verify Installer

```powershell
Test-Path "dist\installer\PIIRemover-Setup-v1.0.0.exe"  # Should be True
```

---

## Command-Line Options Explained

### PyInstaller Flags

| Flag | Purpose |
|------|---------|
| `--onefile` | Single exe file (not directory) |
| `--windowed` | No console window |
| `--console` | Shows console window |
| `--name PIIRemover` | Output exe name |
| `--add-data "src;dest"` | Include data files |
| `--collect-all module` | Bundle entire module |
| `--hidden-import=module` | Include hidden imports |
| `--icon=file.ico` | Set exe icon |

### Inno Setup

| Option | Purpose |
|--------|---------|
| `/VERYSILENT` | Silent install (no prompts) |
| `/NORESTART` | Don't restart after install |
| `/D=path` | Custom install directory |

---

## Build Configuration Files

### Exe Configuration: `launcher.py`

```python
# Entry point for GUI with splash screen
# - Shows loading progress
# - Falls back to CLI if tkinter unavailable
# - Status messages in console
```

### Exe Configuration: `main.py`

```python
# Entry point for CLI
# - Command-line processing
# - No GUI needed
```

### Installer Configuration: `PIIRemover.iss`

```ini
; Inno Setup script
; Defines:
; - Installation directory
; - Files to include
; - Shortcuts
; - Uninstaller
; - Post-install actions
```

### Build Scripts: `scripts/BUILD_EXE.bat`

```batch
REM Automated exe build
REM - Checks dependencies
REM - Runs PyInstaller
REM - Verifies output
```

---

## Testing Your Builds

### Test Exe Files

```powershell
# Test GUI with splash screen
.\dist\PIIRemover.exe

# Test CLI
.\dist\pii-remover-cli.exe .\samples\sample_input.txt --detect-only

# Test with debug output
$env:TESSERACT_DEBUG = 'true'
.\dist\PIIRemover-DEBUG.exe
```

### Test Installer

```powershell
# Run installer
.\dist\installer\PIIRemover-Setup-v1.0.0.exe

# Or silent install (testing only)
.\dist\installer\PIIRemover-Setup-v1.0.0.exe /VERYSILENT /D=C:\TestPIIRemover
```

---

## Troubleshooting

### PyInstaller Issues

```
Error: Module not found
Solution: Add to --hidden-import= list

Error: Tesseract not found in exe
Solution: Ensure tesseract\ folder copied to dist/

Error: Large file size
Solution: Normal for bundled Python + all dependencies

Error: Exe won't start
Solution: Run with console to see error: use --console flag
```

### Inno Setup Issues

```
Error: iscc.exe not found
Solution: Install Inno Setup from https://jrsoftware.org/isdl.php

Error: File not found in compiler
Solution: Verify all files exist in correct paths before building

Error: Installation fails
Solution: Run as Administrator, check disk space, disable antivirus
```

---

## Batch Build (All in One)

Create `BUILD_ALL.bat`:

```batch
@echo off
cd /d "%~dp0"

echo Building executables...
call scripts\BUILD_EXE.bat

if %errorlevel% neq 0 (
    echo Build exe failed!
    exit /b 1
)

echo Building installer...
call scripts\BUILD_INSTALLER.bat

if %errorlevel% neq 0 (
    echo Build installer failed!
    exit /b 1
)

echo All builds complete!
echo GUI: dist\PIIRemover.exe
echo CLI: dist\pii-remover-cli.exe
echo Installer: dist\installer\PIIRemover-Setup-v1.0.0.exe
pause
```

Then run: `.\BUILD_ALL.bat`

---

## PowerShell Build (All in One)

Create `BUILD_ALL.ps1`:

```powershell
# Build executables
& "scripts\BUILD_EXE.ps1"
if ($LASTEXITCODE -ne 0) { exit 1 }

# Build installer
& "scripts\BUILD_INSTALLER.ps1"
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "✅ All builds complete!" -ForegroundColor Green
```

Then run:
```powershell
powershell -ExecutionPolicy Bypass -File "BUILD_ALL.ps1"
```

---

## Environment Variables

### For Building

```powershell
# Set Python path (if not in PATH)
$env:PYTHON = "C:\Users\VigenS\AppData\Local\Programs\Python\Python311\python.exe"

# Set PyInstaller path
$env:PYINSTALLER = "path\to\pyinstaller"
```

### For Testing

```powershell
# Enable debug output
$env:TESSERACT_DEBUG = 'true'

# Suppress warnings
$env:PYTHONWARNINGS = 'ignore'

# Set OCR timeout
$env:PYTESSERACT_TIMEOUT = '60'
```

---

## Output Structure After Build

```
dist/
├── PIIRemover.exe              (GUI with splash screen)
├── pii-remover-cli.exe         (CLI tool)
├── PIIRemover-DEBUG.exe        (Debug version with console)
├── tesseract/                  (OCR engine bundled)
│   ├── tesseract.exe
│   ├── *.dll                   (57 DLLs)
│   └── tessdata/               (Language files)
│       ├── eng.traineddata
│       ├── heb.traineddata
│       ├── rus.traineddata
│       └── osd.traineddata
├── installer/
│   └── PIIRemover-Setup-v1.0.0.exe  (Professional installer)
└── (other PyInstaller files)
```

---

## File Sizes Reference

| File | Size | Notes |
|------|------|-------|
| PIIRemover.exe | ~128 MB | GUI with all dependencies |
| pii-remover-cli.exe | ~123 MB | CLI with all dependencies |
| PIIRemover-DEBUG.exe | ~128 MB | Debug version |
| Tesseract folder | ~107 MB | OCR engine + languages |
| Installer | ~282 MB | Compressed everything |

---

## Notes

- All builds include Tesseract OCR bundled
- English, Hebrew, and Russian language support included
- Splash screen with progress bar (GUI only)
- Console shows status messages during startup
- Debug exe helpful for troubleshooting
- Installer is fully automated - zero user setup required

---

## Next Steps

1. **Build exe**: `.\scripts\BUILD_EXE.bat`
2. **Test exe**: `.\dist\PIIRemover.exe`
3. **Build installer**: `.\scripts\BUILD_INSTALLER.bat`
4. **Test installer**: Run `PIIRemover-Setup-v1.0.0.exe`
5. **Distribute**: Share installer exe with users

---

Generated: 2026-07-10  
Version: 1.0.0  
License: MIT
