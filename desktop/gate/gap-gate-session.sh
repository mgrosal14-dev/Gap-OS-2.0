#!/bin/bash
# GAP OS Phase 2C compositor gate session.
#
# Runs on tty1 after autologin. Starts KWin standalone (no Plasma Shell),
# then a LayerShellQt panel and a normal Qt 6 Wayland client. Prints a marker
# to the serial console only when all three processes are alive.
#
# This is a test fixture. It is not the GAP Shell.

set -u

LOG_DIR=/tmp/gap-gate
mkdir -p "$LOG_DIR"
exec >>"$LOG_DIR/session.log" 2>&1
set -x

export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=GAP-Gate
export QT_QPA_PLATFORM=wayland
export QT_LOGGING_RULES="qt.qpa.wayland=true"

mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"

GATE_DIR=/usr/local/share/gap-gate
SOCKET=gap-gate

# /dev/console is root-only; the serial port is group dialout, which the
# desktop profile adds the development user to.
CONSOLE=/dev/ttyS0
if [ ! -w "$CONSOLE" ]; then
    CONSOLE=/dev/console
fi

marker() {
    printf '%s\n' "$1" > "$CONSOLE"
}

marker "GAP_GATE_SESSION_START"

# KWin's launcher may carry file capabilities. Strip them at image build time;
# if they are still present and the environment cannot grant them, run the
# wrapper without capabilities rather than failing to exec.
start_kwin() {
    kwin_wayland --xwayland --no-lockscreen --socket "$SOCKET" &
    KWIN_PID=$!

    for _ in $(seq 1 150); do
        [ -S "$XDG_RUNTIME_DIR/$SOCKET" ] && return 0
        kill -0 "$KWIN_PID" 2>/dev/null || return 1
        sleep 0.2
    done
    return 1
}

if ! start_kwin; then
    # Retry with the QPainter compositing backend. This avoids a GL/EGL
    # failure on virtual GPUs while still exercising KWin's DRM backend.
    marker "GAP_COMPOSITOR_RETRY qpainter"
    tail -30 "$LOG_DIR/session.log" > "$CONSOLE" 2>/dev/null || true
    rm -f "$XDG_RUNTIME_DIR/$SOCKET"
    if ! KWIN_COMPOSE=Q start_kwin; then
        marker "GAP_COMPOSITOR_FAIL kwin-socket-missing"
        tail -40 "$LOG_DIR/session.log" > "$CONSOLE" 2>/dev/null || true
        exit 1
    fi
fi

export WAYLAND_DISPLAY="$SOCKET"

QT_WAYLAND_SHELL_INTEGRATION=layer-shell qml6 "$GATE_DIR/Panel.qml" &
PANEL_PID=$!

qml6 "$GATE_DIR/TestWindow.qml" &
APP_PID=$!

sleep 8

STATUS=0
kill -0 "$KWIN_PID" 2>/dev/null || STATUS=1
kill -0 "$PANEL_PID" 2>/dev/null || STATUS=1
kill -0 "$APP_PID" 2>/dev/null || STATUS=1

if [ "$STATUS" -eq 0 ]; then
    marker "GAP_COMPOSITOR_READY"
else
    marker "GAP_COMPOSITOR_FAIL client-exited"
    tail -40 "$LOG_DIR/session.log" > "$CONSOLE" 2>/dev/null || true
fi

wait
