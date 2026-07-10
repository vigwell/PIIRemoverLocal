#!/usr/bin/env python3
"""Test script to verify Tesseract runs silently."""

import sys
import io
import contextlib
from pathlib import Path

print("=" * 60)
print("Testing Silent Tesseract Operation")
print("=" * 60)

# Test 1: Import and initialize detector
print("\n[Test 1] Initializing PIIDetector with OCR enabled...")
try:
    from pii.detector import PIIDetector

    # Capture any output
    captured_output = io.StringIO()
    with contextlib.redirect_stdout(captured_output), \
         contextlib.redirect_stderr(captured_output):
        detector = PIIDetector(enable_ocr=True)

    output = captured_output.getvalue()
    if output:
        print(f"❌ FAILED: Unexpected output during initialization:\n{output}")
    else:
        print("✓ PASSED: No output during initialization")

    print(f"  - OCR Enabled: {detector.enable_ocr}")

except Exception as e:
    print(f"❌ FAILED: {e}")
    sys.exit(1)

# Test 2: Check Hebrew support (should be silent)
print("\n[Test 2] Checking Hebrew language support...")
try:
    captured_output = io.StringIO()
    with contextlib.redirect_stdout(captured_output), \
         contextlib.redirect_stderr(captured_output):
        supports_heb = detector.supports_hebrew()

    output = captured_output.getvalue()
    if output:
        print(f"⚠ WARNING: Unexpected output during language check:\n{output}")
    else:
        print("✓ PASSED: No output during language check")

    print(f"  - Hebrew Support: {supports_heb}")

except Exception as e:
    print(f"⚠ WARNING: {e}")

# Test 3: Check Russian support (should be silent)
print("\n[Test 3] Checking Russian language support...")
try:
    captured_output = io.StringIO()
    with contextlib.redirect_stdout(captured_output), \
         contextlib.redirect_stderr(captured_output):
        supports_rus = detector.supports_russian()

    output = captured_output.getvalue()
    if output:
        print(f"⚠ WARNING: Unexpected output during language check:\n{output}")
    else:
        print("✓ PASSED: No output during language check")

    print(f"  - Russian Support: {supports_rus}")

except Exception as e:
    print(f"⚠ WARNING: {e}")

# Test 4: Test with sample image if available
print("\n[Test 4] Testing OCR with sample image (if available)...")
test_images = [
    Path("sample_input.txt"),  # Not an image, skip
]

# Look for actual image files
for ext in ['*.png', '*.jpg', '*.jpeg', '*.bmp', '*.tiff']:
    test_images.extend(Path(".").glob(ext))

if test_images:
    test_image = test_images[0]
    try:
        captured_output = io.StringIO()
        with contextlib.redirect_stdout(captured_output), \
             contextlib.redirect_stderr(captured_output):
            text = detector.extract_text_from_image(str(test_image))

        output = captured_output.getvalue()
        if output:
            print(f"⚠ WARNING: Unexpected output during OCR:\n{output}")
        else:
            print("✓ PASSED: No output during OCR processing")

        print(f"  - Extracted {len(text)} characters from {test_image.name}")
        if len(text) > 0:
            print(f"  - Sample: {text[:50]}...")

    except Exception as e:
        print(f"⚠ WARNING: {e}")
else:
    print("⊘ SKIPPED: No image files found for testing")

# Test 5: Verify environment variables are set
print("\n[Test 5] Checking environment configuration...")
import os
pytesseract_timeout = os.environ.get('PYTESSERACT_TIMEOUT')
python_warnings = os.environ.get('PYTHONWARNINGS')

if pytesseract_timeout:
    print(f"✓ PYTESSERACT_TIMEOUT = {pytesseract_timeout}")
else:
    print("⚠ PYTESSERACT_TIMEOUT not set")

if python_warnings:
    print(f"✓ PYTHONWARNINGS = {python_warnings}")
else:
    print("⚠ PYTHONWARNINGS not set")

print("\n" + "=" * 60)
print("Testing Complete!")
print("=" * 60)
