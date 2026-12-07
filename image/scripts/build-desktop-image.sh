#!/bin/bash
# Build the Phase 2C compositor gate image.
#
# This is the base image plus KWin (standalone, no Plasma Shell), the Qt 6
# Wayland runtime, LayerShellQt, and the gate fixtures under desktop/gate/.
# It exists to answer one question: can GAP's chosen compositor foundation
# host a layer-shell panel and a normal Qt client on Wayland?
#
# It is not the GAP Shell and not a release image.

set -euo pipefail

export PROFILE=desktop
export IMAGE_NAME="${IMAGE_NAME:-gap-os-gate.img}"
export ROOT_SIZE_MB="${ROOT_SIZE_MB:-5120}"
export POST_CONFIG=/src/image/scripts/configure-desktop.sh
export PRE_IMAGE_HOOK=/src/image/scripts/build-gate-tools.sh
export EXTRA_PACKAGES="${EXTRA_PACKAGES:-kwin-wayland,layer-shell-qt,liblayershellqtinterface6,qml6-module-org-kde-layershell,qml-qt6,qml6-module-qtquick,qml6-module-qtquick-window,qml6-module-qtquick-controls,qt6-wayland,libqt6waylandclient6,xwayland,xauth,x11-apps,dbus-user-session,fonts-dejavu-core,libgl1-mesa-dri,libegl-mesa0}"

exec bash /src/image/scripts/build-base-image.sh
