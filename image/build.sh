#!/usr/bin/env bash
# GAP OS Phase 2A build wrapper for Linux hosts with Docker.
# For Windows, use image/build.ps1.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TAG="gap-os-build:phase2"
VOLUME="gap-os-build"
BOOT="${BOOT:-0}"
EXPORT="${EXPORT:-0}"
BOOT_TIMEOUT="${BOOT_TIMEOUT:-300}"

docker build -t "$TAG" "$ROOT/image/docker"

docker run --rm --privileged \
  -v "$ROOT:/src:ro" \
  -v "$VOLUME:/work" \
  "$TAG" -lc "bash /src/image/scripts/build-base-image.sh"

if [ "$BOOT" = "1" ]; then
  docker run --rm --privileged \
    -e "BOOT_TIMEOUT=$BOOT_TIMEOUT" \
    -v "$ROOT:/src:ro" \
    -v "$VOLUME:/work" \
    "$TAG" -lc "bash /src/image/scripts/run-qemu.sh"
fi

if [ "$EXPORT" = "1" ]; then
  mkdir -p "$ROOT/out"
  docker run --rm \
    -v "$VOLUME:/work" \
    -v "$ROOT/out:/out" \
    "$TAG" -lc "cp /work/out/gap-os-dev.img /work/out/serial.log /out/ 2>/dev/null || true"
fi
