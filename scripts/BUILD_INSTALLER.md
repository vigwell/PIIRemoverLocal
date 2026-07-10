# Building the PIIRemover Installer

## Overview

This guide explains how to create a professional Windows installer (MSI-style) for PIIRemover.

Two options are provided:
1. **Inno Setup** (Recommended - Simple & Professional)
2. **WiX Toolset** (Advanced - True MSI)

---

## Option 1: Inno Setup (Recommended) ✅

### Step 1: Download Inno Setup

1. Visit: https://jrsoftware.org/isdl.php
2. Download the latest version (currently 6.2+)
3. Run the installer and complete setup
4. Accept default settings

### Step 2: Build the Installer

**Method A: Using Inno Setup GUI**

1. Open Inno Setup Compiler
2. File → Open → Select `PIIRemover.iss`
3. Click "Compile" button
4. Wait for compilation to complete
5. Find installer in `dist\installer\PIIRemover-Setup-v1.0.0.exe`

**Method B: Using Command Line**

```powershell
cd C:\Program Files (x86)\Inno Setup 6
.\iscc.exe "C:\Path\to\PIIRemover.iss"
```

Or create a batch file:

```batch
@echo off
REM Build PIIRemover Installer
cd /d "%~dp0"
"C:\Program Files (x86)\Inno Setup 6\iscc.exe" PIIRemover.iss
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✓ Installer created successfully!
    echo Location: dist\installer\PIIRemover-Setup-v1.0.0.exe
    pause
) else (
    echo.
    echo ✗ Build failed!
    pause
)
```

### Step 3: Test the Installer

1. Navigate to `dist\installer\`
2. Double-click `PIIRemover-Setup-v1.0.0.exe`
3. Follow the installation wizard
4. Verify:
   - Desktop shortcuts created ✓
   - Start Menu shortcuts created ✓
   - Both exe files present ✓
   - Tesseract bundled ✓
   - Documentation installed ✓

### Step 4: Test Installed Application

1. Click desktop shortcut or Start Menu → PIIRemover
2. GUI should open immediately
3. Test file operations:
   - Open a file
   - Detect PII
   - Remove PII
   - Save cleaned file

### Step 5: Distribute

The installer file is ready:
```
PIIRemover-Setup-v1.0.0.exe (Professional Windows installer)
```

**Size:** ~250-300 MB (compressed)

---

## Option 2: WiX Toolset (Advanced)

### Step 1: Install WiX Toolset

1. Download from: https://github.com/wixtoolset/wix3/releases
2. Download `wix311.exe` or latest version
3. Install and follow setup wizard

### Step 2: Create WiX Config

A WiX script would look like this (advanced setup):

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Wix xmlns="http://schemas.microsoft.com/wix/2006/wi">
    <Product Id="*" Name="PIIRemover" Language="1033" Version="1.0.0.0"
             Manufacturer="Vig S" UpgradeCode="PUT-GUID-HERE">
        <Package InstallerVersion="200" Compressed="yes" />
        <Media Id="1" Cabinet="PIIRemover.cab" EmbedCab="yes" />
        
        <Feature Id="ProductFeature" Title="PIIRemover" Level="1">
            <ComponentRef Id="PIIRemoverComponent" />
            <ComponentRef Id="CLIComponent" />
        </Feature>
    </Product>
</Wix>
```

**This is more complex - use Inno Setup instead.**

---

## Installer Features

The installer includes:

✅ **GUI Application**
- Double-click to launch
- Full PII detection & removal
- Image processing
- All features included

✅ **CLI Application**
- Command-line processing
- Batch automation
- Scripting support

✅ **Tesseract OCR**
- English, Hebrew, Russian support
- Completely bundled
- No additional installation

✅ **Documentation**
- Quick Start Guide
- Usage Examples
- Multilingual Guide
- Feature Overview

✅ **Shortcuts**
- Desktop icon (optional)
- Start Menu shortcuts
- Quick Launch (optional)
- Easy uninstall

✅ **Silent Installation**
```cmd
PIIRemover-Setup-v1.0.0.exe /SILENT /NORESTART
```

✅ **Custom Installation Path**
```cmd
PIIRemover-Setup-v1.0.0.exe /D=C:\CustomPath
```

---

## What Users Get

After installation:

