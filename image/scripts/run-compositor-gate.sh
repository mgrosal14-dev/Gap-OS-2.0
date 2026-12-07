#!/bin/bash
# Phase 2C compositor gate: boot the desktop image, wait for the gate marker,
# capture a framebuffer screenshot, and report pass/fail.
#
# Runs inside the build container. The guest uses the virtio GPU; KWin picks
# its DRM backend. If KWin cannot modeset, the gate fails and the serial log
# contains the compositor's own diagnostics.

set -euo pipefail

OUT="${OUT:-/work/out}"
IMG="${1:-$OUT/gap-os-gate.img}"
GATE_TIMEOUT="${GATE_TIMEOUT:-600}"
LOG="$OUT/gate-serial.log"
SHOT="$OUT/gate-screen.png"
MON="$OUT/gate-monitor.sock"
RESP="$OUT/gate-monitor-response.txt"

[ -f "$IMG" ] || { echo "Image not found: $IMG" >&2; exit 1; }

if [ -f /usr/share/OVMF/OVMF_CODE_4M.fd ]; then
  OVMF_CODE=/usr/share/OVMF/OVMF_CODE_4M.fd
  OVMF_VARS=/usr/share/OVMF/OVMF_VARS_4M.fd
elif [ -f /usr/share/OVMF/OVMF_CODE.fd ]; then
  OVMF_CODE=/usr/share/OVMF/OVMF_CODE.fd
  OVMF_VARS=/usr/share/OVMF/OVMF_VARS.fd
else
  echo "OVMF firmware not found" >&2
  exit 1
fi

cp "$OVMF_VARS" "$OUT/OVMF_VARS.fd"
rm -f "$LOG" "$SHOT" "$MON" "$RESP"

echo "Booting gate image $IMG"
qemu-system-x86_64 \
  -machine q35 \
  -accel tcg -cpu max \
  -m 3072 -smp 4 \
  -vga none \
  -device virtio-vga \
  -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" \
  -drive if=pflash,format=raw,file="$OUT/OVMF_VARS.fd" \
  -drive file="$IMG",format=raw,if=virtio \
  -net none \
  -display none \
  -serial "file:$LOG" \
  -monitor "unix:$MON,server=on,wait=off" \
  -no-reboot &
QEMU_PID=$!

cleanup() {
  kill "$QEMU_PID" 2>/dev/null || true
  wait "$QEMU_PID" 2>/dev/null || true
}
trap cleanup EXIT

READY=0
DEADLINE=$((SECONDS + GATE_TIMEOUT))
while [ "$SECONDS" -lt "$DEADLINE" ]; do
  if grep -q "GAP_COMPOSITOR_FAIL" "$LOG" 2>/dev/null; then
    echo "Gate reported failure:"
    grep -A 40 "GAP_COMPOSITOR_FAIL" "$LOG" || true
    exit 1
  fi
  if grep -q "GAP_COMPOSITOR_READY" "$LOG" 2>/dev/null; then
    READY=1
    break
  fi
  if ! kill -0 "$QEMU_PID" 2>/dev/null; then
    echo "QEMU exited before the gate marker appeared"
    break
  fi
  sleep 2
done

if [ "$READY" -ne 1 ]; then
  echo "GATE CHECK: FAIL (no compositor marker within ${GATE_TIMEOUT}s)"
  echo "Last 60 serial lines:"
  tail -60 "$LOG" || true
  exit 1
fi

echo "Compositor marker found after ${SECONDS}s; capturing framebuffer"
sleep 4

printf 'screendump %s\n' "$SHOT" | socat - "UNIX-CONNECT:$MON" > "$RESP" 2>&1 || true
sleep 2

SIZE=0
if [ -f "$SHOT" ]; then
  SIZE=$(stat -c %s "$SHOT")
fi

echo "Screenshot: $SHOT ($SIZE bytes)"
if [ -s "$RESP" ]; then
  echo "Monitor response:"
  sed -n '1,20p' "$RESP"
fi

if [ "$SIZE" -lt 5000 ]; then
  echo "GATE CHECK: FAIL (screenshot missing or implausibly small)"
  echo "Last 60 serial lines:"
  tail -60 "$LOG" || true
  exit 1
fi

echo "GATE CHECK: PASS (compositor ready and framebuffer captured)"
