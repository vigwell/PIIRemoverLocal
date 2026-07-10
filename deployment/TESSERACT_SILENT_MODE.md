# Tesseract Silent Mode Configuration

## Overview
This document outlines the enhancements made to ensure Tesseract operates completely silently in your Python application, with no console windows or output.

## Changes Made

### 1. **detector.py** - Core OCR Configuration

#### Imports Added
- `contextlib` - for suppressing stdout/stderr
- `io` - for capturing output streams
- Environment variable setup for silent operation

#### Environment Variables
```python
os.environ['TESSDATA_PREFIX'] = os.environ.get('TESSDATA_PREFIX', '')
os.environ['PYTESSERACT_TIMEOUT'] = '60'
os.environ['PYTHONWARNINGS'] = 'ignore'
```

These suppress:
- Tesseract data file warnings
- Pytesseract timeout messages
- Python deprecation/library warnings

#### Enhanced `_configure_tesseract()` Method
- Automatically detects bundled Tesseract location
- Sets `TESSDATA_PREFIX` for tessdata files
- Configures fallback paths (Windows Program Files)
- Sets timeout and warning suppression flags

#### Silent `extract_text_from_image()` Method
Key features:
- **Dual stream suppression**: Captures both stderr and stdout
- **Warning filtering**: Suppresses PIL/Pillow warnings
- **Quiet flag**: Added `--quiet` to pytesseract config
- **Error handling**: Proper exception handling without warnings

```python
with contextlib.redirect_stderr(io.StringIO()), \
     contextlib.redirect_stdout(io.StringIO()):
    import warnings
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        text = pytesseract.image_to_string(
            image,
            lang=lang,
            config='--psm 6 --oem 3 --quiet'
        )
```

#### New `_run_tesseract_silent()` Helper Method
```python
def _run_tesseract_silent(self, args: List[str]) -> str:
    """Run tesseract subprocess silently without showing console windows."""
```

This method:
- Captures subprocess output silently
- Uses `CREATE_NO_WINDOW` flag on Windows (prevents console popup)
- Redirects `stderr=subprocess.DEVNULL` to discard error streams
- Has timeout protection

#### Updated Language Check Methods
`supports_hebrew()` and `supports_russian()`:
- Use the new `_run_tesseract_silent()` method
- Include fallback checks for bundled tessdata files
- No output or exceptions bubble up

### 2. **main.py** - Application-Level Silent Mode

#### Imports Added
```python
import os
import warnings
```

#### Warnings Configuration
```python
warnings.filterwarnings('ignore')
os.environ['PYTHONWARNINGS'] = 'ignore'
```

This suppresses warnings at the application entry point level.

## Tesseract Configuration Priority

The app automatically finds Tesseract in this order:

1. **Bundled Tesseract** (fastest, most reliable)
   - Location: `./tesseract/tesseract.exe`
   - Tessdata: `./tesseract/tessdata/`

2. **Environment Variable**
   - `TESSERACT_PATH` environment variable

3. **Windows Standard Locations**
   - `C:\Program Files\Tesseract-OCR\tesseract.exe`
   - `C:\Program Files (x86)\Tesseract-OCR\tesseract.exe`

## Deployment Instructions

### For Bundled Tesseract
1. Ensure `tesseract/tesseract.exe` is in your deployment package
2. Ensure `tesseract/tessdata/` contains required language files:
   - `eng.traineddata` (English)
   - `heb.traineddata` (Hebrew)
   - `rus.traineddata` (Russian)

### For External Tesseract Installation
1. Install Tesseract-OCR normally on the target system
2. Optionally set `TESSERACT_PATH` environment variable
3. The app will auto-detect from standard Windows locations

### For Docker/Linux Deployment
1. The code works on Linux too (no Windows-specific dependencies)
2. Install tesseract system package:
   ```bash
   apt-get install tesseract-ocr tesseract-ocr-heb tesseract-ocr-rus
   ```
3. The bundled path check will gracefully fail and fallback to system tesseract

## Silent Operation Guarantees

✅ **No console windows pop up** - Uses `CREATE_NO_WINDOW` flag on Windows  
✅ **No stderr/stdout output** - Redirects all streams  
✅ **No warning messages** - Suppresses Python warnings  
✅ **No error output** - Redirects subprocess stderr to DEVNULL  
✅ **Graceful fallbacks** - Silent error handling with fallback checks  

## Testing

Run the test script to verify silent operation:
```bash
python test_silent_tesseract.py
```

Expected output:
- ✓ PASSED messages for all tests
- No unexpected Tesseract/pytesseract output
- No console windows during OCR processing

## Usage Examples

### Command Line - Silent Mode
```bash
python main.py input.png --quiet
```

### Command Line - Verbose (shows status, still no Tesseract output)
```bash
python main.py input.png
```

### Python Code
```python
from pii.detector import PIIDetector

detector = PIIDetector(enable_ocr=True)
# All Tesseract operations will be completely silent
text = detector.extract_text_from_image("image.png", languages=["eng", "heb"])
detections = detector.detect(text)
```

## Troubleshooting

### Tesseract Not Found
- Error message will show, but no popup windows
- Check paths using the priority list above
- Verify tessdata files exist if using bundled version

### OCR Processing Slow
- Uses optimized PSM 6 (assume uniform text block)
- Uses OEM 3 (Legacy + LSTM engine)
- Timeout set to 60 seconds

### Language Support Missing
- Check that tessdata files exist:
  - `tesseract/tessdata/heb.traineddata`
  - `tesseract/tessdata/rus.traineddata`
- `supports_hebrew()` and `supports_russian()` methods check silently

## Environment Variables Reference

| Variable | Value | Purpose |
|----------|-------|---------|
| `TESSDATA_PREFIX` | Path to tessdata folder | Tells Tesseract where language files are |
| `PYTESSERACT_TIMEOUT` | 60 | Tesseract subprocess timeout in seconds |
| `PYTHONWARNINGS` | ignore | Suppress all Python warnings |
| `TESSERACT_PATH` | Path to tesseract.exe | Override Tesseract location |

## Notes

- All changes are backwards compatible
- No breaking changes to existing API
- Existing code will work unchanged
- Silent mode is automatic, no configuration needed
- Tests verify silent operation without Tesseract output
