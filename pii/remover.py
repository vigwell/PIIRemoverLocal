"""PII removal module for masking/replacing sensitive information."""

import re
from typing import Dict, Callable, Optional
from enum import Enum


class MaskingStrategy(Enum):
    """Masking strategies for PII replacement."""
    ASTERISK = "asterisk"
    HASH = "hash"
    REPLACEMENT = "replacement"
    PARTIAL = "partial"


class PIIRemover:
    """Removes or masks personally identifiable information."""

    def __init__(self, strategy: MaskingStrategy = MaskingStrategy.ASTERISK):
        """Initialize remover with masking strategy."""
        self.strategy = strategy
        self.custom_replacers: Dict[str, Callable] = {}

    def set_custom_replacer(self, pii_type: str, replacer: Callable[[str], str]):
        """Set custom replacer function for a PII type."""
        self.custom_replacers[pii_type] = replacer

    def _mask_asterisk(self, text: str, start: int, end: int) -> str:
        """Replace text with asterisks."""
        masked_len = max(1, end - start)
        return text[:start] + "*" * masked_len + text[end:]

    def _mask_hash(self, text: str, start: int, end: int) -> str:
        """Replace text with hash symbols."""
        masked_len = max(1, end - start)
        return text[:start] + "#" * masked_len + text[end:]

    def _mask_partial(self, text: str, start: int, end: int) -> str:
        """Keep first/last characters, mask middle."""
        matched = text[start:end]
        if len(matched) <= 4:
            return self._mask_asterisk(text, start, end)

        show_chars = 2
        masked = matched[:show_chars] + "*" * (len(matched) - 2 * show_chars) + matched[-show_chars:]
        return text[:start] + masked + text[end:]

    def remove(self, text: str, pii_findings: Dict) -> str:
        """
        Remove/mask PII from text based on findings.

        Args:
            text: Original text
            pii_findings: Dict from detector with PII locations

        Returns:
            Text with PII masked/removed
        """
        if not pii_findings or not text:
            return text

        matches = []
        for pii_type, findings in pii_findings.items():
            for finding in findings:
                matches.append({
                    "start": finding["start"],
                    "end": finding["end"],
                    "type": finding["type"],
                })

        matches.sort(key=lambda x: x["start"], reverse=True)

        result = text
        for match in matches:
            pii_type = match["type"]

            if pii_type in self.custom_replacers:
                original = result[match["start"]:match["end"]]
                replacement = self.custom_replacers[pii_type](original)
                result = result[:match["start"]] + replacement + result[match["end"]:]
            elif self.strategy == MaskingStrategy.ASTERISK:
                result = self._mask_asterisk(result, match["start"], match["end"])
            elif self.strategy == MaskingStrategy.HASH:
                result = self._mask_hash(result, match["start"], match["end"])
            elif self.strategy == MaskingStrategy.PARTIAL:
                result = self._mask_partial(result, match["start"], match["end"])

        return result

    def remove_by_pattern(self, text: str, pattern: str, replacement: str = "*****") -> str:
        """Remove text matching a regex pattern."""
        return re.sub(pattern, replacement, text)
