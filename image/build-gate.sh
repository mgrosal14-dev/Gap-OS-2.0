#!/usr/bin/env bash
# GAP OS Phase 2C compositor gate wrapper for Linux hosts with Docker.
# For Windows, use image/build-gate.ps1.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TAG="gap-os-build:phase2"
VOLUME="gap-os-build"
SKIP_BUILD="${SKIP_BUILD:-0}"
GATE_TIMEOUT="${GATE_TIMEOUT:-600}"

docker build -t "$TAG" "$ROOT/image/docker"

if [ "$SKIP_BUILD" != "1" ]; then
  docker run --rm --privileged \
    -v "$ROOT:/src:ro" \
    -v "$VOLUME:/work" \
    "$TAG" -lc "bash /src/image/scripts/build-desktop-image.sh"
fi

docker run --rm --privileged \
  -e "GATE_TIMEOUT=$GATE_TIMEOUT" \
  -v "$ROOT:/src:ro" \
  -v "$VOLUME:/work" \
  "$TAG" -lc "bash /src/image/scripts/run-compositor-gate.sh"

mkdir -p "$ROOT/out"
docker run --rm \
  -v "$VOLUME:/work" \
  -v "$ROOT/out:/out" \
  "$TAG" -lc "cp /work/out/gate-screen.png /work/out/gate-serial.log /work/out/gate-monitor-response.txt /out/ 2>/dev/null || true"
