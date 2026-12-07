#!/bin/bash
# GAP OS Phase 2C compositor gate session.
#
# Runs on tty1 after autologin. Starts KWin standalone (no Plasma Shell),
# then a LayerShellQt panel and a normal Qt 6 Wayland client. Captures the
# compositor output through KWin's ScreenShot2 D-Bus API and prints a marker
# to the serial console only when the clients are alive and the frame is real.
#
# This is a test fixture. It is not the GAP Shell.

set -u

LOG_DIR=/var/log/gap-gate
mkdir -p "$LOG_DIR"
exec >>"$LOG_DIR/session.log" 2>&1
set -x

export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=GAP-Gate
export QT_QPA_PLATFORM=wayland
export QT_LOGGING_RULES="qt.qpa.wayland=true"

# Gate-only escape hatch. The helper has a desktop file, but KService's cache
# is not built in this minimal image. Real GAP screenshots use the permission
# check with the installed desktop file.
export KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1

mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"

# KWin registers its screenshot service on the session bus, and the helper
# connects to the same bus. A private bus keeps the gate independent of
# whether systemd's user manager has started dbus.socket yet.
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/gap-gate-bus"
rm -f "$XDG_RUNTIME_DIR/gap-gate-bus"
dbus-daemon --session --address="$DBUS_SESSION_BUS_ADDRESS" \
    --fork --print-pid > "$LOG_DIR/dbus.pid" 2>/dev/null || true

GATE_DIR=/usr/local/share/gap-gate
SOCKET=gap-gate
SHOT=/home/gap/gate-screen.png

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

start_kwin() {
    local backend="$1"
    local compose="${2:-}"
    local -a args=(--xwayland --no-lockscreen --socket "$SOCKET")

    case "$backend" in
        drm) args+=(--drm) ;;
        virtual) args+=(--virtual --width 1280 --height 800) ;;
        *) return 1 ;;
    esac

    rm -f "$XDG_RUNTIME_DIR/$SOCKET"
    if [ -n "$compose" ]; then
        KWIN_COMPOSE="$compose" kwin_wayland "${args[@]}" &
    else
        kwin_wayland "${args[@]}" &
    fi
    KWIN_PID=$!

    # Wait for the socket, then verify KWin is still alive. A compositor that
    # creates its socket and immediately exits (for example because its DRM
    # backend found no render node) must not be treated as ready.
    for _ in $(seq 1 300); do
        if [ -S "$XDG_RUNTIME_DIR/$SOCKET" ]; then
            sleep 2
            kill -0 "$KWIN_PID" 2>/dev/null && return 0
            return 1
        fi
        kill -0 "$KWIN_PID" 2>/dev/null || return 1
        sleep 0.2
    done
    return 1
}

stop_kwin() {
    if [ -n "${KWIN_PID:-}" ]; then
        kill "$KWIN_PID" 2>/dev/null || true
        for _ in $(seq 1 50); do
            kill -0 "$KWIN_PID" 2>/dev/null || break
            sleep 0.1
        done
        kill -9 "$KWIN_PID" 2>/dev/null || true
        wait "$KWIN_PID" 2>/dev/null || true
    fi
    KWIN_PID=
}

try_kwin() {
    local label="$1"
    local backend="$2"
    local compose="${3:-}"

    if start_kwin "$backend" "$compose"; then
        marker "GAP_COMPOSITOR_BACKEND $label"
        return 0
    fi
    stop_kwin
    return 1
}

# Prefer the real DRM backend. The CI container's QEMU has no GPU/EGL display
# backend, so plain virtio-vga provides no render node and this is expected to
# fall through to KWin's virtual backend. On real hardware the first branch is
# the one that runs.
if try_kwin drm drm; then
    :
elif try_kwin drm-qpainter drm Q; then
    :
else
    marker "GAP_COMPOSITOR_DRM_UNAVAILABLE"
    if try_kwin virtual virtual; then
        :
    elif try_kwin virtual-qpainter virtual Q; then
        :
    else
        marker "GAP_COMPOSITOR_FAIL kwin-start"
        tail -60 "$LOG_DIR/session.log" > "$CONSOLE" 2>/dev/null || true
        exit 1
    fi
fi

export WAYLAND_DISPLAY="$SOCKET"

QT_WAYLAND_SHELL_INTEGRATION=layer-shell qml6 "$GATE_DIR/Panel.qml" &
PANEL_PID=$!

qml6 "$GATE_DIR/TestWindow.qml" &
APP_PID=$!

sleep 10

STATUS=0
kill -0 "$KWIN_PID" 2>/dev/null || STATUS=1
kill -0 "$PANEL_PID" 2>/dev/null || STATUS=1
kill -0 "$APP_PID" 2>/dev/null || STATUS=1

SHOT_SIZE=0
if [ "$STATUS" -eq 0 ]; then
    rm -f "$SHOT"
    if gap-screenshot "$SHOT"; then
        sync
    fi
    SHOT_SIZE=$(stat -c %s "$SHOT" 2>/dev/null || echo 0)
fi

if [ "$STATUS" -ne 0 ]; then
    marker "GAP_COMPOSITOR_FAIL client-exited"
    tail -60 "$LOG_DIR/session.log" > "$CONSOLE" 2>/dev/null || true
elif [ "$SHOT_SIZE" -lt 5000 ]; then
    marker "GAP_COMPOSITOR_FAIL screenshot-missing"
    tail -60 "$LOG_DIR/session.log" > "$CONSOLE" 2>/dev/null || true
else
    marker "GAP_COMPOSITOR_READY"
fi

wait
