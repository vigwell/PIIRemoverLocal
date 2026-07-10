"""Main entry point for PII Remover application."""

import sys
import argparse
from typing import Optional
from pii.detector import PIIDetector, PIIType
from pii.remover import PIIRemover, MaskingStrategy


def main():
    """Main CLI entry point."""
    parser = argparse.ArgumentParser(
        description="PII Remover - Detect and remove sensitive information from files"
    )
    parser.add_argument("input_file", help="Input file to process")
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

    args = parser.parse_args()

    try:
        detector = PIIDetector()
        remover = PIIRemover(strategy=MaskingStrategy(args.strategy))

        with open(args.input_file, "r", encoding="utf-8") as f:
            content = f.read()

        detections = detector.detect(content)

        if args.detect_only:
            summary = detector.get_pii_summary(content)
            print(f"PII Summary: {summary}")
            for pii_type, findings in detections.items():
                print(f"\n{pii_type.value.upper()}:")
                for finding in findings:
                    print(f"  - {finding['text']} at position {finding['start']}-{finding['end']}")
        else:
            cleaned_content = remover.remove(content, detections)

            if args.output:
                with open(args.output, "w", encoding="utf-8") as f:
                    f.write(cleaned_content)
                print(f"Cleaned file saved to: {args.output}")
            else:
                print(cleaned_content)

    except FileNotFoundError:
        print(f"Error: File '{args.input_file}' not found", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
