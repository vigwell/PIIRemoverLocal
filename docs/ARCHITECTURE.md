# PII Remover Architecture

## System Design

PII Remover follows a modular architecture with clear separation of concerns:

```
┌─────────────────────────────────────────────────┐
│            CLI / User Interface                 │
│              (main.py)                          │
└────────────────┬────────────────────────────────┘
                 │
        ┌────────┴────────┐
        │                 │
┌───────▼──────┐   ┌──────▼────────┐
│   Detector   │   │   Remover     │
│ (detector.py)│   │ (remover.py)  │
└───────┬──────┘   └──────┬────────┘
        │                 │
        └────────┬────────┘
                 │
        ┌────────▼────────┐
        │ Parsers/Writers │
        │ (csv_parser.py) │
        └────────────────┘
```

## Component Responsibilities

### Detector Module (`pii/detector.py`)
- **Purpose**: Scan text for PII
- **Key Classes**: `PIIDetector`, `PIIType`
- **Responsibilities**:
  - Pattern matching using regex
  - Finding positions of PII in text
  - Generating detection summaries
  - Supporting custom patterns

### Remover Module (`pii/remover.py`)
- **Purpose**: Mask or remove detected PII
- **Key Classes**: `PIIRemover`, `MaskingStrategy`
- **Responsibilities**:
  - Apply masking strategies
  - Handle custom replacers
  - Preserve text structure
  - Support multiple masking methods

### Parser Module (`parsers/base_parser.py`)
- **Purpose**: Abstract file format handling
- **Key Classes**: `BaseParser` (abstract), `CSVParser`
- **Responsibilities**:
  - Parse different file formats
  - Extract text content
  - Save processed data
  - Handle encoding

## Data Flow

### Detection Flow
```
Input Text
    ↓
PIIDetector.detect()
    ├─ Compile patterns
    ├─ Match against patterns
    └─ Collect findings
    ↓
Detection Results (Dict[PIIType, List[Finding]])
    ├─ Type of PII
    ├─ Text matched
    ├─ Position (start, end)
    └─ Metadata
```

### Removal Flow
```
Original Text + Detections
    ↓
PIIRemover.remove()
    ├─ Sort matches (reverse order to preserve positions)
    ├─ Select masking strategy
    │   ├─ ASTERISK: Replace with *
    │   ├─ HASH: Replace with #
    │   ├─ PARTIAL: Show first/last 2 chars
    │   └─ CUSTOM: Apply custom function
    └─ Apply replacements
    ↓
Cleaned Text
```

## Design Patterns

### Strategy Pattern
`MaskingStrategy` enum allows switching between different masking approaches:
```python
remover = PIIRemover(strategy=MaskingStrategy.PARTIAL)
remover = PIIRemover(strategy=MaskingStrategy.ASTERISK)
```

### Template Method Pattern
`BaseParser` defines the interface that all parsers must implement:
```python
class BaseParser(ABC):
    @abstractmethod
    def parse(self, file_path): ...
    @abstractmethod
    def save(self, data, file_path): ...
```

### Custom Replacer Pattern
Allows injecting custom replacement logic:
```python
remover.set_custom_replacer("email", lambda x: "[REDACTED]")
```

## Regex Pattern Structure

All PII patterns follow a consistent format:

```python
{
    PIIType.EMAIL: r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',
    PIIType.PHONE: r'\b(?:\+?1[-.\s]?)?\(?([0-9]{3})\)?...',
    # Pattern: \b...\b (word boundary anchors)
}
```

**Characteristics:**
- Word boundaries (`\b`) to avoid partial matches
- Case-insensitive where appropriate
- Support for common variations
- Tested against real-world data

## Extension Points

### Adding New PII Types
1. Add enum value to `PIIType`
2. Add regex pattern to `PATTERNS` dict
3. Test with sample data

### Adding New Parsers
1. Extend `BaseParser`
2. Implement `parse()` and `save()` methods
3. Implement `get_text_content()` for text extraction

### Custom Detection Logic
```python
detector = PIIDetector(custom_patterns={
    "CUSTOM": r"your_pattern_here"
})
```

## Performance Characteristics

### Time Complexity
- Detection: O(n*m) where n=text length, m=number of patterns
- Removal: O(n) where n=text length (single pass with pre-sorted matches)

### Space Complexity
- Detector: O(p) where p=compiled patterns
- Removal: O(n) for match positions

### Optimization Strategies
1. Pattern caching: Compile once, reuse many times
2. Reverse sorting: Process matches in reverse to preserve positions
3. Early exit: Skip patterns if specific types requested

## Testing Strategy

### Unit Tests
- Test each PII type detection individually
- Test masking strategies separately
- Test edge cases (empty text, no matches)

### Integration Tests
- Full detection + removal pipeline
- Multiple PII types in one text
- Different file formats

### Test Coverage Goals
- Detector: 90%+ coverage
- Remover: 90%+ coverage
- Parsers: 85%+ coverage

## Security Considerations

1. **No Network Calls**: All processing is local
2. **Pattern Validation**: Regex patterns tested for ReDoS
3. **Memory Handling**: Cleaned text doesn't retain original
4. **File Permissions**: Output files respect system permissions
5. **Encoding Safety**: UTF-8 by default, validated on input

## Future Architectural Changes

1. **Async Processing**: Support large file streaming
2. **Plugin System**: Load custom detectors at runtime
3. **Database Support**: Store detection logs
4. **Caching Layer**: Cache repeated scans
5. **API Layer**: REST interface for detection service
