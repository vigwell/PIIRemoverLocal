"""Enhanced usage examples for PIIRemover with multi-language support."""

# Example 1: Basic Hebrew text processing
# Command:
# python main.py hebrew_sample_input.txt -o hebrew_output.txt -s partial

# Example 2: Detect-only mode with Hebrew
# Command:
# python main.py hebrew_sample_input.txt -d

# Example 3: Process image with Hebrew and Russian support
# Command:
# python main.py document.png -o cleaned_document.txt -l eng,heb,rus

# Example 4: Process image without OCR (text only)
# Command:
# python main.py document.txt -o output.txt --no-ocr

# Example 5: Custom language support for image
# Command:
# python main.py russian_document.png -l rus -s hash -o output.txt


# Python API Examples:

# Example 1: Detect Hebrew PII
from pii.detector import PIIDetector

detector = PIIDetector()
hebrew_text = "תעודת זהות: 123456789, טלפון: 054-1234567"

detections = detector.detect(hebrew_text)
for pii_type, findings in detections.items():
    print(f"{pii_type.value}: {[f['text'] for f in findings]}")


# Example 2: Process image with OCR
if detector.enable_ocr:
    # Detect PII in Hebrew image
    hebrew_image_pii = detector.detect_in_image('hebrew_document.png', languages=['heb'])
    
    # Detect PII in Russian image
    russian_image_pii = detector.detect_in_image('russian_document.png', languages=['rus'])
    
    # Detect PII in mixed language image
    mixed_pii = detector.detect_in_image('mixed_document.png', 
                                        languages=['eng', 'heb', 'rus'])
    
    # Extract text from image
    extracted_text = detector.extract_text_from_image('document.png', 
                                                     languages=['eng', 'heb', 'rus'])
    print(f"Extracted text: {extracted_text}")


# Example 3: Check language support
print(f"Hebrew supported: {detector.supports_hebrew()}")
print(f"Russian supported: {detector.supports_russian()}")


# Example 4: Remove PII with different strategies
from pii.remover import PIIRemover, MaskingStrategy

text = "שם: דוד כהן, טלפון: 054-1234567, דוא\"ל: david@example.com"
remover = PIIRemover(strategy=MaskingStrategy.ASTERISK)

detections = detector.detect(text)
cleaned = remover.remove(text, detections)
print(f"Original: {text}")
print(f"Cleaned:  {cleaned}")


# Example 5: Custom PII patterns
custom_patterns = {
    'israeli_id': r'\b\d{9}\b',
    'russian_passport': r'\b\d{2}\s?\d{2}\s?\d{6}\b',
}

detector_custom = PIIDetector(custom_patterns=custom_patterns)
detections = detector_custom.detect("ID: 123456789, Passport: 98 76 543210")
print(f"Custom pattern detections: {detections}")
