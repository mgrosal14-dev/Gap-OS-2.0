# GAP OS Phase 1 verification (Windows PowerShell)
# Checks that the architecture and brand foundation exists and is well-formed.
# This does NOT verify a bootable operating system, because none exists yet.

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$script:checks = 0
$script:failures = New-Object System.Collections.Generic.List[string]

function Pass([string]$message) {
    $script:checks++
    Write-Host "  [PASS] $message" -ForegroundColor Green
}

function Fail([string]$message) {
    $script:failures.Add($message) | Out-Null
    Write-Host "  [FAIL] $message" -ForegroundColor Red
}

function Require-File([string]$relativePath) {
    $path = Join-Path $root $relativePath
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        Pass "file exists: $relativePath"
    } else {
        Fail "missing file: $relativePath"
    }
}

function Test-JsonFile([string]$relativePath) {
    $path = Join-Path $root $relativePath
    try {
        $data = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
        Pass "valid JSON: $relativePath"
        return $data
    } catch {
        Fail "invalid JSON: $relativePath ($($_.Exception.Message))"
        return $null
    }
}

function Test-SvgFile([string]$relativePath) {
    $path = Join-Path $root $relativePath
    try {
        [xml]$svg = Get-Content -LiteralPath $path -Raw
        if ($svg.DocumentElement.LocalName -ne "svg") {
            Fail "not an SVG root: $relativePath"
            return
        }
        if ([string]::IsNullOrWhiteSpace($svg.DocumentElement.GetAttribute("viewBox"))) {
            Fail "missing viewBox: $relativePath"
            return
        }
        Pass "valid SVG with viewBox: $relativePath"
    } catch {
        Fail "invalid SVG: $relativePath ($($_.Exception.Message))"
    }
}

Write-Host ""
Write-Host "GAP OS - Phase 1 verification" -ForegroundColor Cyan
Write-Host "Root: $root"
Write-Host ""

Write-Host "Documents"
$documents = @(
    "README.md",
    "docs/vision.md",
    "docs/architecture.md",
    "docs/roadmap.md",
    "docs/brand.md",
    "docs/phase-1.md",
    "docs/requirements-matrix.md",
    "docs/PROGRESS.md",
    "docs/adr/0001-linux-foundation.md",
    "docs/adr/0002-wayland-kwin-shell.md",
    "docs/adr/0003-qt-rust-stack.md",
    "docs/adr/0004-packaging-updates.md",
    "docs/adr/0005-build-installer-boot.md",
    "docs/adr/0006-security-model.md"
)
foreach ($doc in $documents) { Require-File $doc }

Write-Host ""
Write-Host "Brand assets"
$assets = @(
    "brand/logo/gap-os-mark.svg",
    "brand/logo/gap-os-icon.svg",
    "brand/logo/gap-os-logo.svg",
    "brand/logo/gap-os-logo-light.svg",
    "brand/logo/gap-os-mark-mono-light.svg",
    "brand/logo/gap-os-mark-mono-dark.svg",
    "brand/wallpapers/gap-threshold-dark.svg",
    "brand/tokens/design-tokens.json",
    "brand/tokens/tokens.css"
)
foreach ($asset in $assets) { Require-File $asset }

Write-Host ""
Write-Host "SVG validity"
$svgs = @(
    "brand/logo/gap-os-mark.svg",
    "brand/logo/gap-os-icon.svg",
    "brand/logo/gap-os-logo.svg",
    "brand/logo/gap-os-logo-light.svg",
    "brand/logo/gap-os-mark-mono-light.svg",
    "brand/logo/gap-os-mark-mono-dark.svg",
    "brand/wallpapers/gap-threshold-dark.svg"
)
foreach ($svg in $svgs) { Test-SvgFile $svg }

Write-Host ""
Write-Host "Design tokens"
$tokens = Test-JsonFile "brand/tokens/design-tokens.json"
if ($null -ne $tokens) {
    if ($tokens.meta.brand -eq "GAP" -and $tokens.meta.product -eq "GAP OS") {
        Pass "token identity is GAP / GAP OS"
    } else {
        Fail "token identity is not GAP / GAP OS"
    }
    if ($null -ne $tokens.color.themes.dark -and $null -ne $tokens.color.themes.light) {
        Pass "dark and light themes are defined"
    } else {
        Fail "dark and light themes are incomplete"
    }
    if ($null -ne $tokens.color.accents.aurora -and $null -ne $tokens.color.accents.nebula -and $null -ne $tokens.color.accents.ember) {
        Pass "accent presets are defined"
    } else {
        Fail "accent presets are incomplete"
    }
    if ($tokens.typography.families.ui[0] -eq "Manrope" -and $tokens.typography.families.mono[0] -eq "JetBrains Mono") {
        Pass "typography families are defined"
    } else {
        Fail "typography families are incomplete"
    }
}

$cssPath = Join-Path $root "brand/tokens/tokens.css"
if (Test-Path -LiteralPath $cssPath) {
    $css = Get-Content -LiteralPath $cssPath -Raw
    $requiredVars = @(
        "--gap-canvas",
        "--gap-surface",
        "--gap-text",
        "--gap-accent",
        "--gap-radius-md",
        "--gap-duration-base",
        "--gap-font-ui"
    )
    foreach ($variable in $requiredVars) {
        if ($css -match [regex]::Escape($variable)) {
            Pass "CSS token present: $variable"
        } else {
            Fail "CSS token missing: $variable"
        }
    }
}

Write-Host ""
Write-Host "Honesty checks"
$readme = Get-Content -LiteralPath (Join-Path $root "README.md") -Raw
if ($readme -match "no bootable GAP OS image") {
    Pass "README states that no bootable image exists"
} else {
    Fail "README is missing the no-bootable-image disclosure"
}

$architecture = Get-Content -LiteralPath (Join-Path $root "docs/architecture.md") -Raw
if ($architecture -match "GAP Kernel is not a new kernel" -or $architecture -match "not a new kernel") {
    Pass "architecture discloses that GAP Kernel is not a new kernel"
} else {
    Fail "architecture is missing the kernel disclosure"
}

$security = Get-Content -LiteralPath (Join-Path $root "docs/adr/0006-security-model.md") -Raw
if ($security -match "not described as sandboxed" -or $security -match "Native apps are not automatically sandboxed") {
    Pass "security limitations are disclosed"
} else {
    Fail "security limitations are missing"
}

$progress = Get-Content -LiteralPath (Join-Path $root "docs/PROGRESS.md") -Raw
if ($progress -match "No bootable image exists") {
    Pass "progress checklist states that no bootable image exists"
} else {
    Fail "progress checklist is missing the current limitation"
}

Write-Host ""
$checkCount = $script:checks
$failureCount = $script:failures.Count
if ($failureCount -eq 0) {
    Write-Host ('Phase 1 verification: PASS (' + $checkCount + ') checks') -ForegroundColor Green
    Write-Host 'No operating-system build was verified; Phase 1 is documentation and brand foundation only.'
    exit 0
} else {
    Write-Host ('Phase 1 verification: FAIL (' + $failureCount + ') failures') -ForegroundColor Red
    foreach ($failure in $script:failures) {
        Write-Host ('  - ' + $failure) -ForegroundColor Red
    }
    exit 1
}
