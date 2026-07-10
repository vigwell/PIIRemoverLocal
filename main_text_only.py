"""Lightweight CLI for text-only PII detection (no OCR)."""

import sys
import os
import argparse
import warnings
import json
from typing import Optional
from pathlib import Path

# Suppress all warnings
warnings.filterwarnings('ignore')
os.environ['PYTHONWARNINGS'] = 'ignore'

from pii.detector import PIIDetector, PIIType
from pii.remover import PIIRemover, MaskingStrategy


def main():
    """Lightweight CLI entry point - text only, no OCR."""
    parser = argparse.ArgumentParser(
        description="PII Remover Text - Fast PII detection for text files only"
    )
    parser.add_argument("input_file", help="Text file to process")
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
        "-j", "--json",
        action="store_true",
        help="Output detection results as JSON"
    )
    parser.add_argument(
        "-q", "--quiet",
        action="store_true",
        help="Suppress status messages"
    )

    args = parser.parse_args()

    # Validate input file exists
    input_path = Path(args.input_file)
    if not input_path.exists():
        print(f"Error: File not found: {args.input_file}", file=sys.stderr)
        sys.exit(1)

    if not input_path.is_file():
        print(f"Error: Not a file: {args.input_file}", file=sys.stderr)
        sys.exit(1)

    try:
        # Read input file
        if not args.quiet:
            print(f"Reading: {args.input_file}", file=sys.stderr)

        text = input_path.read_text(encoding='utf-8', errors='replace')

        # Initialize detector with OCR disabled
        detector = PIIDetector(enable_ocr=False)

        if args.detect_only:
            # Detection mode
            if not args.quiet:
                print("Detecting PII...", file=sys.stderr)

            detections = detector.detect(text)

            if args.json:
                # JSON output
                result = {
                    "file": str(args.input_file),
                    "detections": {}
                }
                for pii_type, findings in detections.items():
                    result["detections"][pii_type.value] = findings
                output = json.dumps(result, indent=2)
            else:
                # Human-readable output
                if not detections:
                    output = "No PII detected."
                else:
                    lines = []
                    for pii_type, findings in detections.items():
                        lines.append(f"\n{pii_type.value.upper()} ({len(findings)} found):")
                        for i, finding in enumerate(findings, 1):
                            lines.append(f"  {i}. {finding['text']}")
                    output = "\n".join(lines)
        else:
            # Removal mode
            if not args.quiet:
                print("Detecting and removing PII...", file=sys.stderr)

            strategy = {
                "asterisk": MaskingStrategy.ASTERISK,
                "hash": MaskingStrategy.HASH,
                "partial": MaskingStrategy.PARTIAL
            }[args.strategy]

            # Detect PII first
            detections = detector.detect(text)

            # Then remove using the findings
            remover = PIIRemover(strategy=strategy)
            output = remover.remove(text, detections)

        # Output result
        if args.output:
            output_path = Path(args.output)
            output_path.write_text(output, encoding='utf-8')
            if not args.quiet:
                print(f"Saved: {args.output}", file=sys.stderr)
        else:
            print(output)

        if not args.quiet:
            print("Done.", file=sys.stderr)

    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
