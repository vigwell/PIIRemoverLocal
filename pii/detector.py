"""PII detection module for identifying sensitive information."""

import re
from typing import List, Dict, Tuple, Set
from enum import Enum


class PIIType(Enum):
    """Enumeration of PII types."""
    EMAIL = "email"
    PHONE = "phone"
    SSN = "ssn"
    CREDIT_CARD = "credit_card"
    IP_ADDRESS = "ip_address"
    URL = "url"
    NAME = "name"
    ADDRESS = "address"
    PASSPORT = "passport"
    CUSTOM = "custom"


class PIIDetector:
    """Detects personally identifiable information in text."""

    PATTERNS = {
        PIIType.EMAIL: r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',
        PIIType.PHONE: r'\b(?:\+?1[-.\s]?)?\(?([0-9]{3})\)?[-.\s]?([0-9]{3})[-.\s]?([0-9]{4})\b',
        PIIType.SSN: r'\b(?!000|666|9\d{2})\d{3}-(?!00)\d{2}-(?!0{4})\d{4}\b',
        PIIType.CREDIT_CARD: r'\b(?:\d{4}[-\s]?){3}\d{4}\b',
        PIIType.IP_ADDRESS: r'\b(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\b',
        PIIType.URL: r'https?://(?:www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b(?:[-a-zA-Z0-9()@:%_\+.~#?&/=]*)',
        PIIType.PASSPORT: r'\b[A-Z]{1,2}\d{6,9}\b',
    }

    def __init__(self, custom_patterns: Dict[str, str] = None):
        """Initialize detector with optional custom patterns."""
        self.patterns = self.PATTERNS.copy()
        if custom_patterns:
            self.patterns.update(custom_patterns)

    def detect(self, text: str, pii_types: Set[PIIType] = None) -> Dict[PIIType, List[Dict]]:
        """
        Detect PII in text.

        Args:
            text: Text to scan
            pii_types: Specific PII types to detect (None = all)

        Returns:
            Dict mapping PII types to list of findings with position and matched text
        """
        if not text:
            return {}

        results = {}
        types_to_check = pii_types or set(self.patterns.keys())

        for pii_type in types_to_check:
            if pii_type not in self.patterns:
                continue

            pattern = self.patterns[pii_type]
            matches = re.finditer(pattern, text)
            findings = [
                {
                    "type": pii_type.value,
                    "text": match.group(),
                    "start": match.start(),
                    "end": match.end(),
                }
                for match in matches
            ]
            if findings:
                results[pii_type] = findings

        return results

    def has_pii(self, text: str) -> bool:
        """Check if text contains any PII."""
        return bool(self.detect(text))

    def get_pii_summary(self, text: str) -> Dict[str, int]:
        """Get count of each PII type found."""
        detections = self.detect(text)
        return {pii_type.value: len(findings) for pii_type, findings in detections.items()}
