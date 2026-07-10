# Bundle Tesseract OCR with PIIRemover
$TesseractSrc = "C:\Program Files\Tesseract-OCR"
$TesseractDest = Join-Path $PSScriptRoot "tesseract"
$TessDataDest = Join-Path $TesseractDest "tessdata"

Write-Host "Bundling Tesseract with PIIRemover" -ForegroundColor Green
Write-Host ""

New-Item -ItemType Directory -Path $TesseractDest -Force | Out-Null
New-Item -ItemType Directory -Path $TessDataDest -Force | Out-Null

Write-Host "Copying tesseract.exe and DLLs..."
Copy-Item "$TesseractSrc\tesseract.exe" $TesseractDest -Force | Out-Null
Get-ChildItem "$TesseractSrc\*.dll" | Copy-Item -Destination $TesseractDest -Force
Write-Host "  Done" -ForegroundColor Green

Write-Host "Copying training data..."
Copy-Item "$TesseractSrc\tessdata\eng.traineddata" $TessDataDest -Force | Out-Null
Copy-Item "$TesseractSrc\tessdata\osd.traineddata" $TessDataDest -Force | Out-Null
Write-Host "  Done" -ForegroundColor Green

Write-Host "Downloading Hebrew and Russian language data..."
$BaseUrl = "https://github.com/tesseract-ocr/tessdata/raw/main"

$HebrewPath = Join-Path $TessDataDest "heb.traineddata"
if (-not (Test-Path $HebrewPath)) {
    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri "$BaseUrl/heb.traineddata" -OutFile $HebrewPath
        Write-Host "  Hebrew downloaded" -ForegroundColor Green
    } catch {
        Write-Host "  Hebrew download failed" -ForegroundColor Yellow
    }
}

$RussianPath = Join-Path $TessDataDest "rus.traineddata"
if (-not (Test-Path $RussianPath)) {
    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri "$BaseUrl/rus.traineddata" -OutFile $RussianPath
        Write-Host "  Russian downloaded" -ForegroundColor Green
    } catch {
        Write-Host "  Russian download failed" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Bundle Complete!" -ForegroundColor Green
Write-Host "Location: $TesseractDest" -ForegroundColor Cyan
Write-Host ""
