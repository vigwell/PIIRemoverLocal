#!/bin/bash
# Installation script for PIIRemover with Hebrew and Russian support

echo "=========================================="
echo "PIIRemover Multi-Language Setup"
echo "=========================================="
echo ""

# Check Python
echo "Checking Python installation..."
python --version || { echo "Python not found!"; exit 1; }

# Install dependencies
echo ""
echo "Installing Python dependencies..."
pip install -r requirements.txt

echo ""
echo "=========================================="
echo "Next Steps:"
echo "=========================================="
echo ""
echo "1. For OCR support, you need to install Tesseract:"
echo ""
echo "   Windows (using installer):"
echo "   - Download: https://github.com/UB-Mannheim/tesseract/wiki"
echo "   - Run installer and select: Hebrew (heb), Russian (rus)"
echo ""
echo "   Windows (using Chocolatey):"
echo "   - choco install tesseract --params=\"/LangCodes:eng+heb+rus\""
echo ""
echo "   Linux (Ubuntu/Debian):"
echo "   - sudo apt-get install tesseract-ocr"
echo "   - sudo apt-get install tesseract-ocr-heb tesseract-ocr-rus"
echo ""
echo "   macOS (using Homebrew):"
echo "   - brew install tesseract"
echo "   - brew install tesseract-lang"
echo ""
echo "2. Verify Tesseract installation:"
echo "   tesseract --version"
echo "   tesseract --list-langs"
echo ""
echo "3. Configure Tesseract path (if needed):"
echo "   - Set TESSERACT_PATH environment variable"
echo "   - Or edit .env file"
echo ""
echo "4. Test the installation:"
echo "   - Text: python main.py hebrew_sample_input.txt -d"
echo "   - Image: python main.py document.png -d"
echo ""
echo "=========================================="
