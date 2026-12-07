param(
    [switch]$SkipBuild,
    [switch]$RebuildImage,
    [int]$GateTimeoutSeconds = 600
)

$ErrorActionPreference = "Stop"
$repo = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$dockerTag = "gap-os-build:phase2"
$volume = "gap-os-build"

function Invoke-Docker {
    param([string[]]$Arguments)
    & docker @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "docker command failed with exit code $LASTEXITCODE"
    }
}

Write-Host "GAP OS Phase 2C compositor gate" -ForegroundColor Cyan
Write-Host "Repository: $repo"
Write-Host ""

$imageExists = $false
if (-not $RebuildImage) {
    & docker image inspect $dockerTag 2>$null | Out-Null
    $imageExists = ($LASTEXITCODE -eq 0)
}

if (-not $imageExists) {
    Write-Host "Building build-container image..." -ForegroundColor Yellow
    Invoke-Docker @("build", "-t", $dockerTag, (Join-Path $repo "image\docker"))
}

if (-not $SkipBuild) {
    Write-Host ""
    Write-Host "Building desktop gate image (KWin + Qt 6 + LayerShellQt)..." -ForegroundColor Yellow
    Invoke-Docker @(
        "run", "--rm", "--privileged",
        "-v", "${repo}:/src:ro",
        "-v", "${volume}:/work",
        $dockerTag,
        "-lc", "bash /src/image/scripts/build-desktop-image.sh"
    )
}

Write-Host ""
Write-Host "Booting gate image and capturing framebuffer..." -ForegroundColor Yellow
Invoke-Docker @(
    "run", "--rm", "--privileged",
    "-e", "GATE_TIMEOUT=$GateTimeoutSeconds",
    "-v", "${repo}:/src:ro",
    "-v", "${volume}:/work",
    $dockerTag,
    "-lc", "bash /src/image/scripts/run-compositor-gate.sh"
)

Write-Host ""
Write-Host "Exporting gate artifacts to .\out\..." -ForegroundColor Yellow
$outDir = Join-Path $repo "out"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
& docker run --rm -v "${volume}:/work" -v "${outDir}:/out" $dockerTag -lc "cp /work/out/gate-screen.png /work/out/gate-serial.log /work/out/gate-monitor-response.txt /out/ 2>/dev/null || true"

Write-Host ""
Write-Host "Gate workflow complete." -ForegroundColor Green
Write-Host "Artifacts: .\out\gate-screen.png, .\out\gate-serial.log"
