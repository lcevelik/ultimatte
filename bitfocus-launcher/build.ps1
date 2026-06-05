# Bitfocus Companion - Windows Build Script
# Builds Companion + launcher .exe + release ZIP

$ErrorActionPreference = "Stop"
$BuildDir = "D:\BitfocusBuild"
$CompanionSrc = "$BuildDir\companion-src"
$LauncherSrc = "$BuildDir\launcher"
$OutputDir = "$BuildDir\output"
$ReleaseName = "companion-portable-win-x64"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Bitfocus Companion - Windows Build" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Setup directories
Write-Host "[1/7] Setting up directories..." -ForegroundColor Yellow
if (Test-Path $BuildDir) { Remove-Item -Recurse -Force $BuildDir }
New-Item -ItemType Directory -Path $BuildDir -Force | Out-Null
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

# Step 2: Clone Companion source
Write-Host "[2/7] Cloning Companion source..." -ForegroundColor Yellow
git clone --depth 1 https://github.com/bitfocus/companion.git $CompanionSrc
if ($LASTEXITCODE -ne 0) { throw "Failed to clone companion" }

# Step 3: Clone launcher
Write-Host "[3/7] Cloning launcher..." -ForegroundColor Yellow
git clone https://github.com/lcevelik/bitfocus.git $LauncherSrc
if ($LASTEXITCODE -ne 0) { throw "Failed to clone launcher" }

# Step 4: Install Companion dependencies
Write-Host "[4/7] Installing Companion dependencies (this takes a while)..." -ForegroundColor Yellow
Set-Location $CompanionSrc
corepack enable
yarn install
if ($LASTEXITCODE -ne 0) { throw "Failed to install companion deps" }

# Step 5: Build Companion
Write-Host "[5/7] Building Companion..." -ForegroundColor Yellow

# Build shared-lib
Write-Host "  Building shared-lib..."
yarn workspace @companion-app/shared build:ts

# Build companion
Write-Host "  Building companion..."
yarn workspace companion build

# Build webui
Write-Host "  Building webui..."
yarn dist:webui

Write-Host "  Build complete!" -ForegroundColor Green

# Step 6: Build launcher .exe
Write-Host "[6/7] Building launcher .exe..." -ForegroundColor Yellow
Set-Location $LauncherSrc
npm install
npx @yao-pkg/pkg . --output "$OutputDir\$ReleaseName.exe" --target node22-win-x64
if ($LASTEXITCODE -ne 0) { throw "Failed to build launcher .exe" }

# Step 7: Package release
Write-Host "[7/7] Packaging release..." -ForegroundColor Yellow

# Copy companion dist to output
$CompanionOut = "$OutputDir\companion"
New-Item -ItemType Directory -Path $CompanionOut -Force | Out-Null

# Copy built files
Copy-Item -Recurse "$CompanionSrc\companion\dist" "$CompanionOut\dist"
Copy-Item -Recurse "$CompanionSrc\webui\build" "$CompanionOut\webui-build"

# Copy the node runtime if it exists
if (Test-Path "$CompanionSrc\.cache\node-runtime") {
    Copy-Item -Recurse "$CompanionSrc\.cache\node-runtime" "$CompanionOut\.cache\node-runtime"
}

# Create launcher config
@"
COMPANION_PORT=8000
COMPANION_HOST=127.0.0.1
"@ | Out-File -FilePath "$OutputDir\companion-launcher.env" -Encoding utf8

# Create ZIP
$ZipPath = "$BuildDir\$ReleaseName.zip"
if (Test-Path $ZipPath) { Remove-Item $ZipPath }
Compress-Archive -Path "$OutputDir\*" -DestinationPath $ZipPath

Write-Host ""
Write-Host "============================================" -ForegroundColor Green
Write-Host "  BUILD COMPLETE!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host ""
Write-Host "  .exe: $OutputDir\$ReleaseName.exe"
Write-Host "  ZIP:  $ZipPath"
Write-Host ""
Write-Host "  Contents of ZIP:"
Get-ChildItem $OutputDir -Recurse | ForEach-Object {
    $rel = $_.FullName.Replace($OutputDir, "")
    Write-Host "    $rel"
}
Write-Host ""
