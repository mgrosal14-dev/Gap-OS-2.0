#!/usr/bin/env bash
# GAP OS Phase 2A standalone KWin validation wrapper for Linux hosts with Docker.
# For Windows, use image/build-gate.ps1.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TAG="gap-os-build:kwin-gate"
VOLUME="gap-os-kwin-validation"
SKIP_BUILD="${SKIP_BUILD:-0}"
GATE_TIMEOUT="${GATE_TIMEOUT:-600}"

docker build --build-arg WITH_GATE_GRAPHICS=1 -t "$TAG" "$ROOT/image/docker"

if [ "$SKIP_BUILD" != "1" ]; then
  docker run --rm --privileged \
    -v "$ROOT:/src:ro" \
    -v "$VOLUME:/work" \
    "$TAG" -lc "bash /src/image/scripts/build-desktop-image.sh"
fi

gate_status=0
docker run --rm --privileged \
  -e "GATE_TIMEOUT=$GATE_TIMEOUT" \
  -v "$ROOT:/src:ro" \
  -v "$VOLUME:/work" \
  "$TAG" -lc "bash /src/image/scripts/run-compositor-gate.sh" || gate_status=$?

mkdir -p "$ROOT/out"
rm -f "$ROOT/out/"gate-{input.log,packages.tsv,screen.png,screen-stable.png,serial.log,session.log,shutdown.log,xvfb.log}
docker run --rm \
  -v "$VOLUME:/work:ro" \
  -v "$ROOT/out:/out" \
  "$TAG" -lc 'for file in /work/out/gate-{input.log,packages.tsv,screen.png,screen-stable.png,serial.log,session.log,shutdown.log,xvfb.log}; do [ ! -f "$file" ] || cp "$file" /out/ || exit; done'
exit "$gate_status"
