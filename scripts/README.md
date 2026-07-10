# Scripts & Automation

Bundling, installation, and automation scripts for PIIRemover.

## Bundling Scripts

Bundle Tesseract OCR with your application for distribution without external dependencies.

- **bundle_tesseract.ps1** - PowerShell script (Windows)
  ```powershell
  powershell -ExecutionPolicy Bypass -File bundle_tesseract.ps1
  ```

- **bundle_tesseract.bat** - Batch script (Windows)
  ```bash
  bundle_tesseract.bat
  ```

- **bundle_tesseract.sh** - Shell script (Linux/macOS)
  ```bash
  bash bundle_tesseract.sh
  ```

## Installation Scripts

Automated installation of dependencies.

- **install.bat** - Windows installation
  ```bash
  install.bat
  ```

- **install.sh** - Linux/macOS installation
  ```bash
  bash install.sh
  ```

## Manual Setup

### Windows (PowerShell)
```powershell
# Install Python packages
pip install -r ..\requirements.txt

# Bundle Tesseract (optional)
powershell -ExecutionPolicy Bypass -File bundle_tesseract.ps1
```

### Linux/macOS
```bash
# Install Python packages
pip install -r ../requirements.txt

# Bundle Tesseract (optional)
bash bundle_tesseract.sh
```

## For Developers

These scripts automate the bundling process. See [deployment/BUNDLED_TESSERACT_GUIDE.md](../deployment/BUNDLED_TESSERACT_GUIDE.md) for technical details.
