param(
    [switch]$Boot,
    [switch]$Export,
    [switch]$RebuildImage,
    [int]$BootTimeoutSeconds = 300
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

Write-Host "GAP OS Phase 2A build" -ForegroundColor Cyan
Write-Host "Repository: $repo"
Write-Host ""

$imageExists = $false
if (-not $RebuildImage) {
    $inspect = & docker image inspect $dockerTag 2>$null
    $imageExists = ($LASTEXITCODE -eq 0)
}

if (-not $imageExists) {
    Write-Host "Building build-container image..." -ForegroundColor Yellow
    Invoke-Docker @("build", "-t", $dockerTag, (Join-Path $repo "image\docker"))
} else {
    Write-Host "Using existing build-container image: $dockerTag"
}

Write-Host ""
Write-Host "Building GAP OS base image..." -ForegroundColor Yellow
Invoke-Docker @(
    "run", "--rm", "--privileged",
    "-v", "${repo}:/src:ro",
    "-v", "${volume}:/work",
    $dockerTag,
    "-lc", "bash /src/image/scripts/build-base-image.sh"
)

if ($Boot) {
    Write-Host ""
    Write-Host "Booting image in QEMU..." -ForegroundColor Yellow
    Invoke-Docker @(
        "run", "--rm", "--privileged",
        "-e", "BOOT_TIMEOUT=$BootTimeoutSeconds",
        "-v", "${repo}:/src:ro",
        "-v", "${volume}:/work",
        $dockerTag,
        "-lc", "bash /src/image/scripts/run-qemu.sh"
    )
}

if ($Export) {
    $outDir = Join-Path $repo "out"
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
    Write-Host ""
    Write-Host "Exporting image and logs to $outDir..." -ForegroundColor Yellow
    Invoke-Docker @(
        "run", "--rm",
        "-v", "${volume}:/work",
        "-v", "${outDir}:/out",
        $dockerTag,
        "-lc", "cp /work/out/gap-os-dev.img /work/out/serial.log /out/ 2>/dev/null || true"
    )
}

Write-Host ""
Write-Host "Build workflow complete." -ForegroundColor Green
Write-Host "Artifacts live in Docker volume '$volume' at /work/out."
Write-Host "Use -Boot to run the serial boot check, or -Export to copy artifacts to .\out\."