```
C:\Program Files\PIIRemover\
├── PIIRemover.exe          ← GUI (just double-click!)
├── pii-remover-cli.exe     ← CLI
├── tesseract\              ← OCR engine
├── docs\                   ← Documentation
│   ├── QuickStart.md
│   ├── UsageExamples.md
│   └── ...
├── samples\                ← Example files
└── LICENSE
```

**Desktop Shortcut:**
- Users can launch immediately
- No command line needed
- Everything works out-of-the-box

---

## Building in Batch

Create a script to build everything:

**build_installer.bat:**
```batch
@echo off
setlocal enabledelayedexpansion

echo ======================================
echo Building PIIRemover Installer
echo ======================================
echo.

REM Check if Inno Setup is installed
if not exist "C:\Program Files (x86)\Inno Setup 6\iscc.exe" (
    echo Error: Inno Setup not found
    echo Download from: https://jrsoftware.org/isdl.php
    pause
    exit /b 1
)

REM Build installer
echo Building installer...
"C:\Program Files (x86)\Inno Setup 6\iscc.exe" PIIRemover.iss

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✓ Installer created successfully!
    echo.
    echo Location: dist\installer\PIIRemover-Setup-v1.0.0.exe
    echo Size: 250-300 MB
    echo.
    echo Next steps:
    echo 1. Test the installer
    echo 2. Sign the exe (optional)
    echo 3. Upload to distribution channel
    echo.
) else (
    echo.
    echo ✗ Build failed - check errors above
    exit /b 1
)

pause
```

---

## Customization

### Change Installation Directory

Edit `PIIRemover.iss`, line with `DefaultDirName`:
```
DefaultDirName={pf}\MyCustomPath
```

### Change Application Name

Edit `PIIRemover.iss`, line with `AppName`:
```
AppName=My Custom PII Remover
```

### Change Version

Edit `PIIRemover.iss`, line with `AppVersion`:
```
AppVersion=2.0.0
```

### Change Publisher Info

Edit these lines in `PIIRemover.iss`:
```
AppPublisher=Your Company
AppPublisherURL=https://yourwebsite.com
```

### Skip Desktop Icon Creation

Edit `PIIRemover.iss`, find Tasks section:
```
Name: "desktopicon"; ... Flags: unchecked
```

---

## Signing the Installer (Optional but Recommended)

For professional distribution:

1. **Get a Code Signing Certificate**
   - From Comodo, DigiCert, or similar
   - Cost: $50-300/year

2. **Sign the exe:**
```powershell
$cert = Get-ChildItem cert:\CurrentUser\My -CodeSigningCert
Set-AuthenticodeSignature -FilePath "PIIRemover-Setup-v1.0.0.exe" -Certificate $cert
```

Benefits:
- Users don't get "Unknown Publisher" warning
- More trusted
- Professional appearance

---

## Distribution

### GitHub Releases

1. Go to your GitHub repo
2. Create new Release (version 1.0.0)
3. Upload `PIIRemover-Setup-v1.0.0.exe`
4. Add release notes
5. Publish

### Website Download

Host the exe on your website and link to it.

### Direct Distribution

Share the exe file via:
- Email
- Cloud storage
- USB drives
- Network shares

---

## Troubleshooting

### Installer won't compile

- Check paths in `PIIRemover.iss` are correct
- Verify `dist\` folder contains files
- Ensure Inno Setup is properly installed

### Installation fails

- Run as Administrator
- Check disk space (need ~500 MB)
- Disable antivirus temporarily
- Check Windows Event Viewer for errors

### Shortcut won't work

- Verify exe path is correct
- Check file permissions
- Try installing to different folder

### Files missing after installation

- Verify `PIIRemover.iss` includes all files
- Check `dist\tesseract\` is complete
- Recompile installer

---

## Performance

| Metric | Value |
|--------|-------|
| Build time | 1-2 minutes |
| Compressed size | 250-300 MB |
| Installation time | 1-2 minutes |
| Disk space required | 500 MB |
| Download time (10Mbps) | ~3 minutes |

---

## Next Steps

1. ✅ Download Inno Setup
2. ✅ Build the installer using PIIRemover.iss
3. ✅ Test installation on a clean system
4. ✅ Test both exe files work
5. ✅ Sign the installer (optional)
6. ✅ Upload to distribution channel
7. ✅ Share with users!

---

**That's it! Your MSI-style installer is ready for professional distribution.** 🚀
