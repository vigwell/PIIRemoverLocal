# PIIRemover - Quick Start Guide (Executable Version)

## ⚡ For Users: No Installation Needed!

You have a standalone executable - just run it directly. **No Python, no setup, no dependencies.**

---

## 🚀 Getting Started (3 Steps)

### Step 1: Download
- Download the `PIIRemover.exe` file
- No installation needed - it's a complete, self-contained application

### Step 2: Run It
**Option A - GUI (Recommended for beginners):**
```
Double-click PIIRemover.exe
```

**Option B - Command Line (for automation):**
```cmd
PIIRemover.exe yourfile.txt --detect-only
PIIRemover.exe yourfile.txt -o cleaned.txt -s asterisk
```

### Step 3: Done!
That's it! Everything works. No Python, no pip, no setup.

---

## 🎯 Using the GUI

1. **Click "📂 Open File"** → Select a text or image file
2. **Click "🔍 Detect PII"** → See what sensitive data was found
3. **Choose Masking:**
   - `****` (Asterisk - hide completely)
   - `####` (Hash - hide completely)
   - `PA***L` (Partial - show first/last letters)
4. **Click "✂️ Remove PII"** → Apply masking
5. **Click "💾 Save"** → Save cleaned file

---

## 💻 Command Line Examples

### Detect PII
```cmd
PIIRemover.exe document.txt --detect-only
```
Shows all PII found, with positions.

### Remove PII (Asterisk)
```cmd
PIIRemover.exe document.txt -o cleaned.txt -s asterisk
```

### Remove PII (Hash)
```cmd
PIIRemover.exe document.txt -o cleaned.txt -s hash
```

### Remove PII (Partial)
```cmd
PIIRemover.exe document.txt -o cleaned.txt -s partial
```

### OCR from Image
```cmd
PIIRemover.exe scan.png -o text.txt
```

### Silent Mode (no status messages)
```cmd
PIIRemover.exe file.txt --quiet -o output.txt
```

---

## 🔍 What Gets Detected?

✓ Email addresses  
✓ Phone numbers  
✓ Social Security Numbers (SSN)  
✓ Credit card numbers  
✓ IP addresses  
✓ URLs  
✓ Passport numbers  
✓ Bank account numbers  
✓ Hebrew ID numbers  
✓ Russian ID numbers  
✓ Custom patterns (you can add more)  

---

## 🖼️ Image Processing

The exe includes **Tesseract OCR** for extracting text from images:

```cmd
REM Extract text from image with English
PIIRemover.exe image.jpg -o output.txt

REM Extract text with Hebrew
PIIRemover.exe image.jpg -l eng,heb -o output.txt

REM Extract text with Russian
PIIRemover.exe image.jpg -l eng,rus -o output.txt
```

Supported languages:
- 🇬🇧 English (eng)
- 🇮🇱 Hebrew (heb)
- 🇷🇺 Russian (rus)

---

## ⚙️ All Options

```
PIIRemover.exe [-h] [-o OUTPUT] [-s {asterisk,hash,partial}] [-d] [-l LANGUAGES] [--no-ocr] [-q] input_file

positional arguments:
  input_file              Input file (text or image)

optional arguments:
  -h, --help              Show help
  -o, --output            Output file
  -s, --strategy          Masking: asterisk, hash, partial (default: asterisk)
  -d, --detect-only       Only detect, don't remove
  -l, --languages         OCR languages: eng,heb,rus (default: eng,heb,rus)
  --no-ocr                Disable OCR for images
  -q, --quiet             Silent mode - no status messages
```

---

## 🔒 Privacy & Security

- ✅ **Completely Offline** - No internet connection needed
- ✅ **All Local** - Processing happens on your computer only
- ✅ **No Cloud** - Nothing is sent anywhere
- ✅ **No Tracking** - No analytics or telemetry
- ✅ **No Installation** - No registry changes, no system modifications

---

## ❓ Troubleshooting

### "File not found"
Make sure you provide the correct file path:
```cmd
REM Full path
PIIRemover.exe C:\Users\YourName\Documents\file.txt

REM Relative path
PIIRemover.exe .\file.txt
```

### "No text extracted from image"
- Image might be empty or text too small
- Try increasing DPI if scanning
- Make sure image is clear and readable

### "No PII detected"
- File might not contain PII
- Try the example files included in the package
- Check that you're using the right language

---

## 📚 Examples

### Example 1: Clean Customer Database
```cmd
REM Detect what PII is in the file
PIIRemover.exe customers.txt --detect-only

REM Remove it with asterisk masking
PIIRemover.exe customers.txt -o customers_clean.txt -s asterisk
```

### Example 2: Process Scan
```cmd
REM Extract text from scanned document
PIIRemover.exe scanned_form.jpg -o extracted.txt

REM Then remove PII from extracted text
PIIRemover.exe extracted.txt -o clean.txt -s partial
```

### Example 3: Batch Process
```cmd
REM Create a batch script (save as process.bat)
@echo off
for %%f in (*.txt) do PIIRemover.exe "%%f" -o "clean_%%f" -s asterisk
```

Then double-click `process.bat` to clean all .txt files.

---

## 🎯 Tips & Best Practices

1. **Always backup original files** before processing
2. **Test on sample data first** - try the strategy on a small file
3. **Verify output** - check the cleaned file makes sense
4. **Use partial masking** for PII that needs partial visibility (like SSN last 4)
5. **Use asterisk or hash** for completely hiding sensitive data

---

## 📞 Support

For issues or questions:
- Check the included documentation files
- Read the detailed guides in the package
- Refer to the examples provided

---

## ✅ That's It!

You now have a powerful PII detection and removal tool that works instantly. Just run it and go!

**No Python. No setup. No dependencies. Just click and work.**

---

*PIIRemover - Copyright © 2026 | Licensed under MIT License*
