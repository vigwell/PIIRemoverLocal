# Bundled Tesseract Setup Guide

## Overview

Your PIIRemover application now includes a **bundled Tesseract OCR** that doesn't require system-wide installation. This makes distribution and deployment much simpler.

## What's Bundled

```
tesseract/
├── tesseract.exe                 # OCR engine executable
├── *.dll                         # All required dependencies (~40 DLL files)
└── tessdata/
    ├── eng.traineddata          # English language data
    ├── heb.traineddata          # Hebrew language data
    ├── rus.traineddata          # Russian language data
    └── osd.traineddata          # Orientation/script detection
```

**Total size**: ~200-300 MB

## How It Works

The detector automatically detects and uses the bundled Tesseract:

1. **First priority**: Checks for bundled Tesseract at `./tesseract/tesseract.exe`
2. **Second priority**: Uses `TESSERACT_PATH` environment variable (if set)
3. **Third priority**: Searches common Windows installation paths

## Deployment Structure

Your project directory is now configured for distribution:

```
PIIRemoverLocal/
├── main.py
├── requirements.txt
├── pii/
│   ├── detector.py           # Uses bundled Tesseract
│   ├── remover.py
│   └── __init__.py
├── tests/
│   └── test_multilingual.py
├── tesseract/                # BUNDLED - No installation needed!
│   ├── tesseract.exe
│   ├── [DLL files]
│   └── tessdata/
│       ├── eng.traineddata
│       ├── heb.traineddata
│       ├── rus.traineddata
│       └── osd.traineddata
└── [other files]
```

## Installation for End Users

**No additional installation needed!** Users just need:

1. Python 3.7+ installed
2. Project files (including the bundled `tesseract/` folder)
3. Run: `pip install -r requirements.txt`

That's it! No Tesseract installer, no PATH configuration, no language pack downloads.

## Creating Distribution Package

### Option 1: Simple Folder Copy
```powershell
# Copy entire project folder to end user
Copy-Item -Path "PIIRemoverLocal" -Destination "C:\Applications\PIIRemover" -Recurse
```

### Option 2: Zipped Archive
```powershell
Compress-Archive -Path "PIIRemoverLocal" -DestinationPath "PIIRemover.zip"
# Users extract: Expand-Archive -Path PIIRemover.zip
```

### Option 3: PyInstaller Executable
```bash
pip install pyinstaller
pyinstaller --onedir --collect-all pytesseract main.py
# Include tesseract/ folder in dist/main/
```

## Usage Examples

### Command Line (Text File)
```bash
python main.py document.txt -d -l eng,heb,rus
```

### Command Line (Image File)
```bash
python main.py photo.jpg -o cleaned.txt -l eng,heb,rus
```

### Python API
```python
from pii.detector import PIIDetector

detector = PIIDetector()
# Automatically uses bundled Tesseract

# Text detection
detections = detector.detect("טלפון: 054-1234567")

# Image detection
detections = detector.detect_in_image("document.png", languages=['heb'])
```

## Customization

### Adding More Languages

If you need additional languages (Arabic, Chinese, Japanese, etc.):

1. Download training data from: https://github.com/tesseract-ocr/tessdata
2. Save to: `tesseract/tessdata/`
3. Use in commands: `python main.py file.png -l ara,chi_sim,jpn`

### Modifying Tesseract Version

To upgrade to a newer Tesseract version:

1. Install new Tesseract locally
2. Run the bundling script again:
   ```powershell
   powershell -ExecutionPolicy Bypass -File bundle_tesseract.ps1
   ```

## Troubleshooting

### "Tesseract not found" Error
- Verify `tesseract/tesseract.exe` exists
- Check file permissions (should be readable)
- Ensure `tessdata/` folder is present

### Training Data Missing
- Check `tesseract/tessdata/` contains required `.traineddata` files
- Download from: https://github.com/tesseract-ocr/tessdata
- Place in `tessdata/` folder

### "pytesseract not found" Error
- Run: `pip install -r requirements.txt`
- Verify pytesseract is in requirements.txt

### Antivirus False Positives
- Some antivirus software may flag Tesseract DLLs
- Add to whitelist: `tesseract/` folder
- This is normal for bundled executables

## Performance Notes

- **First run**: May cache language data (~500ms)
- **Subsequent runs**: Much faster (~100-200ms per page)
- **Memory usage**: ~100-200 MB with all languages loaded
- **Disk space**: ~300 MB for complete bundle

## File Size Optimization

### Minimal Bundle (English Only)
```bash
# Keep only these files:
tesseract/tesseract.exe (3 MB)
tesseract/tessdata/eng.traineddata (4 MB)
tesseract/tessdata/osd.traineddata (11 MB)
tesseract/*.dll (essential only)
# Total: ~50 MB
```

### Standard Bundle (English + Hebrew + Russian)
```
Total: ~200-300 MB
```

### Full Bundle (All Languages)
```
Total: ~1.5 GB
```

## Verification Script

To verify your bundle is complete:

```powershell
# Run this to check everything
$required = @(
    "tesseract/tesseract.exe",
    "tesseract/tessdata/eng.traineddata",
    "tesseract/tessdata/osd.traineddata"
)

foreach ($file in $required) {
    if (Test-Path $file) {
        Write-Host "✓ $file"
    } else {
        Write-Host "✗ $file - MISSING"
    }
}
```

## Distribution Checklist

- [ ] `tesseract/tesseract.exe` exists
- [ ] `tesseract/tessdata/` folder exists with `.traineddata` files
- [ ] All `.dll` files copied to `tesseract/`
- [ ] `requirements.txt` includes pytesseract and pillow
- [ ] Tested on clean Windows machine without Tesseract installed
- [ ] README.md updated with Tesseract info
- [ ] Source files included (pii/, main.py, etc.)

## Next Steps

1. **Test the bundle**: `python main.py hebrew_sample_input.txt -d`
2. **Test image OCR**: Create test image and run `python main.py test.png -d`
3. **Create installer** (optional): Use PyInstaller or similar
4. **Distribute**: Zip or installer with bundled Tesseract included

## Environment Variable (Optional)

For advanced users who want to override bundled Tesseract:

```bash
# Use system Tesseract instead
set TESSERACT_PATH=C:\Program Files\Tesseract-OCR\tesseract.exe
python main.py input.txt -d
```

## License Note

Tesseract is licensed under Apache 2.0 license. When distributing your application with bundled Tesseract, include the Tesseract license file in your distribution.

See: https://github.com/UB-Mannheim/tesseract for license details.
