"""Tests for PII remover."""

import unittest
from pii.detector import PIIDetector, PIIType
from pii.remover import PIIRemover, MaskingStrategy


class TestPIIRemover(unittest.TestCase):
    """Test cases for PIIRemover class."""

    def setUp(self):
        """Set up test fixtures."""
        self.detector = PIIDetector()
        self.remover = PIIRemover(strategy=MaskingStrategy.ASTERISK)

    def test_remove_with_asterisk(self):
        """Test removal with asterisk masking."""
        text = "Email: john@example.com"
        detections = self.detector.detect(text)
        result = self.remover.remove(text, detections)
        self.assertNotIn("john@example.com", result)
        self.assertIn("*", result)

    def test_remove_with_hash(self):
        """Test removal with hash masking."""
        remover = PIIRemover(strategy=MaskingStrategy.HASH)
        text = "Email: john@example.com"
        detections = self.detector.detect(text)
        result = remover.remove(text, detections)
        self.assertNotIn("john@example.com", result)
        self.assertIn("#", result)

    def test_remove_preserves_text(self):
        """Test that removal preserves surrounding text."""
        text = "Contact: john@example.com today"
        detections = self.detector.detect(text)
        result = self.remover.remove(text, detections)
        self.assertIn("Contact:", result)
        self.assertIn("today", result)

    def test_custom_replacer(self):
        """Test custom replacer function."""
        remover = PIIRemover()
        remover.set_custom_replacer("email", lambda x: "[REDACTED_EMAIL]")

        text = "Email: john@example.com"
        detections = self.detector.detect(text)
        result = remover.remove(text, detections)
        self.assertIn("[REDACTED_EMAIL]", result)

    def test_empty_detections(self):
        """Test with empty detections."""
        text = "Hello world"
        result = self.remover.remove(text, {})
        self.assertEqual(text, result)

    def test_multiple_detections(self):
        """Test removing multiple PII instances."""
        text = "Emails: john@example.com and jane@example.com"
        detections = self.detector.detect(text)
        result = self.remover.remove(text, detections)
        self.assertNotIn("john@example.com", result)
        self.assertNotIn("jane@example.com", result)


if __name__ == "__main__":
    unittest.main()
