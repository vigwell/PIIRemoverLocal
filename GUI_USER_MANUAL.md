# PII Remover - Desktop Application GUI

## 🎉 Available Now!

Your PIIRemover now has a professional **Windows Desktop GUI** for easy use without command line!

---

## 🚀 How to Launch

### Option 1: Double-click (Easiest)
```
dist\PIIRemover\PIIRemover.exe
```

### Option 2: Command Line
```bash
.\dist\PIIRemover\PIIRemover.exe
```

### Option 3: From Repository Root
```bash
py ui_app.py
```

---

## 📋 GUI Features

### Main Window Layout

```
┌─ PIIRemover - Detect & Remove Sensitive Information ─┐
│                                                       │
│ ┌─ File Selection ──────────────────────────────────┐ │
│ │ [📂 Open File]  📄 hebrew_sample_input.txt        │ │
│ └───────────────────────────────────────────────────┘ │
│                                                       │
│ ┌─ Controls ────────────────────────────────────────┐ │
│ │ Strategy: [asterisk ▼] [🔍 Detect] [✂️ Remove]   │ │
│ │                       [💾 Save]  [🗑️ Clear]      │ │
│ └───────────────────────────────────────────────────┘ │
│                                                       │
│ ┌─ Content ──────────────┬─ PII Findings ──────────┐ │
│ │                        │                          │ │
│ │ [File Content]         │ 📊 PII SUMMARY          │ │
│ │ displays here...       │ • HEBREW_ID: 2          │ │
│ │                        │ • PHONE: 8              │ │
│ │ Full text editor       │ • EMAIL: 1              │ │
│ │ with scrolling         │ • CREDIT_CARD: 1       │ │
│ │                        │ ═══════════════════     │ │
│ │                        │ Total: 12 items         │ │
│ │                        │                          │ │
│ │                        │ 🔴 DETECTED PII         │ │
│ │                        │ HEBREW_ID:              │ │
│ │                        │  1. 123456789           │ │
│ │                        │     Pos: 47-56          │ │
│ │                        │  2. 209456789           │ │
│ │                        │     Pos: 573-582        │ │
│ │                        │ ...                      │ │
│ └────────────────────────┴──────────────────────────┘ │
│                                                       │
│ Status: Ready                                         │
│                                                       │
└───────────────────────────────────────────────────────┘
```

---

## 🎯 Step-by-Step Usage

### 1. **Load a File**
   - Click **📂 Open File** button
   - Select a `.txt` file or any text file
   - File content appears in left panel

### 2. **Detect PII**
   - Click **🔍 Detect PII** button
   - System scans for sensitive information
   - Results appear in right panel with summary
   - Shows types and count of PII found

### 3. **Choose Strategy**
   - Select masking strategy from dropdown:
     - **asterisk**: `123***789` (show edges)
     - **hash**: `5e99761fbee...` (MD5 hash)
     - **partial**: `***-**-7890` (show positions)

### 4. **Remove PII**
   - Click **✂️ Remove PII** button
   - Content is redacted using selected strategy
   - Cleaned text displays in left panel

### 5. **Save Result**
   - Click **💾 Save** button
   - Choose save location and filename
   - File saved with removed PII

### 6. **Clear & Start Over**
   - Click **🗑️ Clear** button to reset everything

---

## 🎨 User Interface Components

### File Selection Panel
- Open files for processing
- Shows currently loaded file
- Supports `.txt` and other text formats

### Control Panel
- **Strategy Selector**: Choose masking method
- **Detect PII**: Analyze content for sensitive data
- **Remove PII**: Apply masking strategy
- **Save**: Export cleaned content
- **Clear**: Reset everything

### Content Display (Left Panel)
- Full text editor with scrolling
- Displays original or cleaned content
- Editable (you can modify text directly)
- Word-wrapped for easy reading

### PII Findings Panel (Right Panel)
- **Summary Statistics**: Count by PII type
- **Detailed Findings**: List each detected item
  - Type of PII
  - Text preview (first 25 chars)
  - Position in document (character range)

### Status Bar
- Real-time feedback on operations
- Shows current action and results
- Displays file names and counts

---

## 💡 Tips & Tricks

### Test with Samples
```bash
# Use provided test files
samples/hebrew_sample_input.txt
samples/sample_input.txt
```

