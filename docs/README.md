# PII Remover - Developer Documentation

## Overview

PII Remover is a Python-based tool designed to detect and remove personally identifiable information (PII) from text and files. This documentation is intended for developers working on the PIIRemoverLocal project.

## Project Structure

```
PIIRemoverLocal/
├── pii/                  # Core PII detection and removal
│   ├── __init__.py
│   ├── detector.py      # PII detection logic
│   └── remover.py       # PII masking/removal logic
├── parsers/             # File format parsers
│   ├── __init__.py
│   ├── base_parser.py   # Abstract base class
│   └── csv_parser.py    # CSV file parser
├── writers/             # File format writers
│   └── __init__.py
├── ui/                  # User interface components
│   └── assets/
├── tests/               # Unit tests
│   ├── __init__.py
│   ├── test_detector.py
│   └── test_remover.py
├── docs/                # Developer documentation
├── build/               # Build artifacts (git-ignored)
├── main.py              # CLI entry point
└── requirements.txt     # Python dependencies
```

## Getting Started

### Prerequisites
- Python 3.8+
- pip (Python package installer)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/vigwell/PIIRemoverLocal.git
cd PIIRemoverLocal
```

2. Install dependencies:
```bash
pip install -r requirements.txt
```

### Running Tests

Execute the test suite:
```bash
python -m pytest tests/
```

Or using unittest:
```bash
python -m unittest discover tests/
```

## Core Modules

### PII Detector (`pii/detector.py`)

The `PIIDetector` class identifies sensitive information in text.

**Features:**
- Email detection
- Phone number detection
- Social Security Number (SSN) detection
- Credit card detection
- IP address detection
- URL detection
- Passport detection
- Custom pattern support

**Usage:**
```python
from pii.detector import PIIDetector, PIIType

detector = PIIDetector()
text = "Contact: john@example.com or call 555-1234"
findings = detector.detect(text)

# Check for specific types
findings = detector.detect(text, pii_types={PIIType.EMAIL, PIIType.PHONE})

# Get summary
summary = detector.get_pii_summary(text)
```

### PII Remover (`pii/remover.py`)

The `PIIRemover` class masks or removes detected PII.

**Masking Strategies:**
- `ASTERISK`: Replace with asterisks (*****)
- `HASH`: Replace with hash symbols (#####)
- `PARTIAL`: Keep first/last 2 chars, mask middle (jo***@example.com)
- Custom: Define your own replacer function

**Usage:**
```python
from pii.remover import PIIRemover, MaskingStrategy

remover = PIIRemover(strategy=MaskingStrategy.ASTERISK)
cleaned_text = remover.remove(original_text, findings)

# Custom replacer
remover.set_custom_replacer("email", lambda x: "[REDACTED_EMAIL]")
```

## CLI Usage

### Detect PII Only
```bash
python main.py input.txt -d
```

### Remove PII with Default Masking
```bash
python main.py input.txt -o output.txt
```

### Specify Masking Strategy
```bash
python main.py input.txt -o output.txt -s partial
```

### Options
- `input_file`: Path to input file (required)
- `-o, --output`: Output file path
- `-s, --strategy`: Masking strategy (asterisk|hash|partial)
- `-d, --detect-only`: Only detect PII, don't remove

## Development Guidelines

### Adding New PII Types

1. Add to `PIIType` enum in `detector.py`
2. Add regex pattern to `PATTERNS` dict
3. Add test case in `test_detector.py`

### Creating Custom Parsers

Extend `BaseParser` from `parsers/base_parser.py`:

```python
from parsers.base_parser import BaseParser

class MyFormatParser(BaseParser):
    def parse(self, file_path):
        # Implementation
        pass

    def save(self, data, file_path):
        # Implementation
        pass
```

### Adding Tests

- Use unittest framework
- Place in `tests/` directory with `test_` prefix
- Run tests regularly during development

## Configuration

Environment variables can be set via `.env` file:
```
DEBUG=true
LOG_LEVEL=INFO
```

## Performance Considerations

- Large files are processed line-by-line where possible
- Regex patterns are compiled once and reused
- Custom patterns should be tested for performance with large datasets

## Security Notes

- Removed PII is permanently replaced; consider keeping original files as backup
- Test masking strategy on sample data before production use
- Log removal operations for audit purposes

## Contributing

1. Create a feature branch
2. Write tests for new functionality
3. Ensure all tests pass
4. Commit with clear messages
5. Push to repository

## Future Enhancements

- [ ] Database parsers (MySQL, PostgreSQL)
- [ ] JSON and XML parsers
- [ ] Excel file support
- [ ] Batch processing capability
- [ ] Web UI interface
- [ ] Configuration file support
- [ ] Advanced custom pattern builder
- [ ] Performance metrics

## Troubleshooting

### Tests Fail
- Ensure all dependencies are installed: `pip install -r requirements.txt`
- Check Python version: `python --version` (should be 3.8+)

### File Encoding Issues
- CSV parser accepts encoding parameter in constructor
- Default is UTF-8

### Pattern Not Matching
- Test regex pattern independently
- Use `re.compile()` and `re.finditer()` for debugging
- Check for escape sequences

## License

See LICENSE file in root directory.
