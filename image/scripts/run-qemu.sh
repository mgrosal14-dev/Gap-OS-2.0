#!/bin/bash
# Boot the GAP OS base image in QEMU and capture serial output.
# Runs inside the build container (TCG is used when /dev/kvm is unavailable).

set -euo pipefail

OUT="${OUT:-/work/out}"
IMG="${1:-$OUT/gap-os-dev.img}"
BOOT_TIMEOUT="${BOOT_TIMEOUT:-300}"
LOG="$OUT/serial.log"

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

set +e
timeout "$BOOT_TIMEOUT" qemu-system-x86_64 \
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
  -no-reboot
STATUS=$?
set -e

if [ "$STATUS" -ne 0 ] && [ "$STATUS" -ne 124 ]; then
  echo "QEMU exited with status $STATUS" >&2
fi

if grep -q "GAP_OS_BOOT_OK" "$LOG"; then
  echo "BOOT CHECK: PASS (GAP_OS_BOOT_OK found)"
  exit 0
fi

echo "BOOT CHECK: FAIL (GAP_OS_BOOT_OK not found)"
echo "Last 80 serial lines:"
tail -80 "$LOG" || true
exit 1
