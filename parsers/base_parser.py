"""Base parser class for file format handling."""

from abc import ABC, abstractmethod
from typing import Any, List


class BaseParser(ABC):
    """Abstract base class for file parsers."""

    @abstractmethod
    def parse(self, file_path: str) -> Any:
        """Parse file and return data."""
        pass

    @abstractmethod
    def save(self, data: Any, file_path: str) -> None:
        """Save data to file."""
        pass

    def get_text_content(self, data: Any) -> str:
        """Extract all text from parsed data."""
        return str(data)
