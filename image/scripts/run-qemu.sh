#!/bin/bash
# Boot the GAP OS base image in QEMU and assert the boot marker.
# Runs inside the build container (TCG is used when /dev/kvm is unavailable).
#
# The test exits as soon as the marker appears instead of waiting for the
# full timeout, so a healthy boot is reported in seconds of guest time.

set -euo pipefail

OUT="${OUT:-/work/out}"
IMG="${1:-$OUT/gap-os-dev.img}"
BOOT_TIMEOUT="${BOOT_TIMEOUT:-300}"
LOG="$OUT/serial.log"
MARKER="${MARKER:-GAP_OS_BOOT_OK}"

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
rm -f "$LOG"

ACCEL=()
if [ -e /dev/kvm ] && [ -w /dev/kvm ]; then
  ACCEL=(-enable-kvm -cpu host)
else
  ACCEL=(-accel tcg -cpu max)
fi

echo "Booting $IMG with ${ACCEL[*]}"
echo "Serial log: $LOG"

qemu-system-x86_64 \
  -machine q35 \
  "${ACCEL[@]}" \
  -m 2048 \
  -smp 2 \
  -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" \
  -drive if=pflash,format=raw,file="$OUT/OVMF_VARS.fd" \
  -drive file="$IMG",format=raw,if=virtio \
  -net none \
  -display none \
  -serial "file:$LOG" \
  -monitor none \
  -no-reboot &
QEMU_PID=$!

cleanup() {
  kill "$QEMU_PID" 2>/dev/null || true
  wait "$QEMU_PID" 2>/dev/null || true
}
trap cleanup EXIT

DEADLINE=$((SECONDS + BOOT_TIMEOUT))
while [ "$SECONDS" -lt "$DEADLINE" ]; do
  if grep -q "$MARKER" "$LOG" 2>/dev/null; then
    echo "BOOT CHECK: PASS ($MARKER found after ${SECONDS}s)"
    exit 0
  fi
  if ! kill -0 "$QEMU_PID" 2>/dev/null; then
    echo "QEMU exited before the marker appeared"
    break
  fi
  sleep 2
done

echo "BOOT CHECK: FAIL ($MARKER not found within ${BOOT_TIMEOUT}s)"
echo "Last 80 serial lines:"
tail -80 "$LOG" || true
exit 1
