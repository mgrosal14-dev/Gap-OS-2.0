#!/bin/bash
# Build the small Qt helpers that must be compiled on the build host and
# installed into the target root filesystem.
#
# Called by build-base-image.sh through PRE_IMAGE_HOOK, after the rootfs has
# been configured but before the filesystem images are created.

set -euo pipefail

ROOTFS="${ROOTFS:?ROOTFS must be set}"
SRC="${SRC:-/src}"

BUILD_DIR=/tmp/gap-gate-tools
mkdir -p "$BUILD_DIR"

echo "Compiling gap-screenshot"
g++ -std=c++17 -O2 -fPIC -Wall -Wextra \
    -o "$BUILD_DIR/gap-screenshot" \
    "$SRC/desktop/gate/gap-screenshot.cpp" \
    $(pkg-config --cflags --libs Qt6DBus Qt6Gui)

install -D -m 0755 "$BUILD_DIR/gap-screenshot" "$ROOTFS/usr/local/bin/gap-screenshot"

# KWin's ScreenShot2 interface checks the caller's desktop file for
# X-KDE-DBUS-Restricted-Interfaces. The gate bypasses the check, but a real
# GAP screenshot tool will need this entry.
install -d "$ROOTFS/usr/share/applications"
cat > "$ROOTFS/usr/share/applications/gap-screenshot.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=GAP Screenshot
Comment=Capture the GAP desktop
Exec=/usr/local/bin/gap-screenshot
X-KDE-DBUS-Restricted-Interfaces=org.kde.KWin.ScreenShot2
NoDisplay=true
EOF

echo "Installed gap-screenshot into $ROOTFS"
