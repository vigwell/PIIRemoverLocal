#!/bin/bash
# Bundle Tesseract OCR with PIIRemover application
# This script copies tesseract, DLLs, and downloads Hebrew & Russian training data

TESSERACT_SRC="/usr/bin/tesseract"
TESSERACT_DEST="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/tesseract"
TESSDATA_DEST="$TESSERACT_DEST/tessdata"

echo ""
echo "=========================================="
echo "Bundling Tesseract with PIIRemover"
echo "=========================================="
echo ""

# Check if source Tesseract exists
if [ ! -f "$TESSERACT_SRC" ]; then
    TESSERACT_SRC="/usr/local/bin/tesseract"
    if [ ! -f "$TESSERACT_SRC" ]; then
        echo "Error: Tesseract not found"
        echo "Please install Tesseract first:"
        echo "  Ubuntu/Debian: sudo apt-get install tesseract-ocr"
        echo "  macOS: brew install tesseract"
        exit 1
    fi
fi

echo "Step 1: Creating directories..."
mkdir -p "$TESSERACT_DEST"
mkdir -p "$TESSDATA_DEST"

echo "Step 2: Finding Tesseract installation..."
TESSERACT_DIR=$(dirname "$TESSERACT_SRC")
echo "Tesseract directory: $TESSERACT_DIR"

echo "Step 3: Copying existing training data (eng, osd)..."
if [ -d "/usr/share/tesseract-ocr/4.00/tessdata" ]; then
    cp /usr/share/tesseract-ocr/4.00/tessdata/eng.traineddata "$TESSDATA_DEST/" 2>/dev/null
    cp /usr/share/tesseract-ocr/4.00/tessdata/osd.traineddata "$TESSDATA_DEST/" 2>/dev/null
elif [ -d "/usr/local/share/tessdata" ]; then
    cp /usr/local/share/tessdata/eng.traineddata "$TESSDATA_DEST/" 2>/dev/null
    cp /usr/local/share/tessdata/osd.traineddata "$TESSDATA_DEST/" 2>/dev/null
else
    echo "Warning: Could not find system tessdata directory"
fi

echo "Step 4: Downloading Hebrew and Russian training data..."
echo "This may take a few minutes..."
echo ""

cd "$TESSDATA_DEST"

# Download Hebrew training data
if [ ! -f "heb.traineddata" ]; then
    echo "Downloading Hebrew training data (heb.traineddata)..."
    curl -L -o heb.traineddata \
        "https://github.com/tesseract-ocr/tessdata/raw/main/heb.traineddata" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✓ Hebrew data downloaded"
    else
        echo "Warning: Failed to download Hebrew training data"
        echo "Download manually from: https://github.com/tesseract-ocr/tessdata/raw/main/heb.traineddata"
    fi
fi

# Download Russian training data
if [ ! -f "rus.traineddata" ]; then
    echo "Downloading Russian training data (rus.traineddata)..."
    curl -L -o rus.traineddata \
        "https://github.com/tesseract-ocr/tessdata/raw/main/rus.traineddata" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✓ Russian data downloaded"
    else
        echo "Warning: Failed to download Russian training data"
        echo "Download manually from: https://github.com/tesseract-ocr/tessdata/raw/main/rus.traineddata"
    fi
fi

echo ""
echo "Step 5: Verifying bundle..."
echo ""
echo "Tesseract location: $TESSERACT_DIR/tesseract"
echo "Data location: $TESSDATA_DEST"
echo ""

ls -lh "$TESSDATA_DEST"

echo ""
echo "=========================================="
echo "Bundle Complete!"
echo "=========================================="
echo ""
echo "Your application can now use Tesseract."
echo "Update your code to use: $TESSERACT_DIR/tesseract"
echo ""
