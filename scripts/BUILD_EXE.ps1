# Build PIIRemover executables with PyInstaller
# This script rebuilds both the GUI and CLI versions with tesseract bundled

param(
    [switch]$Clean = $false,
    [string]$PythonExe = ""
)

Write-Host "`n"
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "          PIIRemover Executable Builder" -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "`n"

Set-Location (Split-Path $MyInvocation.MyCommand.Path | Split-Path)

# Verify tesseract
Write-Host "[1/8] Checking Tesseract..." -ForegroundColor Cyan
if (-not (Test-Path "tesseract")) {
    Write-Host "[ERROR] tesseract folder not found!" -ForegroundColor Red
    Write-Host "Please ensure tesseract/ exists with all OCR files" -ForegroundColor Yellow
    exit 1
}
Write-Host "[OK] Tesseract folder found" -ForegroundColor Green

# -----------------------------------------------------------------------
# Locate a working Python interpreter.
# "python" is frequently NOT on PATH even when Python is installed (the
# py.exe launcher, or a direct install path, may be all that's available),
# so try several fallbacks instead of failing on the first miss.
# Pass -PythonExe "C:\path\to\python.exe" to force a specific interpreter.
# -----------------------------------------------------------------------
Write-Host "[2/8] Locating Python..." -ForegroundColor Cyan

function Test-PythonCandidate($cmd, $cmdArgs) {
    try {
        $null = & $cmd @cmdArgs --version 2>&1
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

$pythonCmd = $null
$pythonArgs = @()

if ($PythonExe -and (Test-Path $PythonExe)) {
    $pythonCmd = $PythonExe
    $pythonArgs = @()
} elseif ($env:PYTHON_EXE -and (Test-Path $env:PYTHON_EXE)) {
    $pythonCmd = $env:PYTHON_EXE
    $pythonArgs = @()
} elseif (Test-PythonCandidate "py" @("-3")) {
    $pythonCmd = "py"
    $pythonArgs = @("-3")
} elseif (Test-PythonCandidate "python" @()) {
    $pythonCmd = "python"
    $pythonArgs = @()
} else {
    $candidates = @(
        "$env:LocalAppData\Programs\Python\Python313\python.exe",
        "$env:LocalAppData\Programs\Python\Python312\python.exe",
        "$env:LocalAppData\Programs\Python\Python311\python.exe",
        "$env:LocalAppData\Programs\Python\Python310\python.exe",
        "$env:LocalAppData\Programs\Python\Python39\python.exe",
        "$env:LocalAppData\Programs\Python\Python38\python.exe",
        "C:\Python313\python.exe",
        "C:\Python312\python.exe",
        "C:\Python311\python.exe",
        "C:\Python310\python.exe"
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) {
            $pythonCmd = $candidate
            $pythonArgs = @()
            break
        }
    }
}

if (-not $pythonCmd) {
    Write-Host "[ERROR] Python not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Tried: py -3 / python / common install locations under" -ForegroundColor Yellow
    Write-Host "  `$env:LocalAppData\Programs\Python\Python3xx\python.exe" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Fix options:" -ForegroundColor Yellow
    Write-Host "  1. Install Python 3.8+ from https://python.org and check" -ForegroundColor Yellow
    Write-Host "     'Add python.exe to PATH' during setup, OR" -ForegroundColor Yellow
    Write-Host "  2. Pass the interpreter explicitly:" -ForegroundColor Yellow
    Write-Host "       powershell -File scripts\BUILD_EXE.ps1 -PythonExe C:\path\to\python.exe" -ForegroundColor Yellow
    exit 1
}

function Invoke-Python {
    param([string[]]$ScriptArgs)
    & $pythonCmd @pythonArgs @ScriptArgs
}

$displayCmd = if ($pythonArgs) { "$pythonCmd $($pythonArgs -join ' ')" } else { $pythonCmd }
Write-Host "[OK] Using Python: $displayCmd" -ForegroundColor Green
Invoke-Python @("--version")

# Install project dependencies + PyInstaller.
# Done unconditionally: whichever interpreter was found above may be a
# different install than the one used last time (e.g. "py -3" resolving to
# a newer default Python), so it can't be assumed to already have
# pandas/PIL/pytesseract/chardet/etc. installed.
Write-Host "[3/8] Installing project dependencies..." -ForegroundColor Cyan
Invoke-Python @("-m", "pip", "install", "--upgrade", "-r", "requirements.txt")
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Failed to install requirements.txt dependencies!" -ForegroundColor Red
    exit 1
}

