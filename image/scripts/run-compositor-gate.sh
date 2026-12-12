#!/bin/bash
# Boot the Phase 2A desktop test image, send input over QMP, and extract the
# guest's test results and compositor screenshots.
#
# Runs inside the build container. The guest tries KWin's DRM backend first.
# If the guest cannot acquire DRM, virtual output can record partial results.
# Screenshots are captured inside the guest through KWin's ScreenShot2 API.

set -euo pipefail

OUT="${OUT:-/work/out}"
IMG="${1:-$OUT/gap-os-gate.img}"
GATE_TIMEOUT="${GATE_TIMEOUT:-600}"
GATE_GRAPHICS="${GATE_GRAPHICS:-virgl}"
LOG="$OUT/gate-serial.log"
SHOT="$OUT/gate-screen.png"
SESSION_LOG="$OUT/gate-session.log"
STABLE_SHOT="$OUT/gate-screen-stable.png"
PACKAGES="$OUT/gate-packages.tsv"
QMP="$OUT/gate-qmp.sock"
INPUT_LOG="$OUT/gate-input.log"
MOUNT_DIR=/mnt/gate-root

rm -f "$LOG" "$SHOT" "$SESSION_LOG" "$STABLE_SHOT" "$PACKAGES" "$QMP" "$INPUT_LOG" "$OUT/gate-shutdown.log" "$OUT/gate-xvfb.log"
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

QEMU_PID=
XVFB_PID=
stop_qemu() {
  if [ -n "$QEMU_PID" ]; then
    if [ -S "$QMP" ] && kill -0 "$QEMU_PID" 2>/dev/null; then
      printf '%s\n' '{"execute":"qmp_capabilities"}' '{"execute":"system_powerdown"}' |
        timeout 3 socat - "UNIX-CONNECT:$QMP" >> "$OUT/gate-shutdown.log" 2>&1 || true
      for _ in $(seq 1 20); do
        kill -0 "$QEMU_PID" 2>/dev/null || break
        sleep 1
      done
    fi
    kill "$QEMU_PID" 2>/dev/null || true
    wait "$QEMU_PID" 2>/dev/null || true
    QEMU_PID=
  fi
  sync
}

cleanup() {
  stop_qemu
  if [ -n "$XVFB_PID" ]; then
    kill "$XVFB_PID" 2>/dev/null || true
    wait "$XVFB_PID" 2>/dev/null || true
  fi
  umount "$MOUNT_DIR" 2>/dev/null || true
  rm -f "$QMP"
}
trap cleanup EXIT

extract_artifacts() {
  local start offset

  # A failed boot on a reused image must never export a previous run's evidence.
  grep -q 'GAP_GATE_SESSION_START' "$LOG" 2>/dev/null || return 1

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
  cp "$MOUNT_DIR/home/gap/gate-screen-stable.png" "$STABLE_SHOT" 2>/dev/null || true
  cp "$MOUNT_DIR/var/log/gap-gate/session.log" "$SESSION_LOG" 2>/dev/null || true
  cp "$MOUNT_DIR/var/log/gap-gate/packages.tsv" "$PACKAGES" 2>/dev/null || true
  umount "$MOUNT_DIR" || true
}

echo "Booting gate image $IMG"
case "$GATE_GRAPHICS" in
  virtio) graphics=(-device virtio-vga -display none) ;;
  virgl)
    # The gate container has its own X socket. Mesa provides the host GL
    # context in software, while KWin still sees a DRM render node in the guest.
    export DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1
    Xvfb "$DISPLAY" -screen 0 1280x1024x24 -nolisten tcp > "$OUT/gate-xvfb.log" 2>&1 &
    XVFB_PID=$!
    for _ in $(seq 1 50); do
      [ ! -S /tmp/.X11-unix/X99 ] || break
      kill -0 "$XVFB_PID" 2>/dev/null || break
      sleep 0.2
    done
    if [ ! -S /tmp/.X11-unix/X99 ]; then
      cat "$OUT/gate-xvfb.log" >&2
      echo 'Could not start the virtual X display for virgl' >&2
      exit 1
    fi
    graphics=(-device virtio-vga-gl -display sdl,gl=on)
    ;;
  *) echo "Unknown GATE_GRAPHICS: $GATE_GRAPHICS" >&2; exit 2 ;;
esac
qemu-system-x86_64 \
  -machine q35 \
  -accel tcg -cpu max \
  -m 3072 -smp 4 \
  -vga none \
  "${graphics[@]}" \
  -device qemu-xhci -device usb-tablet \
  -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" \
  -drive if=pflash,format=raw,file="$OUT/OVMF_VARS.fd" \
  -drive file="$IMG",format=raw,if=virtio \
  -net none \
  -serial "file:$LOG" \
  -qmp "unix:$QMP,server=on,wait=off" \
  -monitor none \
  -no-reboot &
QEMU_PID=$!

send_input() {
  {
    printf '%s\n' '{"execute":"qmp_capabilities"}'
    printf '%s\n' '{"execute":"input-send-event","arguments":{"events":[{"type":"abs","data":{"axis":"x","value":16384}},{"type":"abs","data":{"axis":"y","value":16384}}]}}'
    sleep 1
    printf '%s\n' '{"execute":"input-send-event","arguments":{"events":[{"type":"btn","data":{"down":true,"button":"left"}}]}}'
    sleep 0.2
    printf '%s\n' '{"execute":"input-send-event","arguments":{"events":[{"type":"btn","data":{"down":false,"button":"left"}}]}}'
    sleep 0.5
    printf '%s\n' '{"execute":"send-key","arguments":{"keys":[{"type":"qcode","data":"k"}]}}'
    sleep 1
  } | socat - "UNIX-CONNECT:$QMP" > "$INPUT_LOG"
}

READY=0
INPUT_SENT=0
START=$SECONDS
DEADLINE=$((SECONDS + GATE_TIMEOUT))
while [ "$SECONDS" -lt "$DEADLINE" ]; do
  if [ "$INPUT_SENT" -eq 0 ] && grep -q '^GAP_GATE_INPUT_READY' "$LOG" 2>/dev/null; then
    send_input || echo 'Could not submit input through QMP'
    INPUT_SENT=1
  fi
  if grep -q '^GAP_COMPOSITOR_FAIL' "$LOG" 2>/dev/null; then
    echo "Gate reported failure:"
    grep -A 60 "GAP_COMPOSITOR_FAIL" "$LOG" || true
    break
  fi
  if grep -q '^GAP_COMPOSITOR_READY' "$LOG" 2>/dev/null; then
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
  echo "GATE CHECK: FAIL (no passing result; elapsed $((SECONDS - START))s)"
  if [ -f "$LOG" ]; then
    echo "Last 80 serial lines:"
    tail -80 "$LOG" || true
  fi
  if [ -f "$SESSION_LOG" ]; then
    echo "Last 80 session lines:"
    tail -80 "$SESSION_LOG" || true
  fi
  exit 1
fi

echo "Compositor marker found after $((SECONDS - START))s; stopping QEMU"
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
grep -E "^GAP_(COMPOSITOR_BACKEND|COMPOSITOR_READY|GATE_RESULT)" "$LOG"
echo "GATE CHECK: PASS (standalone compositor, input, window management, desktops, rendering and stability)"
