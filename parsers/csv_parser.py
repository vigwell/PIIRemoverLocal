"""CSV file parser."""

import csv
from typing import List, Dict
from parsers.base_parser import BaseParser


class CSVParser(BaseParser):
    """Parser for CSV files."""

    def __init__(self, encoding: str = "utf-8", delimiter: str = ","):
        """Initialize CSV parser."""
        self.encoding = encoding
        self.delimiter = delimiter

    def parse(self, file_path: str) -> List[Dict]:
        """
        Parse CSV file.

        Args:
            file_path: Path to CSV file

        Returns:
            List of dictionaries representing rows
        """
        rows = []
        try:
            with open(file_path, "r", encoding=self.encoding) as f:
                reader = csv.DictReader(f, delimiter=self.delimiter)
                for row in reader:
                    rows.append(row)
        except Exception as e:
            raise IOError(f"Failed to parse CSV file: {e}")
        return rows

    def save(self, data: List[Dict], file_path: str) -> None:
        """
        Save data to CSV file.

        Args:
            data: List of dictionaries
            file_path: Output file path
        """
        if not data:
            return

        try:
            with open(file_path, "w", newline="", encoding=self.encoding) as f:
                writer = csv.DictWriter(f, fieldnames=data[0].keys(), delimiter=self.delimiter)
                writer.writeheader()
                writer.writerows(data)
        except Exception as e:
            raise IOError(f"Failed to save CSV file: {e}")

    def get_text_content(self, data: List[Dict]) -> str:
        """Extract all text from CSV data."""
        text_parts = []
        for row in data:
            for value in row.values():
                if value:
                    text_parts.append(str(value))
        return " ".join(text_parts)
