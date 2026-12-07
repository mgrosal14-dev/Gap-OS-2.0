#!/bin/bash
# Phase 2C compositor gate: boot the desktop image, wait for the gate marker,
# extract the in-guest screenshot, and report pass/fail.
#
# Runs inside the build container. The guest tries KWin's DRM backend first.
# When QEMU cannot provide a render node (as in this CI container), the gate
# falls back to KWin's virtual backend. The screenshot is captured inside the
# guest through KWin's ScreenShot2 D-Bus API, so it is the compositor's actual
# output rather than the text console framebuffer.

set -euo pipefail

OUT="${OUT:-/work/out}"
IMG="${1:-$OUT/gap-os-gate.img}"
GATE_TIMEOUT="${GATE_TIMEOUT:-600}"
LOG="$OUT/gate-serial.log"
SHOT="$OUT/gate-screen.png"
SESSION_LOG="$OUT/gate-session.log"
MOUNT_DIR=/mnt/gate-root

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
rm -f "$LOG" "$SHOT" "$SESSION_LOG"

QEMU_PID=
stop_qemu() {
  if [ -n "$QEMU_PID" ]; then
    kill "$QEMU_PID" 2>/dev/null || true
    wait "$QEMU_PID" 2>/dev/null || true
    QEMU_PID=
  fi
  sync
}

cleanup() {
  stop_qemu
  umount "$MOUNT_DIR" 2>/dev/null || true
}
trap cleanup EXIT

extract_artifacts() {
  local start offset

  start="$(sgdisk -p "$IMG" | awk '$1 == 2 { print $2; exit }')"
  if [ -z "$start" ]; then
    echo "Could not find the root partition in $IMG" >&2
    return 1
  fi
  offset=$((start * 512))

  mkdir -p "$MOUNT_DIR"
  if ! mount -o loop,ro,offset="$offset" "$IMG" "$MOUNT_DIR"; then
    echo "Could not mount the root partition" >&2
    return 1
  fi

  cp "$MOUNT_DIR/home/gap/gate-screen.png" "$SHOT" 2>/dev/null || true
  cp "$MOUNT_DIR/var/log/gap-gate/session.log" "$SESSION_LOG" 2>/dev/null || true
  umount "$MOUNT_DIR" || true
}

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
  -monitor none \
  -no-reboot &
QEMU_PID=$!

READY=0
DEADLINE=$((SECONDS + GATE_TIMEOUT))
while [ "$SECONDS" -lt "$DEADLINE" ]; do
  if grep -q "GAP_COMPOSITOR_FAIL" "$LOG" 2>/dev/null; then
    echo "Gate reported failure:"
    grep -A 60 "GAP_COMPOSITOR_FAIL" "$LOG" || true
    break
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
  stop_qemu
  extract_artifacts || true
  echo "GATE CHECK: FAIL (no compositor-ready marker within ${GATE_TIMEOUT}s)"
  echo "Last 80 serial lines:"
  tail -80 "$LOG" || true
  if [ -f "$SESSION_LOG" ]; then
    echo "Last 80 session lines:"
    tail -80 "$SESSION_LOG" || true
  fi
  exit 1
fi

echo "Compositor marker found after ${SECONDS}s; stopping QEMU"
sleep 3
stop_qemu

extract_artifacts || true

SIZE=0
if [ -f "$SHOT" ]; then
  SIZE=$(stat -c %s "$SHOT")
fi

echo "Screenshot: $SHOT ($SIZE bytes)"
if [ "$SIZE" -lt 5000 ]; then
  echo "GATE CHECK: FAIL (screenshot missing or implausibly small)"
  echo "Last 80 serial lines:"
  tail -80 "$LOG" || true
  if [ -f "$SESSION_LOG" ]; then
    echo "Last 80 session lines:"
    tail -80 "$SESSION_LOG" || true
  fi
  exit 1
fi

if ! file -b "$SHOT" | grep -q '^PNG image data'; then
  echo "GATE CHECK: FAIL (screenshot is not a PNG)"
  file "$SHOT" || true
  exit 1
fi

echo "Serial evidence:"
grep -E "GAP_COMPOSITOR_BACKEND|GAP_COMPOSITOR_DRM_UNAVAILABLE|GAP_COMPOSITOR_READY" "$LOG" || true
echo "GATE CHECK: PASS (compositor ready and screenshot captured)"
