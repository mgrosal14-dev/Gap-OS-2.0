#!/bin/bash
# Post-configuration for the standalone KWin test profile.
#
# Installs the compositor gate fixtures and an autologin session on tty1.
# Runs inside the build container with the target root filesystem as $1.

set -euo pipefail

ROOTFS="$1"
GATE_SRC=/src/desktop/gate

install -d -m 0755 "$ROOTFS/usr/local/share/gap-gate"
install -m 0644 "$GATE_SRC/Panel.qml" "$ROOTFS/usr/local/share/gap-gate/Panel.qml"
install -m 0644 "$GATE_SRC/TestWindow.qml" "$ROOTFS/usr/local/share/gap-gate/TestWindow.qml"
install -m 0644 "$GATE_SRC/WindowChecks.js" "$ROOTFS/usr/local/share/gap-gate/WindowChecks.js"
install -m 0755 "$GATE_SRC/gap-gate-session.sh" "$ROOTFS/usr/local/bin/gap-gate-session"

# Persistent session log so the gate runner can extract it from the disk image
# after QEMU stops. /tmp may be a tmpfs in a future image.
chroot "$ROOTFS" install -d -o gap -g gap -m 0755 /var/log/gap-gate

# KWin needs access to DRM devices when it uses the DRM backend.
# dialout allows the session to write markers to the serial console.
chroot "$ROOTFS" getent group render >/dev/null || chroot "$ROOTFS" groupadd -r render
chroot "$ROOTFS" usermod -aG video,render,dialout gap
# The gate owns the serial output. A login prompt can splice terminal bytes
# into the test records and is unnecessary on this isolated test profile.
ln -sf /dev/null "$ROOTFS/etc/systemd/system/serial-getty@ttyS0.service"

# Autologin on tty1 so the gate session runs without a manual login.
install -d -m 0755 "$ROOTFS/etc/systemd/system/getty@tty1.service.d"
cat > "$ROOTFS/etc/systemd/system/getty@tty1.service.d/autologin.conf" <<'EOF'
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin gap --noclear %I $TERM
Restart=no
EOF

cat > "$ROOTFS/home/gap/.bash_profile" <<'EOF'
if [ -z "${WAYLAND_DISPLAY:-}" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec /usr/local/bin/gap-gate-session
fi
EOF
chroot "$ROOTFS" chown gap:gap /home/gap/.bash_profile
chmod 0644 "$ROOTFS/home/gap/.bash_profile"

install -d -m 0755 "$ROOTFS/home/gap/.config"
cat > "$ROOTFS/home/gap/.config/kwinrc" <<'EOF'
[Desktops]
Number=2
Rows=1

[Windows]
Placement=Centered

[Plugins]
overviewEnabled=false
EOF
chroot "$ROOTFS" chown gap:gap /home/gap/.config /home/gap/.config/kwinrc

cat > "$ROOTFS/etc/gap-gate-profile" <<'EOF'
GAP OS Phase 2A standalone KWin validation profile
Compositor: kwin_wayland (standalone, no Plasma Shell)
Panel: LayerShellQt QML fixture
Client: Qt 6 Wayland QML fixture
EOF
