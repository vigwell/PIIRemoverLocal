# PII Remover API Reference

## PIIDetector

### Class: `PIIDetector`
Located in: `pii/detector.py`

Detects personally identifiable information in text.

#### Constructor
```python
PIIDetector(custom_patterns: Dict[str, str] = None)
```

**Parameters:**
- `custom_patterns` (Dict[str, str], optional): Additional regex patterns for custom PII types

**Example:**
```python
detector = PIIDetector()
detector_with_custom = PIIDetector(custom_patterns={
    "PHONE_ALT": r"\b\d{10}\b"
})
```

#### Methods

##### `detect(text: str, pii_types: Set[PIIType] = None) -> Dict[PIIType, List[Dict]]`

Detect PII in text.

**Parameters:**
- `text` (str): Text to scan
- `pii_types` (Set[PIIType], optional): Specific PII types to detect. If None, detects all configured types.

**Returns:**
Dictionary mapping `PIIType` to list of findings. Each finding contains:
- `type` (str): PII type name
- `text` (str): Matched text
- `start` (int): Start position in text
- `end` (int): End position in text

**Example:**
```python
text = "Email me at john@example.com or call 555-1234"
findings = detector.detect(text)

# Detect specific types only
findings = detector.detect(text, pii_types={PIIType.EMAIL})

# Output:
# {
#   PIIType.EMAIL: [
#     {
#       'type': 'email',
#       'text': 'john@example.com',
#       'start': 13,
#       'end': 30
#     }
#   ],
#   PIIType.PHONE: [...]
# }
```

##### `has_pii(text: str) -> bool`

Check if text contains any PII.

**Returns:** True if any PII found, False otherwise

**Example:**
```python
if detector.has_pii(user_input):
    print("Warning: Input contains PII")
```

##### `get_pii_summary(text: str) -> Dict[str, int]`

Get count of each PII type found.

**Returns:** Dictionary mapping PII type names to count

**Example:**
```python
summary = detector.get_pii_summary(text)
# Output: {'email': 2, 'phone': 1}
```

#### Class Variables

##### `PATTERNS: Dict[PIIType, str]`
Default regex patterns for each PII type:
- EMAIL: Email addresses
- PHONE: US phone numbers
- SSN: Social Security Numbers
- CREDIT_CARD: Credit card numbers
- IP_ADDRESS: IPv4 addresses
- URL: HTTP/HTTPS URLs
- PASSPORT: Passport numbers

---

## PIIRemover

### Class: `PIIRemover`
Located in: `pii/remover.py`

Removes or masks detected PII from text.

#### Constructor
```python
PIIRemover(strategy: MaskingStrategy = MaskingStrategy.ASTERISK)
```

**Parameters:**
- `strategy` (MaskingStrategy): Masking strategy to use

**Example:**
```python
remover = PIIRemover(strategy=MaskingStrategy.PARTIAL)
```

#### Methods

##### `remove(text: str, pii_findings: Dict) -> str`

Remove/mask PII from text.

**Parameters:**
- `text` (str): Original text
- `pii_findings` (Dict): Dictionary from detector with PII locations

**Returns:** Text with PII masked/removed

**Example:**
```python
detector = PIIDetector()
remover = PIIRemover()

text = "Email: john@example.com"
findings = detector.detect(text)
cleaned = remover.remove(text, findings)
# Output: "Email: *******************"
```

##### `set_custom_replacer(pii_type: str, replacer: Callable[[str], str])`

Set custom replacer function for a PII type.

**Parameters:**
- `pii_type` (str): PII type name (e.g., "email")
- `replacer` (Callable): Function that takes matched text and returns replacement

**Example:**
```python
remover.set_custom_replacer("email", lambda x: "[REDACTED_EMAIL]")
remover.set_custom_replacer("ssn", lambda x: f"XXX-XX-{x[-4:]}")
```

##### `remove_by_pattern(text: str, pattern: str, replacement: str = "*****") -> str`

Remove text matching a custom regex pattern.

**Parameters:**
- `text` (str): Text to process
- `pattern` (str): Regex pattern to match
- `replacement` (str): Replacement text (default: "*****")

**Returns:** Text with matched patterns replaced

**Example:**
```python
text = "Phone: 555-1234"
result = remover.remove_by_pattern(text, r'\d{3}-\d{4}', "[PHONE]")
# Output: "Phone: [PHONE]"
```

#### Masking Strategies

##### `MaskingStrategy.ASTERISK`
Replace matched text with asterisks.
```
Original: john@example.com
Result: *******************
```

##### `MaskingStrategy.HASH`
Replace matched text with hash symbols.
```
Original: john@example.com
Result: ###################
```

##### `MaskingStrategy.PARTIAL`
Keep first and last 2 characters, mask middle.
```
Original: john@example.com
Result: jo***@exa*****.com
```

