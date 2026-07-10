# Tesseract OCR Setup for Hebrew & Russian Support

## Windows Installation

### Step 1: Install Tesseract OCR Engine

#### Option A: Using Installer (Recommended)
1. Download the Windows installer from: https://github.com/UB-Mannheim/tesseract/wiki
2. Look for the latest release (e.g., `tesseract-ocr-w64-setup-v5.x.x.exe`)
3. Run the installer
4. **Important**: During installation, select additional languages:
   - ✓ Hebrew (heb)
   - ✓ Russian (rus)
   - ✓ English (eng) - usually pre-selected

Default installation path: `C:\Program Files\Tesseract-OCR`

#### Option B: Using Chocolatey
```powershell
choco install tesseract --params="/LangCodes:eng+heb+rus"
```

### Step 2: Verify Installation

```powershell
# Check if tesseract is installed and accessible
tesseract --version

# List installed languages
tesseract --list-langs
```

You should see output including: `heb`, `rus`, `eng`

### Step 3: Configure Python (if Tesseract not in PATH)

If `tesseract` is not recognized, add it to your system PATH or configure it in Python:

Edit your `.env` file or add to environment:
```
TESSERACT_PATH=C:\Program Files\Tesseract-OCR\tesseract.exe
```

Or update Python code:
```python
import pytesseract
pytesseract.pytesseract.pytesseract_cmd = r'C:\Program Files\Tesseract-OCR\tesseract.exe'
```

### Step 4: Verify Training Data

Training data files should be at:
```
C:\Program Files\Tesseract-OCR\tessdata\
```

You should see:
- `eng.traineddata`
- `heb.traineddata`
- `rus.traineddata`
- `osd.traineddata` (for orientation detection)

### Step 5: Install Python Dependency

```powershell
pip install pytesseract pillow
```

## Linux Installation (if applicable)

```bash
# Ubuntu/Debian
sudo apt-get install tesseract-ocr tesseract-ocr-heb tesseract-ocr-rus

# Verify
tesseract --version
tesseract --list-langs
```

## macOS Installation (if applicable)

```bash
# Using Homebrew
brew install tesseract

# Install additional language data
brew install tesseract-lang
```

## Testing OCR Setup

```python
from PIL import Image
import pytesseract

# Test with a Hebrew image
img = Image.open('hebrew_image.png')
text = pytesseract.image_to_string(img, lang='heb')
print(text)
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| "pytesseract not found" | `pip install pytesseract` |
| "Tesseract not found" | Add to PATH or set TESSERACT_PATH environment variable |
| "Language not available" | Reinstall tesseract with specific languages selected |
| "heb.traineddata missing" | Download from tessdata: https://github.com/UB-Mannheim/tesseract/wiki |
| "PIL/Pillow issues" | `pip install --upgrade pillow` |

## References

- Tesseract GitHub: https://github.com/UB-Mannheim/tesseract/wiki
- tessdata Repository: https://github.com/tesseract-ocr/tessdata
- pytesseract: https://github.com/madmaze/pytesseract
