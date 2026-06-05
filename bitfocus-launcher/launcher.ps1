# Bitfocus Companion Launcher
# Starts the server and opens the default browser

$ErrorActionPreference = "Continue"
$ExeDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$CompanionDir = Join-Path $ExeDir "companion"
$MainJs = Join-Path $CompanionDir "dist\main.js"
$Port = 8000
$Host_ = "127.0.0.1"
$Url = "http://${Host_}:${Port}"

Write-Host ""
Write-Host "===================================" -ForegroundColor Cyan
Write-Host "  Bitfocus Companion Launcher" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
Write-Host ""

# Check if companion files exist
if (-not (Test-Path $MainJs)) {
    Write-Host "ERROR: Cannot find companion\dist\main.js" -ForegroundColor Red
    Write-Host "Make sure the companion folder is next to this executable." -ForegroundColor Red
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Find node
$Node = "node"
$RuntimeDir = Join-Path $CompanionDir ".cache\node-runtime"
if (Test-Path $RuntimeDir) {
    $RuntimeBins = Get-ChildItem $RuntimeDir -Directory | Where-Object { Test-Path (Join-Path $_.FullName "node.exe") }
    if ($RuntimeBins) {
        $Node = Join-Path $RuntimeBins[0].FullName "node.exe"
    }
}

Write-Host "  Server: $MainJs" -ForegroundColor Gray
Write-Host "  Node:   $Node" -ForegroundColor Gray
Write-Host "  URL:    $Url" -ForegroundColor Gray
Write-Host ""
Write-Host "Starting Companion server..." -ForegroundColor Yellow

# Start server
$Process = Start-Process -FilePath $Node -ArgumentList @(
    $MainJs,
    "--admin-address", $Host_,
    "--admin-port", $Port,
    "--log-level", "info"
) -WorkingDirectory $CompanionDir -PassThru -NoNewWindow

# Wait for server to be ready
Write-Host "Waiting for server to start..." -ForegroundColor Yellow
$Ready = $false
for ($i = 0; $i -lt 30; $i++) {
    Start-Sleep -Seconds 1
    try {
        $Response = Invoke-WebRequest -Uri $Url -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
        if ($Response.StatusCode -eq 200) {
            $Ready = $true
            break
        }
    } catch {
        # Not ready yet
    }
}

if ($Ready) {
    Write-Host "Server ready!" -ForegroundColor Green
} else {
    Write-Host "Server may still be starting..." -ForegroundColor Yellow
}

# Open browser
Write-Host "Opening browser..." -ForegroundColor Yellow
Start-Process $Url

Write-Host ""
Write-Host "===================================" -ForegroundColor Green
Write-Host "  Companion running at $Url" -ForegroundColor Green
Write-Host "  Close this window to stop." -ForegroundColor Green
Write-Host "===================================" -ForegroundColor Green
Write-Host ""

# Wait for process to exit
try {
    $Process.WaitForExit()
} catch {
    # User closed the window
}

# Cleanup
if (-not $Process.HasExited) {
    $Process.Kill()
}
