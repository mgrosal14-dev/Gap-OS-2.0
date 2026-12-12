param(
    [switch]$SkipBuild,
    [switch]$RebuildImage,
    [int]$GateTimeoutSeconds = 600
)

$ErrorActionPreference = "Stop"
$repo = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$dockerTag = "gap-os-build:kwin-gate"
$volume = "gap-os-kwin-validation"

function Invoke-Docker {
    param([string[]]$Arguments)
    & docker @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "docker command failed with exit code $LASTEXITCODE"
    }
}

Write-Host "GAP OS Phase 2A standalone KWin validation" -ForegroundColor Cyan
Write-Host "Repository: $repo"
Write-Host ""

$imageExists = $false
if (-not $RebuildImage) {
    & docker image inspect $dockerTag 2>$null | Out-Null
    $imageExists = ($LASTEXITCODE -eq 0)
}

if (-not $imageExists) {
    Write-Host "Building build-container image..." -ForegroundColor Yellow
    Invoke-Docker @("build", "--build-arg", "WITH_GATE_GRAPHICS=1", "-t", $dockerTag, (Join-Path $repo "image\docker"))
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
Write-Host "Booting the gate image and running the compositor checks..." -ForegroundColor Yellow
$gateArguments = @(
    "run", "--rm", "--privileged",
    "-e", "GATE_TIMEOUT=$GateTimeoutSeconds",
    "-v", "${repo}:/src:ro",
    "-v", "${volume}:/work",
    $dockerTag,
    "-lc", "bash /src/image/scripts/run-compositor-gate.sh"
)
& docker @gateArguments
$gateExitCode = $LASTEXITCODE

Write-Host ""
Write-Host "Exporting gate artifacts to .\out\..." -ForegroundColor Yellow
$outDir = Join-Path $repo "out"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$artifactNames = @('gate-input.log', 'gate-packages.tsv', 'gate-screen.png', 'gate-screen-stable.png',
    'gate-serial.log', 'gate-session.log', 'gate-shutdown.log', 'gate-xvfb.log')
foreach ($artifactName in $artifactNames) {
    $artifactPath = Join-Path $outDir $artifactName
    if (Test-Path -LiteralPath $artifactPath -PathType Leaf) {
        Remove-Item -LiteralPath $artifactPath
    }
}
Invoke-Docker @("run", "--rm", "-v", "${volume}:/work:ro", "-v", "${outDir}:/out", $dockerTag,
    "-lc", 'for file in /work/out/gate-{input.log,packages.tsv,screen.png,screen-stable.png,serial.log,session.log,shutdown.log,xvfb.log}; do [ ! -f "$file" ] || cp "$file" /out/ || exit; done')

Write-Host ""
Write-Host "Gate evidence exported to .\out\gate-*"
exit $gateExitCode