Write-Host "[4/8] Installing PyInstaller..." -ForegroundColor Cyan
Invoke-Python @("-m", "pip", "install", "--upgrade", "pyinstaller")
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Failed to install PyInstaller!" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] PyInstaller ready" -ForegroundColor Green

# tkinter ships with the Python interpreter itself (not pip-installable), so
# verify it's actually present before spending minutes on a build that can
# only produce a CLI fallback instead of the GUI.
Write-Host "[5/8] Verifying required modules import correctly..." -ForegroundColor Cyan
Invoke-Python @("-c", "import PIL, pytesseract, chardet, pandas, numpy") 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] One or more required packages failed to import after install!" -ForegroundColor Red
    Write-Host "Run this to see the actual error:" -ForegroundColor Yellow
    Write-Host "  $displayCmd -c `"import PIL, pytesseract, chardet, pandas, numpy`"" -ForegroundColor Yellow
    exit 1
}
Invoke-Python @("-c", "import tkinter") 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[WARNING] tkinter is not available for this Python interpreter." -ForegroundColor Yellow
    Write-Host "The GUI exe will fall back to CLI mode at runtime." -ForegroundColor Yellow
    Write-Host "To fix: reinstall Python from python.org with 'tcl/tk and IDLE' checked," -ForegroundColor Yellow
    Write-Host "or pass -PythonExe pointing at an interpreter that has tkinter." -ForegroundColor Yellow
} else {
    Write-Host "[OK] All required modules import correctly" -ForegroundColor Green
}

# Clean previous builds
if ($Clean -or (Test-Path "build") -or (Test-Path "dist")) {
    Write-Host "[6/8] Cleaning previous builds..." -ForegroundColor Cyan
    if (Test-Path "build") { Remove-Item -Recurse -Force "build" -ErrorAction SilentlyContinue }
    if (Test-Path "dist") { Remove-Item -Recurse -Force "dist" -ErrorAction SilentlyContinue }
    Get-ChildItem "*.spec" -ErrorAction SilentlyContinue | Remove-Item -Force
    Write-Host "[OK] Build directory cleaned" -ForegroundColor Green
} else {
    Write-Host "[6/8] Skipping clean (previous build found)" -ForegroundColor Yellow
}

# Build CLI
Write-Host "[7/8] Building CLI executable..." -ForegroundColor Cyan
Invoke-Python @(
    "-m", "PyInstaller",
    "--onedir",
    "--windowed",
    "--name", "pii-remover-cli",
    "--add-data", "tesseract;tesseract",
    "--add-data", "LICENSE;.",
    "--add-data", "README.md;.",
    "--collect-all", "chardet",
    "--collect-all", "PIL",
    "--collect-all", "pytesseract",
    "--hidden-import=chardet",
    "--hidden-import=pytesseract",
    "--hidden-import=PIL",
    "main.py"
) | Out-Null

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
Write-Host "[8/8] Building GUI executable..." -ForegroundColor Cyan
Invoke-Python @(
    "-m", "PyInstaller",
    "--onedir",
    "--windowed",
    "--name", "PIIRemover",
    "--add-data", "tesseract;tesseract",
    "--add-data", "LICENSE;.",
    "--add-data", "README.md;.",
    "--collect-all", "chardet",
    "--collect-all", "PIL",
    "--collect-all", "pytesseract",
    "--collect-all", "tkinter",
    "--hidden-import=chardet",
    "--hidden-import=pytesseract",
    "--hidden-import=PIL",
    "--hidden-import=tkinter",
    "launcher.py"
) | Out-Null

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

if (Test-Path "dist\PIIRemover\PIIRemover.exe") {
    $guiSize = [math]::Round((Get-Item "dist\PIIRemover\PIIRemover.exe").Length / 1MB, 1)
    Write-Host "[OK] PIIRemover.exe created ($guiSize MB)" -ForegroundColor Green
} else {
    Write-Host "[ERROR] PIIRemover.exe not created!" -ForegroundColor Red
    $buildOk = $false
}

if (Test-Path "dist\pii-remover-cli\pii-remover-cli.exe") {
    $cliSize = [math]::Round((Get-Item "dist\pii-remover-cli\pii-remover-cli.exe").Length / 1MB, 1)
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