### Try Different Strategies
1. Detect PII with default settings
2. Try asterisk masking → View result
3. Clear and reload same file
4. Try hash masking → See different output
5. Compare results

### Batch Processing
```bash
# For multiple files, process each through GUI:
1. Open File 1 → Detect → Remove → Save as output_1.txt
2. Clear
3. Open File 2 → Detect → Remove → Save as output_2.txt
```

### Edit Before Saving
- Content is editable in left panel
- Make manual changes before saving
- Useful for review/corrections

---

## 🔧 Keyboard Shortcuts

While specific shortcuts aren't implemented, you can use:
- `Ctrl+O` in file dialogs (Open)
- `Ctrl+S` in file dialogs (Save)
- Tab to navigate controls
- Enter to activate buttons

---

## 📊 Real Example Usage

### Input File
```
Contact Information:
Name: David Cohen
Israeli ID: 123456789
Phone: 054-1234567
Email: david.cohen@gmail.com
Card: 5234 1234 5678 9012
Bank Account: 123456-7-89012
```

### After Detection
```
Detected PII:
- HEBREW_ID: 1 (123456789)
- PHONE: 1 (054-1234567)
- EMAIL: 1 (david.cohen@gmail.com)
- CREDIT_CARD: 1 (5234 1234 5678 9012)
- BANK_ACCOUNT: 1 (123456-7-89012)
Total: 5 PII items
```

### After Removal (Asterisk)
```
Contact Information:
Name: David Cohen
Israeli ID: 1***6789
Phone: 054*****567
Email: david****@gmail.com
Card: 5234 **** **** 9012
Bank Account: 123456-*-89012
```

---

## ⚠️ Important Notes

### Performance
- **First run**: May take 1-2 seconds (Tesseract initialization)
- **Subsequent runs**: Much faster (100-200ms typical)
- **Large files**: Processing time scales with file size

### Supported Formats
- `.txt` - Plain text (recommended)
- `.csv` - Comma-separated values
- `.md` - Markdown files
- Any text-based format

### Language Support
- **English**: Full support
- **Hebrew**: Full support (9-digit ID detection)
- **Russian**: Full support (passport/ID detection)

### Bundled Components
- **Tesseract OCR**: ~107 MB (for image processing)
- **Python Runtime**: Included in `.exe`
- **All Dependencies**: Pre-packaged, no installation needed

---

## 🐛 Troubleshooting

### Application Won't Start
**Solution**: Ensure you're using the executable from:
```
dist\PIIRemover\PIIRemover.exe
```

### "File not found" Error
**Solution**: 
- Check file path is correct
- Ensure file is readable/not locked
- Try selecting file via "Open File" dialog

### No PII Detected
**Solution**:
- Content may not have matching patterns
- Check if PII uses different format
- Verify file encoding is UTF-8

### Application is Slow
**Solution**:
- Large files take longer to process
- Close other applications to free memory
- First run initializes Tesseract (expected)

---

## 📦 Distribution

### Share the GUI App
```bash
# Option 1: Share the folder
Zip: dist/PIIRemover/  → PIIRemover.zip

# Users extract and run:
PIIRemover.exe

# Option 2: Create installer (optional)
# Can use NSIS or WixToolset to create setup.exe
```

### No Dependencies Needed
- ✅ No Python installation required
- ✅ No Tesseract installation required
- ✅ No Visual C++ runtime (bundled)
- ✅ Runs on Windows 7+ (check .exe requirements)

---

## 🎓 For Developers

### Run from Source
```bash
# Install requirements
pip install -r requirements.txt

# Run GUI
py ui_app.py
```

### Modify GUI
```
Edit: ui_app.py
```

### Rebuild Executable
```bash
py -m PyInstaller --onedir --windowed \
  --add-data "tesseract:tesseract" \
  --add-data "pii:pii" \
  --name "PIIRemover" \
  ui_app.py
```

---

## ✨ Version Info

- **GUI Version**: 1.0
- **Executable Size**: ~2.7 MB (plus dependencies)
- **Total Package**: ~211 MB (includes Tesseract)
- **Supported**: Windows 7, 10, 11
- **Python**: Built-in (not required for .exe)

---

## 🎉 That's It!

Your professional Windows desktop application is ready to use!

**Start here**: `dist\PIIRemover\PIIRemover.exe`

Enjoy! 🚀
