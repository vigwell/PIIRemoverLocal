"""Test cases for Hebrew and Russian PII detection."""

import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent.parent))

from pii.detector import PIIDetector, PIIType


def test_hebrew_detection():
    """Test Hebrew PII detection."""
    print("\n=== HEBREW PII DETECTION TEST ===\n")
    
    detector = PIIDetector()
    
    hebrew_texts = [
        # Test Hebrew ID (9 digits)
        ("תעודת הזהות שלי היא 123456789", "Hebrew ID number"),
        
        # Test phone numbers
        ("מספר הטלפון: 054-1234567", "Israeli phone number"),
        ("התקשרו אלי ב-02-5555555", "Landline phone"),
        
        # Test email
        ("שלח מייל ל: david.cohen@gmail.com", "Email address"),
        
        # Test addresses (with context keywords)
        ("כתובתי: רחוב ההגנה 25, תל אביב", "Street address"),
        
        # Test bank account
        ("חשבון בנק: 123456-7-89012", "Bank account"),
        
        # Test credit card
        ("כרטיس אשראי: 5234 1234 5678 9012", "Credit card"),
    ]
    
    for text, description in hebrew_texts:
        print(f"Testing: {description}")
        print(f"Text: {text}")
        detections = detector.detect(text)
        
        if detections:
            print(f"Found PII types:")
            for pii_type, findings in detections.items():
                for finding in findings:
                    print(f"  - {pii_type.value}: '{finding['text']}'")
        else:
            print("  No PII detected")
        print()


def test_russian_detection():
    """Test Russian PII detection."""
    print("\n=== RUSSIAN PII DETECTION TEST ===\n")
    
    detector = PIIDetector()
    
    russian_texts = [
        # Test Russian ID/passport
        ("Паспорт: 12 34 567890", "Russian passport"),
        ("Удостоверение личности: 9876543210", "Russian ID"),
        
        # Test phone numbers
        ("Телефон: +7 (495) 123-45-67", "Russian phone number"),
        ("Мобильный: 8-926-123-4567", "Russian mobile"),
        
        # Test email
        ("Email: ivan.petrov@yandex.ru", "Russian email"),
        
        # Test addresses
        ("Адрес: ул. Тверская 15, Москва", "Russian address"),
        
        # Test credit card
        ("Карта: 4111 1111 1111 1111", "Credit card"),
    ]
    
    for text, description in russian_texts:
        print(f"Testing: {description}")
        print(f"Text: {text}")
        detections = detector.detect(text)
        
        if detections:
            print(f"Found PII types:")
            for pii_type, findings in detections.items():
                for finding in findings:
                    print(f"  - {pii_type.value}: '{finding['text']}'")
        else:
            print("  No PII detected")
        print()


def test_multilingual_detection():
    """Test mixed multilingual PII detection."""
    print("\n=== MULTILINGUAL PII DETECTION TEST ===\n")
    
    detector = PIIDetector()
    
    mixed_text = """
    שם: דוד כהן (David Cohen)
    תעודת זהות: 987654321
    Email: david@example.com
    טלפון: 054-9876543
    Паспорт: 98 76 543210
    Телефон: +7-495-1234567
    Адрес: ул. Петровская 42, Санкт-Петербург
    Кредитная карта: 4111 1111 1111 1111
    """
    
    print("Mixed multilingual text:")
    print(mixed_text)
    print("\n--- Detection Results ---\n")
    
    detections = detector.detect(mixed_text)
    summary = detector.get_pii_summary(mixed_text)
    
    print(f"PII Summary: {summary}\n")
    
    for pii_type, findings in detections.items():
        print(f"{pii_type.value.upper()} ({len(findings)} found):")
        for finding in findings:
            print(f"  - '{finding['text']}'")
        print()


def test_language_support():
    """Test OCR language support detection."""
    print("\n=== LANGUAGE SUPPORT TEST ===\n")
    
    detector = PIIDetector()
    
    print(f"OCR Enabled: {detector.enable_ocr}")
    print(f"Hebrew Support Available: {detector.supports_hebrew()}")
    print(f"Russian Support Available: {detector.supports_russian()}")


if __name__ == "__main__":
    test_hebrew_detection()
    test_russian_detection()
    test_multilingual_detection()
    test_language_support()
    
    print("\n" + "="*50)
    print("All tests completed!")
    print("="*50)
