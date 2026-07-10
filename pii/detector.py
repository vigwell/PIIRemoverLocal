"""PII detection module for identifying sensitive information."""

import re
import os
import sys
import shutil
import subprocess
import contextlib
import io
from typing import List, Dict, Tuple, Set, Optional
from enum import Enum
from pathlib import Path

try:
    from PIL import Image
    import pytesseract
    HAS_OCR = True
except ImportError:
    HAS_OCR = False

# Windows-specific flag to hide console windows
CREATE_NO_WINDOW = 0x08000000 if sys.platform == 'win32' else 0

# Suppress Tesseract/pytesseract warnings
os.environ['TESSDATA_PREFIX'] = os.environ.get('TESSDATA_PREFIX', '')
os.environ['PYTESSERACT_TIMEOUT'] = '60'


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
    HEBREW_ID = "hebrew_id"
    RUSSIAN_ID = "russian_id"
    BANK_ACCOUNT = "bank_account"
    CUSTOM = "custom"


class PIIDetector:
    """Detects personally identifiable information in text using regex and OCR."""

    PATTERNS = {
        # English patterns
        PIIType.EMAIL: r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',
        PIIType.PHONE: r'\b(?:\+?1[-.\s]?)?\(?([0-9]{3})\)?[-.\s]?([0-9]{3})[-.\s]?([0-9]{4})\b|(?:\+?[0-9]{1,3}[-.\s])?(?:\d{2,4}[-.\s]?)?\d{3,4}[-.\s]?\d{3,4}\b',
        PIIType.SSN: r'\b(?!000|666|9\d{2})\d{3}-(?!00)\d{2}-(?!0{4})\d{4}\b',
        PIIType.CREDIT_CARD: r'\b(?:\d{4}[-\s]?){3}\d{4}\b',
        PIIType.IP_ADDRESS: r'\b(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\b',
        PIIType.URL: r'https?://(?:www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b(?:[-a-zA-Z0-9()@:%_\+.~#?&/=]*)',
        PIIType.PASSPORT: r'\b[A-Z]{1,2}\d{6,9}\b',
        # Hebrew patterns
        PIIType.HEBREW_ID: r'\b\d{9}\b',  # Israeli ID (9 digits)
        PIIType.BANK_ACCOUNT: r'\b\d{6,9}[-\s]?\d{1,2}[-\s]?\d{5}\b|\b\d{3,12}\b(?=.*בנק|.*חשבון)',  # Bank account formats
        # Russian patterns
        PIIType.RUSSIAN_ID: r'\b(?:\d{2}\s?){3}\s?\d{6}\b|\b\d{10}\b',  # Russian passport/ID
    }

    def __init__(self, custom_patterns: Dict[str, str] = None, enable_ocr: bool = True):
        """
        Initialize detector with optional custom patterns.
        
        Args:
            custom_patterns: Custom regex patterns to add
            enable_ocr: Enable OCR for image files (requires Tesseract installation)
        """
        self.patterns = self.PATTERNS.copy()
        if custom_patterns:
            self.patterns.update(custom_patterns)
        self.enable_ocr = enable_ocr and HAS_OCR
        self.tesseract_path = None
        self.tesseract_error = None

        # Configure Tesseract path if needed
        if self.enable_ocr:
            self._configure_tesseract()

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

    def _configure_tesseract(self) -> None:
        """
        Locate a Tesseract executable and verify it actually runs before trusting it.

        Just checking Path.exists() is not enough: a bundled tesseract.exe can be
        present on disk yet fail to launch (e.g. a dependent DLL can't be resolved
        from the PyInstaller onefile temp-extraction folder), and pytesseract
        surfaces that failure as the generic "not installed or not in PATH" error
        with no indication of what actually went wrong. Running `--version` against
        every candidate up front turns that silent failure into a clear diagnosis.
        """
        if not HAS_OCR:
            return

        debug = os.getenv('TESSERACT_DEBUG', '').lower() == 'true'

        def log(msg):
            if debug:
                print(f"[DEBUG] {msg}", flush=True)

        candidates = []

        # Priority 1: Bundled Tesseract next to the PyInstaller-extracted app
        # (sys._MEIPASS for --onefile builds; app dir for --onedir / dev runs)
        base_path = Path(getattr(sys, '_MEIPASS', Path(__file__).parent.parent))
        candidates.append(base_path / "tesseract" / "tesseract.exe")

        # Also check next to the actual exe on disk (onedir builds, or if the
        # onefile temp extraction path differs from the exe's own location)
        if getattr(sys, 'frozen', False):
            exe_dir = Path(sys.executable).parent
            candidates.append(exe_dir / "tesseract" / "tesseract.exe")

        # Priority 2: Explicit override via environment variable
        env_path = os.getenv('TESSERACT_PATH')
        if env_path:
            candidates.append(Path(env_path))

        # Priority 3: Common Windows installation paths
        candidates.append(Path(r'C:\Program Files\Tesseract-OCR\tesseract.exe'))
        candidates.append(Path(r'C:\Program Files (x86)\Tesseract-OCR\tesseract.exe'))

        # Priority 4: Whatever is on the system PATH
        which_path = shutil.which('tesseract')
        if which_path:
            candidates.append(Path(which_path))

        log(f"Candidates: {[str(c) for c in candidates]}")

        for candidate in candidates:
            try:
                if not candidate.exists():
                    log(f"Not found: {candidate}")
                    continue
            except OSError:
                continue

            tessdata = candidate.parent / "tessdata"

            # Give the subprocess an env where the candidate's own directory is
            # first on PATH, so its dependent DLLs resolve regardless of the
            # search-order quirks of a onefile temp-extraction folder.
            test_env = os.environ.copy()
            test_env['PATH'] = str(candidate.parent) + os.pathsep + test_env.get('PATH', '')
            if tessdata.exists():
                test_env['TESSDATA_PREFIX'] = str(tessdata)

            try:
                result = subprocess.run(
                    [str(candidate), '--version'],
                    capture_output=True,
                    timeout=10,
                    creationflags=CREATE_NO_WINDOW,
                    env=test_env,
                    cwd=str(candidate.parent),
                )
                output = (result.stdout or b'') + (result.stderr or b'')
                if result.returncode == 0 and b'tesseract' in output.lower():
                    self.tesseract_path = str(candidate)
                    os.environ['PATH'] = test_env['PATH']
                    if 'TESSDATA_PREFIX' in test_env:
                        os.environ['TESSDATA_PREFIX'] = test_env['TESSDATA_PREFIX']
                    pytesseract.pytesseract.pytesseract_cmd = self.tesseract_path
                    log(f"Verified working Tesseract: {self.tesseract_path}")
                    log(f"Version output: {output.decode(errors='ignore')[:200]}")
                    break
                else:
                    log(f"Candidate ran but returned unexpected output/code {result.returncode}: {candidate}")
                    self.tesseract_error = (
                        f"'{candidate}' exited with code {result.returncode}: "
                        f"{output.decode(errors='ignore')[:200]}"
                    )
            except Exception as e:
                log(f"Candidate failed to execute: {candidate} -> {e}")
                self.tesseract_error = f"'{candidate}' failed to execute: {e}"
                continue

        if not self.tesseract_path:
            self.tesseract_error = self.tesseract_error or (
                "No Tesseract executable found in any known location "
                f"(checked: {', '.join(str(c) for c in candidates)})"
            )
            log(f"FAILED to configure Tesseract: {self.tesseract_error}")

        # Environment variables to suppress warnings and logs
        os.environ['PYTHONWARNINGS'] = 'ignore'
        os.environ['PYTESSERACT_TIMEOUT'] = '60'

    def extract_text_from_image(self, image_path: str, languages: List[str] = None) -> str:
        """
        Extract text from image using Tesseract OCR (silently, no console windows).

        Args:
            image_path: Path to image file
            languages: List of language codes (e.g., ['eng', 'heb', 'rus'])

        Returns:
            Extracted text from image
        """
        debug = os.getenv('TESSERACT_DEBUG', '').lower() == 'true'

        if not self.enable_ocr:
            raise RuntimeError("OCR is not enabled. Install pytesseract and tesseract-ocr.")

        if not self.tesseract_path:
            raise RuntimeError(
                "Tesseract OCR executable could not be found or could not run. "
                f"{self.tesseract_error or 'No further details available.'} "
                "Ensure the bundled 'tesseract' folder sits next to the application, "
                "or install Tesseract OCR and set the TESSERACT_PATH environment "
                "variable to its full path."
            )

        if not Path(image_path).exists():
            raise FileNotFoundError(f"Image file not found: {image_path}")

        try:
            if debug:
                print(f"[DEBUG] Opening image: {image_path}")
                print(f"[DEBUG] Tesseract cmd: {pytesseract.pytesseract.pytesseract_cmd}")
                print(f"[DEBUG] TESSDATA_PREFIX: {os.environ.get('TESSDATA_PREFIX', 'NOT SET')}")

            image = Image.open(image_path)
            lang = '+'.join(languages) if languages else 'eng+heb+rus'

            if debug:
                print(f"[DEBUG] Languages: {lang}")
                print(f"[DEBUG] Starting OCR...")

            # Suppress all stderr and stdout from tesseract/pytesseract
            with contextlib.redirect_stderr(io.StringIO()), \
                 contextlib.redirect_stdout(io.StringIO()):
                import warnings
                with warnings.catch_warnings():
                    warnings.simplefilter("ignore")
                    text = pytesseract.image_to_string(
                        image,
                        lang=lang,
                        config='--psm 6 --oem 3 --quiet'  # Add --quiet flag
                    )

            if debug:
                print(f"[DEBUG] OCR completed, extracted {len(text)} characters")

            return text
        except Exception as e:
            if debug:
                print(f"[DEBUG] OCR ERROR: {e}")
                import traceback
                traceback.print_exc()
            raise RuntimeError(f"OCR processing failed: {e}")

    def detect_in_image(self, image_path: str, languages: List[str] = None, 
                       pii_types: Set[PIIType] = None) -> Dict[PIIType, List[Dict]]:
        """
        Detect PII in image file.
        
        Args:
            image_path: Path to image file
            languages: List of language codes
            pii_types: Specific PII types to detect
            
        Returns:
            Dict mapping PII types to list of findings
        """
        text = self.extract_text_from_image(image_path, languages)
        return self.detect(text, pii_types)

    def _run_tesseract_silent(self, args: List[str]) -> str:
        """Run tesseract subprocess silently without showing console windows or output."""
        if not self.tesseract_path:
            return ""
        try:
            result = subprocess.run(
                [self.tesseract_path] + args,
                capture_output=True,
                text=True,
                creationflags=CREATE_NO_WINDOW,
                timeout=10,
                cwd=str(Path(self.tesseract_path).parent),
            )
            return (result.stdout or "") + (result.stderr or "")
        except Exception:
            return ""

    def _tessdata_dir(self) -> Optional[Path]:
        """Directory containing .traineddata files for the configured Tesseract."""
        if not self.tesseract_path:
            return None
        tessdata = Path(self.tesseract_path).parent / "tessdata"
        return tessdata if tessdata.exists() else None

    def supports_hebrew(self) -> bool:
        """Check if Hebrew language support is available (silently)."""
        if not self.enable_ocr or not self.tesseract_path:
            return False
        try:
            output = self._run_tesseract_silent(['--list-langs'])
            if 'heb' in output:
                return True
            tessdata = self._tessdata_dir()
            return bool(tessdata and (tessdata / "heb.traineddata").exists())
        except Exception:
            return False

    def supports_russian(self) -> bool:
        """Check if Russian language support is available (silently)."""
        if not self.enable_ocr or not self.tesseract_path:
            return False
        try:
            output = self._run_tesseract_silent(['--list-langs'])
            if 'rus' in output:
                return True
            tessdata = self._tessdata_dir()
            return bool(tessdata and (tessdata / "rus.traineddata").exists())
        except Exception:
            return False
