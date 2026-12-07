#!/usr/bin/env bash
# GAP OS Phase 1 verification (Linux/macOS)
# Checks that the architecture and brand foundation exists and is well-formed.
# This does NOT verify a bootable operating system, because none exists yet.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHECKS=0
FAILURES=0

pass() {
  CHECKS=$((CHECKS + 1))
  printf '  [PASS] %s\n' "$1"
}

fail() {
  FAILURES=$((FAILURES + 1))
  printf '  [FAIL] %s\n' "$1"
}

require_file() {
  if [ -f "$ROOT/$1" ]; then
    pass "file exists: $1"
  else
    fail "missing file: $1"
  fi
}

if command -v python3 >/dev/null 2>&1; then
  PYTHON=python3
elif command -v python >/dev/null 2>&1; then
  PYTHON=python
else
  PYTHON=""
fi

validate_json() {
  local rel="$1"
  if [ -z "$PYTHON" ]; then
    fail "cannot validate JSON without Python: $rel"
    return
  fi
  if "$PYTHON" - "$ROOT/$rel" <<'PY'
import json, sys
with open(sys.argv[1], "r", encoding="utf-8") as handle:
    json.load(handle)
PY
  then
    pass "valid JSON: $rel"
  else
    fail "invalid JSON: $rel"
  fi
}

validate_svg() {
  local rel="$1"
  if [ -z "$PYTHON" ]; then
    fail "cannot validate SVG without Python: $rel"
    return
  fi
  if "$PYTHON" - "$ROOT/$rel" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
if root.tag.rsplit("}", 1)[-1] != "svg":
    raise SystemExit("not an svg root")
if not root.get("viewBox"):
    raise SystemExit("missing viewBox")
PY
  then
    pass "valid SVG with viewBox: $rel"
  else
    fail "invalid SVG: $rel"
  fi
}

printf '\nGAP OS — Phase 1 verification\n'
printf 'Root: %s\n\n' "$ROOT"

printf 'Documents\n'
DOCUMENTS=(
  "README.md"
  "docs/vision.md"
  "docs/architecture.md"
  "docs/roadmap.md"
  "docs/brand.md"
  "docs/phase-1.md"
  "docs/requirements-matrix.md"
  "docs/PROGRESS.md"
  "docs/adr/0001-linux-foundation.md"
  "docs/adr/0002-wayland-kwin-shell.md"
  "docs/adr/0003-qt-rust-stack.md"
  "docs/adr/0004-packaging-updates.md"
  "docs/adr/0005-build-installer-boot.md"
  "docs/adr/0006-security-model.md"
)
for document in "${DOCUMENTS[@]}"; do
  require_file "$document"
done

printf '\nBrand assets\n'
ASSETS=(
  "brand/logo/gap-os-mark.svg"
  "brand/logo/gap-os-icon.svg"
  "brand/logo/gap-os-logo.svg"
  "brand/logo/gap-os-logo-light.svg"
  "brand/logo/gap-os-mark-mono-light.svg"
  "brand/logo/gap-os-mark-mono-dark.svg"
  "brand/wallpapers/gap-threshold-dark.svg"
  "brand/tokens/design-tokens.json"
  "brand/tokens/tokens.css"
)
for asset in "${ASSETS[@]}"; do
  require_file "$asset"
done

printf '\nSVG validity\n'
SVGS=(
  "brand/logo/gap-os-mark.svg"
  "brand/logo/gap-os-icon.svg"
  "brand/logo/gap-os-logo.svg"
  "brand/logo/gap-os-logo-light.svg"
  "brand/logo/gap-os-mark-mono-light.svg"
  "brand/logo/gap-os-mark-mono-dark.svg"
  "brand/wallpapers/gap-threshold-dark.svg"
)
for svg in "${SVGS[@]}"; do
  validate_svg "$svg"
done

printf '\nDesign tokens\n'
validate_json "brand/tokens/design-tokens.json"

if [ -n "$PYTHON" ] && [ -f "$ROOT/brand/tokens/design-tokens.json" ]; then
  if "$PYTHON" - "$ROOT/brand/tokens/design-tokens.json" <<'PY'
import json, sys
with open(sys.argv[1], "r", encoding="utf-8") as handle:
    data = json.load(handle)
assert data["meta"]["brand"] == "GAP"
assert data["meta"]["product"] == "GAP OS"
assert "dark" in data["color"]["themes"]
assert "light" in data["color"]["themes"]
assert "aurora" in data["color"]["accents"]
assert "nebula" in data["color"]["accents"]
assert "ember" in data["color"]["accents"]
assert data["typography"]["families"]["ui"][0] == "Manrope"
assert data["typography"]["families"]["mono"][0] == "JetBrains Mono"
PY
  then
    pass "token identity, themes, accents, and typography are complete"
  else
    fail "token identity, themes, accents, or typography are incomplete"
  fi
fi

if [ -f "$ROOT/brand/tokens/tokens.css" ]; then
  for variable in --gap-canvas --gap-surface --gap-text --gap-accent --gap-radius-md --gap-duration-base --gap-font-ui; do
    if grep -q -- "$variable" "$ROOT/brand/tokens/tokens.css"; then
      pass "CSS token present: $variable"
    else
      fail "CSS token missing: $variable"
    fi
  done
fi

printf '\nHonesty checks\n'
if grep -q "no bootable GAP OS image" "$ROOT/README.md" 2>/dev/null; then
  pass "README states that no bootable image exists"
else
  fail "README is missing the no-bootable-image disclosure"
fi

if grep -q "not a new kernel" "$ROOT/docs/architecture.md" 2>/dev/null; then
  pass "architecture discloses that GAP Kernel is not a new kernel"
else
  fail "architecture is missing the kernel disclosure"
fi

if grep -q "not described as sandboxed" "$ROOT/docs/adr/0006-security-model.md" 2>/dev/null; then
  pass "security limitations are disclosed"
else
  fail "security limitations are missing"
fi

if grep -q "No bootable image exists" "$ROOT/docs/PROGRESS.md" 2>/dev/null; then
  pass "progress checklist states that no bootable image exists"
else
  fail "progress checklist is missing the current limitation"
fi

printf '\n'
if [ "$FAILURES" -eq 0 ]; then
  printf 'Phase 1 verification: PASS (%d checks)\n' "$CHECKS"
  printf 'No operating-system build was verified; Phase 1 is documentation and brand foundation only.\n'
  exit 0
else
  printf 'Phase 1 verification: FAIL (%d failure(s))\n' "$FAILURES"
  exit 1
fi
