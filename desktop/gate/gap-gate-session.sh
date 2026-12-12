#!/bin/bash
# GAP OS Phase 2A standalone KWin validation session.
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
exec >"$LOG_DIR/session.log" 2>&1

export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=GAP-Gate
export QT_QPA_PLATFORM=wayland
export QT_LOGGING_RULES="qt.qpa.wayland=true;js.debug=true"
export XCURSOR_THEME=breeze_cursors XCURSOR_SIZE=24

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
if ! dbus-daemon --session --address="$DBUS_SESSION_BUS_ADDRESS" \
    --fork --print-pid > "$LOG_DIR/dbus.pid"; then
    printf '%s\n' 'GAP_COMPOSITOR_FAIL session-bus' > /dev/ttyS0
    exit 1
fi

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
loginctl show-session self -p Id -p Seat -p VTNr -p Active -p Type -p Remote
loginctl --no-ask-password activate self
dpkg-query -W -f='${Package}\t${Version}\n' > "$LOG_DIR/packages.tsv"
rm -f "$SHOT" /home/gap/gate-screen-stable.png

start_kwin() {
    local backend="$1"
    local compose="${2:-}"
    local deadline=$((SECONDS + 45))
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
    while [ "$SECONDS" -lt "$deadline" ]; do
        if [ -S "$XDG_RUNTIME_DIR/$SOCKET" ] &&
            busctl --user --timeout=2 status org.kde.KWin >/dev/null 2>&1; then
            sleep 2
            kill -0 "$KWIN_PID" 2>/dev/null
            return $?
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
        BACKEND="$backend"
        marker "GAP_COMPOSITOR_BACKEND $label"
        return 0
    fi
    stop_kwin
    return 1
}

# Use the DRM backend for the full gate, including libinput. Virtual output
# can still provide compositor diagnostics if the guest cannot acquire DRM.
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
export QT_QUICK_BACKEND=software

QT_WAYLAND_SHELL_INTEGRATION=layer-shell qml6 "$GATE_DIR/Panel.qml" &
PANEL_PID=$!

qml6 "$GATE_DIR/TestWindow.qml" &
APP_PID=$!

session_alive() {
    kill -0 "$KWIN_PID" "$PANEL_PID" "$APP_PID" 2>/dev/null && ! pgrep -x plasmashell >/dev/null
}

result() {
    local line="GAP_GATE_RESULT $1 $2"
    printf '%s\n' "$line"
    marker "$line"
}

sleep 8
if ! session_alive; then
    marker "GAP_COMPOSITOR_FAIL client-exited-or-plasma-running"
    tail -60 "$LOG_DIR/session.log" > "$CONSOLE"
    exit 1
fi
result standalone PASS

if [ "$BACKEND" = drm ]; then
    marker "GAP_GATE_INPUT_READY"
    for _ in $(seq 1 25); do
        if grep -q 'GAP_INPUT_MOUSE' "$LOG_DIR/session.log" && grep -q 'GAP_INPUT_KEYBOARD K' "$LOG_DIR/session.log"; then
            break
        fi
        sleep 1
    done
    grep -q 'GAP_INPUT_MOUSE' "$LOG_DIR/session.log" && result mouse PASS || result mouse FAIL
    grep -q 'GAP_INPUT_KEYBOARD K' "$LOG_DIR/session.log" && result keyboard PASS || result keyboard FAIL
else
    result mouse SKIP
    result keyboard SKIP
fi

if timeout 45 gap-screenshot "$SHOT" --verify-fixtures; then
    result rendering PASS
else
    result rendering FAIL
fi

script_id=$(busctl --user --timeout=10 call org.kde.KWin /Scripting org.kde.kwin.Scripting loadScript ss "$GATE_DIR/WindowChecks.js" gap-window-checks)
if [[ "$script_id" =~ ^i\ ([0-9]+)$ ]] &&
    busctl --user --timeout=10 call org.kde.KWin "/Scripting/Script${BASH_REMATCH[1]}" org.kde.kwin.Script run; then
    for _ in $(seq 1 25); do
        grep -q 'GAP_WM_DONE' "$LOG_DIR/session.log" && break
        sleep 1
    done
fi
for test in window-create window-move window-resize window-maximize window-unmaximize window-minimize window-unminimize desktop-switch-away desktop-switch-back; do
    grep -q "GAP_WM_RESULT $test PASS " "$LOG_DIR/session.log" && result "$test" PASS || result "$test" FAIL
done

result stability-start RUN
sleep 20
if session_alive && timeout 45 gap-screenshot /home/gap/gate-screen-stable.png --verify-fixtures && session_alive; then
    result stability PASS
else
    result stability FAIL
fi
sync
if grep -Eq '^GAP_GATE_RESULT [a-z-]+ (FAIL|SKIP)$' "$LOG_DIR/session.log"; then
    marker "GAP_COMPOSITOR_FAIL required-checks"
else
    marker "GAP_COMPOSITOR_READY"
fi
wait "$KWIN_PID"
