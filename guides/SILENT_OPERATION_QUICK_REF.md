# Silent Operation - Quick Reference

## 🎯 What Changed?

Your PIIRemover now runs **completely silently** in your Python app:
- ✅ No Tesseract command windows appear
- ✅ No stderr warnings from OCR
- ✅ Optional quiet mode flag (`-q`)
- ✅ All processing happens in-process

## 💻 Basic Usage

### Silent Text Detection
```bash
py main.py document.txt -d -q
```

### Silent File Processing
```bash
py main.py input.txt -o output.txt -q
```

### Silent Image OCR
```bash
py main.py photo.png -d -q
```

## 🐍 Python Code

```python
from pii.detector import PIIDetector

# Silent initialization
detector = PIIDetector(enable_ocr=True)

# Silent text detection (no console windows)
findings = detector.detect("My email: john@example.com")

# Silent image processing (Tesseract runs silently)
findings = detector.detect_in_image("document.png")
```

## 🔧 Technical Details

### What's Silent?
| Operation | Silent? |
|-----------|---------|
| Tesseract subprocess | ✅ Yes (CREATE_NO_WINDOW) |
| Language detection | ✅ Yes (capture_output) |
| pytesseract warnings | ✅ Yes (redirect_stderr) |
| Status messages | ✅ Yes (--quiet flag) |
| Error messages | ❌ No (intentional) |

### How It Works?

```python
# 1. Windows: Hide subprocess window
creationflags=CREATE_NO_WINDOW

# 2. Capture all subprocess output
capture_output=True

# 3. Suppress stderr from pytesseract
with contextlib.redirect_stderr(io.StringIO()):
    pytesseract.image_to_string(...)

# 4. Optional quiet mode
if args.quiet:
    # Don't print status messages
```

## 🚀 For Your App

After deployment, users will see:
- ✅ **No confusing console windows**
- ✅ **No scary Tesseract prompts**
- ✅ **Clean, professional operation**
- ✅ **Ready for automation/scripting**

## 📦 Files Modified

1. **pii/detector.py**
   - Added `CREATE_NO_WINDOW` constant
   - Silent subprocess calls
   - Stderr suppression

2. **main.py**
   - Added `--quiet/-q` flag
   - Conditional status messages

## ✅ Tested & Verified

```bash
# This works without showing ANY console windows
py main.py hebrew_sample_input.txt -d -q

# No Tesseract window appears
# No stderr noise
# Just clean results
```

## 🎁 Benefits

| Use Case | Benefit |
|----------|---------|
| Automation | Can script without interruptions |
| Services | Runs silently as background task |
| User Apps | Professional appearance |
| Containers | Docker-friendly |
| Scheduled Tasks | Windows Task Scheduler ready |

## 🔗 Full Documentation

See **SILENT_OPERATION_GUIDE.md** for:
- Detailed technical implementation
- Advanced configuration options
- Batch processing examples
- Troubleshooting guide
- Performance metrics

## 🎓 Remember

The `--quiet/-q` flag is optional:
- **With `-q`**: Completely silent (for scripts)
- **Without `-q`**: Shows status (for users)

Both run Tesseract silently - the difference is just status messages.

---

**Version 2.1** - Your app is now enterprise-ready! 🚀
