# PII Remover

A Python tool to detect and remove personally identifiable information (PII) from text and files.

## Features

- **Multiple PII Detection Types**
  - Email addresses
  - Phone numbers
  - Social Security Numbers (SSN)
  - Credit card numbers
  - IP addresses
  - URLs
  - Passport numbers
  - Custom patterns

- **Multiple Masking Strategies**
  - Asterisk masking (`*****`)
  - Hash masking (`#####`)
  - Partial masking (`jo***@exa*****.com`)
  - Custom replacers

- **File Format Support**
  - Plain text
  - CSV files
  - Extensible parser architecture

- **Easy to Use**
  - Simple CLI interface
  - Programmatic API
  - Configurable detection

## Quick Start

### Installation

```bash
# Clone the repository
git clone https://github.com/vigwell/PIIRemoverLocal.git
cd PIIRemoverLocal

# Install dependencies
pip install -r requirements.txt
```

### Command Line Usage

```bash
# Detect PII only
python main.py input.txt -d

# Remove PII with asterisk masking (default)
python main.py input.txt -o output.txt

# Use partial masking
python main.py input.txt -o output.txt -s partial

# Use hash masking
python main.py input.txt -o output.txt -s hash
```

### Programmatic Usage

```python
from pii.detector import PIIDetector
from pii.remover import PIIRemover, MaskingStrategy

# Initialize
detector = PIIDetector()
remover = PIIRemover(strategy=MaskingStrategy.PARTIAL)

# Detect PII
text = "Email: john@example.com, Phone: 555-1234"
findings = detector.detect(text)

# Remove PII
cleaned_text = remover.remove(text, findings)
print(cleaned_text)
```

## Project Structure

```
PIIRemoverLocal/
├── guides/                 # User guides and tutorials
│   ├── QUICK_START.md
│   ├── USAGE_EXAMPLES.md
│   ├── SILENT_OPERATION_GUIDE.md
│   └── MULTILINGUAL_GUIDE.md
├── deployment/             # Deployment & distribution docs
│   ├── DISTRIBUTION_README.md
│   ├── BUNDLED_TESSERACT_GUIDE.md
│   ├── IMPLEMENTATION_SUMMARY.md
│   └── FINAL_CHECKLIST.md
├── docs/                   # Developer documentation
│   ├── API.md
│   ├── ARCHITECTURE.md
│   └── README.md
├── pii/                    # Core detection and removal logic
├── parsers/                # File format parsers
├── writers/                # File format writers
├── tests/                  # Unit tests
├── tesseract/              # Bundled OCR engine
├── main.py                 # CLI entry point
├── requirements.txt        # Python dependencies
├── setup.py                # Package setup
└── pyproject.toml          # Project configuration
```

## Documentation

### User Guides & Tutorials
- **[guides/](guides/)** - User guides and tutorials
  - [Quick Start](guides/QUICK_START.md) - Get started in 3 steps
  - [Usage Examples](guides/USAGE_EXAMPLES.md) - Code examples and CLI usage
  - [Silent Operation Guide](guides/SILENT_OPERATION_GUIDE.md) - Detailed silent execution
  - [Multilingual Support](guides/MULTILINGUAL_GUIDE.md) - Hebrew, Russian, and multi-language

### Deployment & Distribution
- **[deployment/](deployment/)** - Packaging and distribution documentation
  - [Distribution README](deployment/DISTRIBUTION_README.md) - End-user guide
  - [Bundled Tesseract](deployment/BUNDLED_TESSERACT_GUIDE.md) - OCR bundling details
  - [Implementation Summary](deployment/IMPLEMENTATION_SUMMARY.md) - Technical overview
  - [Final Checklist](deployment/FINAL_CHECKLIST.md) - Quality assurance (50+ items)

### Developer Documentation
- [Developer Guide](docs/README.md) - Getting started and architecture overview
- [API Reference](docs/API.md) - Detailed API documentation
- [Architecture](docs/ARCHITECTURE.md) - System design and patterns

## Testing

Run the test suite:

```bash
# Using pytest
python -m pytest tests/ -v

# Using unittest
python -m unittest discover tests/ -v
```

## Requirements

- Python 3.8+
- pandas >= 2.0.0
- numpy >= 1.24.0
- python-dotenv >= 1.0.0
- pyyaml >= 6.0
- regex >= 2023.0.0

## Usage Examples

### Detect All PII Types

```python
from pii.detector import PIIDetector

detector = PIIDetector()
text = """
Contact Information:
- Email: john.doe@example.com
- Phone: (555) 123-4567
- Website: https://example.com
- Server: 192.168.1.1
"""

findings = detector.detect(text)
summary = detector.get_pii_summary(text)
print(summary)  # {'email': 1, 'phone': 1, 'url': 1, 'ip_address': 1}
```

### Custom Masking

```python
from pii.remover import PIIRemover

remover = PIIRemover()
remover.set_custom_replacer("email", lambda x: "[REDACTED_EMAIL]")
remover.set_custom_replacer("ssn", lambda x: f"XXX-XX-{x[-4:]}")

# Now use the custom replacers
cleaned = remover.remove(text, findings)
```

### Process CSV Files

```python
from parsers.csv_parser import CSVParser
from pii.detector import PIIDetector
from pii.remover import PIIRemover

parser = CSVParser()
detector = PIIDetector()
remover = PIIRemover()

# Read
data = parser.parse("customers.csv")

# Process - manually clean each row
for row in data:
    row_text = " ".join(str(v) for v in row.values())
    findings = detector.detect(row_text)
    # Apply cleaning to fields...

# Write
parser.save(cleaned_data, "customers_cleaned.csv")
```

## CLI Options

```
usage: main.py [-h] [-o OUTPUT] [-s {asterisk,hash,partial}] [-d] input_file

positional arguments:
  input_file            Input file to process

optional arguments:
  -h, --help            Show help message
  -o, --output OUTPUT   Output file (if not specified, prints to stdout)
  -s, --strategy {asterisk,hash,partial}
                        Masking strategy (default: asterisk)
  -d, --detect-only     Only detect PII, don't remove
```

## Performance

- Detection: O(n*m) where n=text length, m=number of patterns
- Removal: O(n) where n=text length
- Suitable for files up to 10MB with standard hardware

## Security Notes

⚠️ **Important Considerations**

1. **Original File Backup**: Keep backups of original files before processing
2. **Testing**: Test masking strategy on sample data first
3. **Audit Trail**: Log all PII removal operations
4. **File Permissions**: Ensure output files have appropriate access controls
5. **Encoding**: Verify file encoding before processing

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for new functionality
4. Ensure all tests pass
5. Commit with clear messages
6. Push to your fork
7. Open a Pull Request

## Roadmap

- [ ] JSON and XML parser support
- [ ] Excel/spreadsheet support
- [ ] Database integration
- [ ] Web API endpoint
- [ ] Web UI dashboard
- [ ] Batch processing improvements
- [ ] Performance optimization
- [ ] Advanced pattern builder

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Author

**Vig S** - VigenS@elad.co.il

## Support

For issues, questions, or suggestions, please [open an issue](https://github.com/vigwell/PIIRemoverLocal/issues) on GitHub.

---

**Note**: This tool is designed for data privacy and security. Always ensure you have proper authorization before processing any data, and follow your organization's data handling policies.
