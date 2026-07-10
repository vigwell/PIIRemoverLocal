# Sample Data & Test Files

Sample input files and expected outputs for testing PIIRemover.

## Hebrew Language Samples

- **hebrew_sample_input.txt** - Real Hebrew text with various PII types
  - Israeli ID numbers (תעודת זהות)
  - Phone numbers (Hebrew format)
  - Email addresses
  - Bank account numbers
  - Credit card information

### Testing Hebrew Detection
```bash
cd ..
py main.py samples/hebrew_sample_input.txt -d
```

Expected output should detect:
- Hebrew ID numbers (9-digit format)
- Phone numbers
- Email addresses
- Credit cards
- Bank accounts

## English Language Samples

- **sample_input.txt** - English text with PII examples
- **input.txt** - Additional test input

## Sample Outputs

Expected outputs with different masking strategies:

- **sample_output_asterisk.txt** - Asterisk masking results
- **sample_output_hash.txt** - Hash masking results  
- **sample_output_partial.txt** - Partial masking results

### Running Tests

```bash
cd ..

# Test text processing
py main.py samples/sample_input.txt -d

# Test with different strategies
py main.py samples/input.txt -o samples/output.txt -s asterisk
py main.py samples/input.txt -o samples/output.txt -s hash
py main.py samples/input.txt -o samples/output.txt -s partial
```

## Test Images

- **test_image.png** - Sample image for OCR testing

### Testing Image Processing
```bash
cd ..
py main.py samples/test_image.png -d
```

## Test Data Characteristics

| File | Type | Language | PII Types |
|------|------|----------|-----------|
| hebrew_sample_input.txt | Text | Hebrew | IDs, Phones, Email, Cards, Bank |
| sample_input.txt | Text | English | Email, Phone, SSN, Cards |
| test_image.png | Image | Mixed | Email, Phone |

## Creating Custom Test Files

```bash
# With your own PII patterns
echo "My email: test@example.com" > samples/custom.txt
echo "Phone: 555-1234567" >> samples/custom.txt

# Test it
py main.py samples/custom.txt -d
```

## Note

All files in this folder are for testing purposes and contain realistic but synthetic PII patterns. Use them to verify PIIRemover functionality.
