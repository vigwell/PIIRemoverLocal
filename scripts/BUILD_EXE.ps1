# Build PIIRemover executables with PyInstaller
# This script rebuilds both the GUI and CLI versions with tesseract bundled

param(
    [switch]$Clean = $false
)

Write-Host "`n"
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "          PIIRemover Executable Builder" -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "`n"

Set-Location (Split-Path $MyInvocation.MyCommand.Path | Split-Path)

# Verify tesseract
Write-Host "[1/6] Checking Tesseract..." -ForegroundColor Cyan
if (-not (Test-Path "tesseract")) {
    Write-Host "[ERROR] tesseract folder not found!" -ForegroundColor Red
    Write-Host "Please ensure tesseract/ exists with all OCR files" -ForegroundColor Yellow
    exit 1
}
Write-Host "[OK] Tesseract folder found" -ForegroundColor Green

# Verify Python
Write-Host "[2/6] Checking Python..." -ForegroundColor Cyan
$python = (Get-Command python -ErrorAction SilentlyContinue).Source
if (-not $python) {
    Write-Host "[ERROR] Python not found!" -ForegroundColor Red
    Write-Host "Please install Python 3.8+ and add to PATH" -ForegroundColor Yellow
    exit 1
}
Write-Host "[OK] Python found: $python" -ForegroundColor Green

# Install PyInstaller
Write-Host "[3/6] Installing PyInstaller..." -ForegroundColor Cyan
pip install --upgrade pyinstaller -q
Write-Host "[OK] PyInstaller ready" -ForegroundColor Green

# Clean previous builds
if ($Clean -or (Test-Path "build") -or (Test-Path "dist")) {
    Write-Host "[4/6] Cleaning previous builds..." -ForegroundColor Cyan
    if (Test-Path "build") { Remove-Item -Recurse -Force "build" -ErrorAction SilentlyContinue }
    if (Test-Path "dist") { Remove-Item -Recurse -Force "dist" -ErrorAction SilentlyContinue }
    Get-ChildItem "*.spec" -ErrorAction SilentlyContinue | Remove-Item -Force
    Write-Host "[OK] Build directory cleaned" -ForegroundColor Green
} else {
    Write-Host "[4/6] Skipping clean (previous build found)" -ForegroundColor Yellow
}

# Build CLI
Write-Host "[5/6] Building CLI executable..." -ForegroundColor Cyan
& python -m PyInstaller `
    --onefile `
    --windowed `
    --name pii-remover-cli `
    --add-data "tesseract;tesseract" `
    --add-data "LICENSE;." `
    --add-data "README.md;." `
    --collect-all chardet `
    --collect-all PIL `
    --collect-all pytesseract `
    --hidden-import=chardet `
    --hidden-import=pytesseract `
    --hidden-import=PIL `
    main.py | Out-Null

if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] CLI build failed!" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] CLI executable built" -ForegroundColor Green

# Save CLI exe
if (Test-Path "dist\pii-remover-cli.exe") {
    Move-Item "dist\pii-remover-cli.exe" "dist\pii-remover-cli.exe.tmp" -Force
}

# Build GUI
Write-Host "[6/6] Building GUI executable..." -ForegroundColor Cyan
& python -m PyInstaller `
    --onefile `
    --windowed `
    --name PIIRemover `
    --add-data "tesseract;tesseract" `
    --add-data "LICENSE;." `
    --add-data "README.md;." `
    --collect-all chardet `
    --collect-all PIL `
    --collect-all pytesseract `
    --collect-all tkinter `
    --hidden-import=chardet `
    --hidden-import=pytesseract `
    --hidden-import=PIL `
    --hidden-import=tkinter `
    launcher.py | Out-Null

if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] GUI build failed!" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] GUI executable built" -ForegroundColor Green

# Restore CLI exe
if (Test-Path "dist\pii-remover-cli.exe.tmp") {
    Move-Item "dist\pii-remover-cli.exe.tmp" "dist\pii-remover-cli.exe" -Force
}

# Copy tesseract to dist
Write-Host "`nCopying Tesseract to dist..." -ForegroundColor Cyan
if (Test-Path "dist\tesseract") {
    Remove-Item -Recurse -Force "dist\tesseract" -ErrorAction SilentlyContinue
}
Copy-Item -Recurse "tesseract" "dist\tesseract" -Force | Out-Null
Write-Host "[OK] Tesseract copied" -ForegroundColor Green

# Verify
Write-Host "`n====================================================================" -ForegroundColor Green
Write-Host "                   BUILD VERIFICATION" -ForegroundColor Green
Write-Host "====================================================================" -ForegroundColor Green
Write-Host ""

$buildOk = $true

if (Test-Path "dist\PIIRemover.exe") {
    $guiSize = [math]::Round((Get-Item "dist\PIIRemover.exe").Length / 1MB, 1)
    Write-Host "[OK] PIIRemover.exe created ($guiSize MB)" -ForegroundColor Green
} else {
    Write-Host "[ERROR] PIIRemover.exe not created!" -ForegroundColor Red
    $buildOk = $false
}

if (Test-Path "dist\pii-remover-cli.exe") {
    $cliSize = [math]::Round((Get-Item "dist\pii-remover-cli.exe").Length / 1MB, 1)
    Write-Host "[OK] pii-remover-cli.exe created ($cliSize MB)" -ForegroundColor Green
} else {
    Write-Host "[ERROR] pii-remover-cli.exe not created!" -ForegroundColor Red
    $buildOk = $false
}

if (Test-Path "dist\tesseract\tesseract.exe") {
    Write-Host "[OK] Tesseract OCR bundled" -ForegroundColor Green
} else {
    Write-Host "[ERROR] Tesseract not bundled!" -ForegroundColor Red
    $buildOk = $false
}

Write-Host ""

if ($buildOk) {
    Write-Host "====================================================================" -ForegroundColor Green
    Write-Host "                   BUILD SUCCESSFUL!" -ForegroundColor Green
    Write-Host "====================================================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Both executables are ready in dist/ folder" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "  1. Test the executables with image files" -ForegroundColor Cyan
    Write-Host "  2. Run BUILD_INSTALLER.ps1 to create the installer" -ForegroundColor Cyan
    Write-Host ""
} else {
    Write-Host "====================================================================" -ForegroundColor Red
    Write-Host "                   BUILD FAILED" -ForegroundColor Red
    Write-Host "====================================================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Check the error messages above." -ForegroundColor Yellow
    Write-Host ""
}

Read-Host "Press Enter to exit"
