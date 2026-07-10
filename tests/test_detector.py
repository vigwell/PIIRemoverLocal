"""Tests for PII detector."""

import unittest
from pii.detector import PIIDetector, PIIType


class TestPIIDetector(unittest.TestCase):
    """Test cases for PIIDetector class."""

    def setUp(self):
        """Set up test fixtures."""
        self.detector = PIIDetector()

    def test_detect_email(self):
        """Test email detection."""
        text = "Contact me at john.doe@example.com"
        results = self.detector.detect(text)
        self.assertIn(PIIType.EMAIL, results)
        self.assertEqual(len(results[PIIType.EMAIL]), 1)
        self.assertEqual(results[PIIType.EMAIL][0]["text"], "john.doe@example.com")

    def test_detect_phone(self):
        """Test phone number detection."""
        text = "Call me at 555-123-4567"
        results = self.detector.detect(text)
        self.assertIn(PIIType.PHONE, results)
        self.assertTrue(len(results[PIIType.PHONE]) > 0)

    def test_detect_ip_address(self):
        """Test IP address detection."""
        text = "Server IP is 192.168.1.1"
        results = self.detector.detect(text)
        self.assertIn(PIIType.IP_ADDRESS, results)
        self.assertEqual(results[PIIType.IP_ADDRESS][0]["text"], "192.168.1.1")

    def test_has_pii(self):
        """Test has_pii method."""
        text_with_pii = "Email: test@example.com"
        text_without_pii = "Hello world"

        self.assertTrue(self.detector.has_pii(text_with_pii))
        self.assertFalse(self.detector.has_pii(text_without_pii))

    def test_get_pii_summary(self):
        """Test PII summary generation."""
        text = "Email me at john@example.com or jane@example.com"
        summary = self.detector.get_pii_summary(text)
        self.assertIn("email", summary)
        self.assertEqual(summary["email"], 2)

    def test_empty_text(self):
        """Test with empty text."""
        results = self.detector.detect("")
        self.assertEqual(results, {})

    def test_specific_pii_types(self):
        """Test detecting specific PII types only."""
        text = "Email: john@example.com, Phone: 555-123-4567"
        results = self.detector.detect(text, pii_types={PIIType.EMAIL})
        self.assertIn(PIIType.EMAIL, results)


if __name__ == "__main__":
    unittest.main()
