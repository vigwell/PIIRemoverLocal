# PIIRemover Installer Builder (PowerShell)
# This script automatically builds the MSI-style installer using Inno Setup

param(
    [switch]$SkipChecks = $false
)

Write-Host "`n"
Write-Host "╔══════════════════════════════════════════════════════════════╗"
Write-Host "║          PIIRemover Installer Builder (PowerShell)          ║"
Write-Host "╚══════════════════════════════════════════════════════════════╝"
Write-Host "`n"

# Get script location
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $scriptDir

# Check for Inno Setup
Write-Host "[1/4] Checking for Inno Setup..." -ForegroundColor Cyan
Write-Host ""

$innoPath = "C:\Program Files (x86)\Inno Setup 6"
$innoExe = "$innoPath\iscc.exe"

if (-not (Test-Path $innoExe)) {
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Red
    Write-Host "║  Inno Setup Not Found - Installation Required              ║" -ForegroundColor Red
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Red
    Write-Host ""
    Write-Host "Inno Setup is needed to build the installer." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Download from: https://jrsoftware.org/isdl.php"
    Write-Host ""
    Write-Host "Steps:"
    Write-Host "  1. Visit the link above"
    Write-Host "  2. Download latest version (6.2+)"
    Write-Host "  3. Run the installer"
    Write-Host "  4. Accept default settings"
    Write-Host "  5. Run this script again"
    Write-Host ""
    Read-Host "Press Enter to open download page"
    Start-Process "https://jrsoftware.org/isdl.php"
    exit 1
}

Write-Host "✓ Inno Setup found at: $innoPath" -ForegroundColor Green
Write-Host ""

# Check for installer script
Write-Host "[2/4] Checking installer script..." -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path "PIIRemover.iss")) {
    Write-Host "✗ Error: PIIRemover.iss not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "This file should be in: $scriptDir"
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "✓ PIIRemover.iss found" -ForegroundColor Green
Write-Host ""

# Check for executables
Write-Host "[3/4] Checking executables..." -ForegroundColor Cyan
Write-Host ""

$files = @(
    "dist\PIIRemover.exe",
    "dist\pii-remover-cli.exe",
    "dist\tesseract\tesseract.exe"
)

$missingFiles = @()
foreach ($file in $files) {
    if (Test-Path $file) {
        Write-Host "✓ $(Split-Path -Leaf $file) found" -ForegroundColor Green
    } else {
        Write-Host "✗ $(Split-Path -Leaf $file) NOT found" -ForegroundColor Red
        $missingFiles += $file
    }
}

if ($missingFiles.Count -gt 0) {
    Write-Host ""
    Write-Host "Missing files:" -ForegroundColor Red
    foreach ($file in $missingFiles) {
        Write-Host "  - $file" -ForegroundColor Red
    }
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""

# Create output directory
Write-Host "[4/4] Building installer..." -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path "dist\installer")) {
    New-Item -ItemType Directory -Path "dist\installer" -Force | Out-Null
    Write-Host "✓ Created dist\installer folder" -ForegroundColor Green
}

Write-Host ""
Write-Host "Building... (this may take 1-2 minutes)" -ForegroundColor Yellow
Write-Host ""

# Compile the installer
& $innoExe "PIIRemover.iss"

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║                   ✓ BUILD SUCCESSFUL!                       ║" -ForegroundColor Green
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""
    Write-Host "Installer created:" -ForegroundColor Green
    $installerPath = "dist\installer\PIIRemover-Setup-v1.0.0.exe"
    if (Test-Path $installerPath) {
        $size = [math]::Round((Get-Item $installerPath).Length / 1MB, 1)
        Write-Host "  📦 $installerPath ($size MB)" -ForegroundColor Green
    }
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "  1. Test the installer by double-clicking it"
    Write-Host "  2. Verify installation works correctly"
    Write-Host "  3. Upload to GitHub Releases or distribution channel"
    Write-Host ""
    Write-Host "Users can now:" -ForegroundColor Green
    Write-Host "  1. Download PIIRemover-Setup-v1.0.0.exe"
    Write-Host "  2. Run the installer"
    Write-Host "  3. Have both exe files fully working!"
    Write-Host ""

    # Offer to open the installer
    $openInstaller = Read-Host "Would you like to test the installer? (Y/n)"
    if ($openInstaller -ne 'n' -and $openInstaller -ne 'N') {
        if (Test-Path $installerPath) {
            & $installerPath
        }
    }
} else {
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Red
    Write-Host "║                   ✗ BUILD FAILED                            ║" -ForegroundColor Red
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Red
    Write-Host ""
    Write-Host "Check the error messages above." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Common issues:" -ForegroundColor Yellow
    Write-Host "  - File paths incorrect"
    Write-Host "  - Missing executables"
    Write-Host "  - Inno Setup not properly installed"
    Write-Host ""
    exit 1
}

Write-Host ""
Read-Host "Press Enter to exit"