##### Custom Strategy
Define custom replacer function.
```python
remover.set_custom_replacer("email", lambda x: "[EMAIL_REDACTED]")
```

---

## PIIType Enum

### Enum: `PIIType`
Located in: `pii/detector.py`

Enumeration of supported PII types.

**Values:**
- `EMAIL`: Email addresses
- `PHONE`: Phone numbers
- `SSN`: Social Security Numbers
- `CREDIT_CARD`: Credit card numbers
- `IP_ADDRESS`: IPv4 addresses
- `URL`: URLs
- `NAME`: Person names (if enabled)
- `ADDRESS`: Physical addresses (if enabled)
- `PASSPORT`: Passport numbers
- `CUSTOM`: Custom patterns

**Example:**
```python
from pii.detector import PIIType

types_to_detect = {PIIType.EMAIL, PIIType.PHONE}
findings = detector.detect(text, pii_types=types_to_detect)
```

---

## BaseParser

### Abstract Class: `BaseParser`
Located in: `parsers/base_parser.py`

Abstract base class for file format parsers.

#### Methods (Must Implement)

##### `parse(file_path: str) -> Any`
Parse file and return data structure.

##### `save(data: Any, file_path: str) -> None`
Save data to file.

##### `get_text_content(data: Any) -> str`
Extract all text from parsed data.

#### Example Implementation
```python
from parsers.base_parser import BaseParser

class JSONParser(BaseParser):
    def parse(self, file_path):
        with open(file_path, 'r') as f:
            return json.load(f)
    
    def save(self, data, file_path):
        with open(file_path, 'w') as f:
            json.dump(data, f)
    
    def get_text_content(self, data):
        return json.dumps(data)
```

---

## CSVParser

### Class: `CSVParser(BaseParser)`
Located in: `parsers/csv_parser.py`

Parser for CSV files.

#### Constructor
```python
CSVParser(encoding: str = "utf-8", delimiter: str = ",")
```

**Parameters:**
- `encoding` (str): File encoding (default: "utf-8")
- `delimiter` (str): CSV delimiter (default: ",")

#### Methods

##### `parse(file_path: str) -> List[Dict]`
Parse CSV file into list of dictionaries.

**Example:**
```python
parser = CSVParser()
data = parser.parse("data.csv")
# Returns: [{'name': 'John', 'email': 'john@example.com'}, ...]
```

##### `save(data: List[Dict], file_path: str)`
Save list of dictionaries to CSV file.

**Example:**
```python
cleaned_data = [
    {'name': 'John', 'email': '***@***'},
    {'name': 'Jane', 'email': '***@***'},
]
parser.save(cleaned_data, "output.csv")
```

##### `get_text_content(data: List[Dict]) -> str`
Extract all text from CSV data.

---

## Usage Examples

### Basic Detection
```python
from pii.detector import PIIDetector

detector = PIIDetector()
text = "Contact me: john@example.com (555) 123-4567"
findings = detector.detect(text)

for pii_type, matches in findings.items():
    print(f"Found {pii_type.value}: {matches}")
```

### Detection and Removal
```python
from pii.detector import PIIDetector
from pii.remover import PIIRemover, MaskingStrategy

detector = PIIDetector()
remover = PIIRemover(strategy=MaskingStrategy.PARTIAL)

text = "Email: john@example.com"
findings = detector.detect(text)
cleaned = remover.remove(text, findings)
print(cleaned)  # Output: "Email: jo***@exa*****.com"
```

### CSV File Processing
```python
from parsers.csv_parser import CSVParser
from pii.detector import PIIDetector
from pii.remover import PIIRemover

parser = CSVParser()
detector = PIIDetector()
remover = PIIRemover()

# Parse CSV
data = parser.parse("input.csv")

# Process each row
for row in data:
    text = " ".join(str(v) for v in row.values())
    findings = detector.detect(text)
    # Remove PII from text and update row...

# Save cleaned data
parser.save(cleaned_data, "output.csv")
```

### Custom Pattern Detection
```python
detector = PIIDetector(custom_patterns={
    "EMPLOYEE_ID": r"EMP\d{6}"
})

text = "Employee ID: EMP123456"
findings = detector.detect(text)
```

---

## Error Handling

### Common Exceptions

**FileNotFoundError**
```python
try:
    data = parser.parse("nonexistent.csv")
except FileNotFoundError:
    print("File not found")
```

**IOError**
```python
try:
    parser.save(data, "output.csv")
except IOError as e:
    print(f"Failed to save: {e}")
```

---

## Performance Notes

- Detector patterns are compiled once and reused
- Large files should be processed in chunks when possible
- Custom patterns should be tested for performance
- Removal operations use reverse sorting to maintain positions
