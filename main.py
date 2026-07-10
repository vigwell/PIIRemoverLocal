"""Main entry point for PII Remover application."""

import sys
import os
import argparse
import warnings
from typing import Optional
from pathlib import Path

# Suppress all warnings and set environment for silent OCR operation
warnings.filterwarnings('ignore')
os.environ['PYTHONWARNINGS'] = 'ignore'

from pii.detector import PIIDetector, PIIType
from pii.remover import PIIRemover, MaskingStrategy


def main():
    """Main CLI entry point."""
    parser = argparse.ArgumentParser(
        description="PII Remover - Detect and remove sensitive information from files"
    )
    parser.add_argument("input_file", help="Input file to process (text or image)")
    parser.add_argument(
        "-o", "--output",
        help="Output file (if not specified, prints to stdout)"
    )
    parser.add_argument(
        "-s", "--strategy",
        choices=["asterisk", "hash", "partial"],
        default="asterisk",
        help="Masking strategy (default: asterisk)"
    )
    parser.add_argument(
        "-d", "--detect-only",
        action="store_true",
        help="Only detect PII, don't remove"
    )
    parser.add_argument(
        "-l", "--languages",
        default="eng,heb,rus",
        help="OCR languages for image processing (comma-separated, e.g., 'eng,heb,rus')"
    )
    parser.add_argument(
        "--no-ocr",
        action="store_true",
        help="Disable OCR processing for images"
    )
    parser.add_argument(
        "-q", "--quiet",
        action="store_true",
        help="Silent mode - suppress all status messages"
    )

    args = parser.parse_args()

    try:
        detector = PIIDetector(enable_ocr=not args.no_ocr)
        remover = PIIRemover(strategy=MaskingStrategy(args.strategy))
        
        input_path = Path(args.input_file)
        
        if not input_path.exists():
            print(f"Error: File '{args.input_file}' not found", file=sys.stderr)
            sys.exit(1)
        
        # Check if input is an image
        image_extensions = {'.png', '.jpg', '.jpeg', '.bmp', '.tiff', '.gif'}
        is_image = input_path.suffix.lower() in image_extensions
        
        if is_image:
            if args.no_ocr:
                print("Error: Image file provided but OCR is disabled. Remove --no-ocr flag.", file=sys.stderr)
                sys.exit(1)
            if not detector.enable_ocr:
                print("Error: OCR not available. Install pytesseract and tesseract-ocr.", file=sys.stderr)
                sys.exit(1)
            
            # Process image with OCR
            languages = [l.strip() for l in args.languages.split(',')]
            if not args.quiet:
                print(f"Processing image with OCR (languages: {', '.join(languages)})...", file=sys.stderr)
            detections = detector.detect_in_image(args.input_file, languages=languages)
            extracted_text = detector.extract_text_from_image(args.input_file, languages=languages)
            content = extracted_text
        else:
            # Process text file
            with open(args.input_file, "r", encoding="utf-8") as f:
                content = f.read()
            detections = detector.detect(content)

        if args.detect_only:
            summary = detector.get_pii_summary(content)
            if not args.quiet:
                print(f"PII Summary: {summary}")
            for pii_type, findings in detections.items():
                print(f"{pii_type.value.upper()}:")
                for finding in findings:
                    print(f"  - {finding['text']} at position {finding['start']}-{finding['end']}")
        else:
            cleaned_content = remover.remove(content, detections)

            if args.output:
                with open(args.output, "w", encoding="utf-8") as f:
                    f.write(cleaned_content)
                if not args.quiet:
                    print(f"Cleaned file saved to: {args.output}")
            else:
                print(cleaned_content)

    except FileNotFoundError as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
