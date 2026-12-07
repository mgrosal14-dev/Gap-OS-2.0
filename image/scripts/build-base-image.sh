#!/bin/bash
# Build the first GAP OS base image inside the Debian build container.
#
# This produces a bootable UEFI disk image with:
#   - Debian 13 (trixie) minimal userland
#   - GAP OS identity
#   - Linux kernel + initramfs
#   - systemd-boot
#   - a serial-console boot marker for automated verification
#
# It does NOT include GAP Shell, KWin, GAP apps, the installer, or updates.
# Those are later Phase 2+ deliverables.

set -euo pipefail

SUITE="${SUITE:-trixie}"
MIRROR="${MIRROR:-http://deb.debian.org/debian}"
ROOTFS="${ROOTFS:-/work/rootfs}"
OUT="${OUT:-/work/out}"
ESP_SIZE_MB="${ESP_SIZE_MB:-512}"
ROOT_SIZE_MB="${ROOT_SIZE_MB:-3072}"
DEV_USER="${DEV_USER:-gap}"
DEV_PASSWORD="${DEV_PASSWORD:-gap}"

# Profile support: "base" produces the minimal image, "desktop" adds the
# compositor gate stack. Extra packages are appended to the debootstrap set.
PROFILE="${PROFILE:-base}"
IMAGE_NAME="${IMAGE_NAME:-gap-os-dev.img}"
EXTRA_PACKAGES="${EXTRA_PACKAGES:-}"
POST_CONFIG="${POST_CONFIG:-}"
PRE_IMAGE_HOOK="${PRE_IMAGE_HOOK:-}"

IMG="$OUT/$IMAGE_NAME"
ESP_IMG="$OUT/esp.img"
ROOT_IMG="$OUT/root.img"
ESP_ROOT="$OUT/esp-root"
ROOT_UUID="$(cat /proc/sys/kernel/random/uuid)"
DISK_GUID="$(cat /proc/sys/kernel/random/uuid)"

log() { printf '\n==> %s\n' "$*"; }
fail() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

unmount_pseudo() {
  for mountpoint in dev/pts dev proc sys; do
    if mountpoint -q "$ROOTFS/$mountpoint" 2>/dev/null; then
      umount -l "$ROOTFS/$mountpoint" 2>/dev/null || true
    fi
  done
}
cleanup() { unmount_pseudo; }
trap cleanup EXIT

[ "$(id -u)" -eq 0 ] || fail "build-base-image.sh must run as root inside the build container"

log "Preparing output directories"
rm -rf "$ROOTFS" "$ESP_ROOT" "$OUT"
mkdir -p "$ROOTFS" "$ESP_ROOT" "$OUT"

log "Bootstrapping Debian $SUITE (profile: $PROFILE)"
INCLUDE="systemd,systemd-sysv,dbus,udev,kmod,initramfs-tools,linux-image-amd64,systemd-boot,systemd-boot-efi,console-setup,locales,ca-certificates,iproute2,iputils-ping,less,nano,sudo,procps,psmisc,util-linux,e2fsprogs,dosfstools"
if [ -n "$EXTRA_PACKAGES" ]; then
  INCLUDE="$INCLUDE,$EXTRA_PACKAGES"
fi
debootstrap \
  --variant=minbase \
  --include="$INCLUDE" \
  "$SUITE" "$ROOTFS" "$MIRROR"

log "Mounting pseudo-filesystems for chroot configuration"
mount --bind /dev "$ROOTFS/dev"
mount --bind /dev/pts "$ROOTFS/dev/pts"
mount -t proc proc "$ROOTFS/proc"
mount -t sysfs sys "$ROOTFS/sys"

log "Configuring GAP OS identity"
cat > "$ROOTFS/etc/hostname" <<'EOF'
gap-os
EOF

cat > "$ROOTFS/etc/hosts" <<'EOF'
127.0.0.1 localhost
127.0.1.1 gap-os
::1 localhost ip6-localhost ip6-loopback
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
EOF

cat > "$ROOTFS/usr/lib/os-release" <<'EOF'
NAME="GAP OS"
VERSION="0.1"
VERSION_ID="0.1"
VERSION_CODENAME="threshold"
PRETTY_NAME="GAP OS 0.1 (Developer Preview)"
ID=gapos
ID_LIKE=debian
ANSI_COLOR="0;36"
LOGO=gap-os-icon
EOF
ln -sf ../usr/lib/os-release "$ROOTFS/etc/os-release"

cat > "$ROOTFS/etc/issue" <<'EOF'
GAP OS 0.1 (Developer Preview) \n \l
EOF

cat > "$ROOTFS/etc/motd" <<'EOF'
GAP OS Developer Preview

This is a Phase 2 base image. The GAP desktop is not installed yet.
No installer, store, update service, or security hardening is present.

EOF

cat > "$ROOTFS/etc/fstab" <<EOF
# <file system> <mount point> <type> <options> <dump> <pass>
UUID=$ROOT_UUID / ext4 defaults,noatime 0 1
EOF

cat > "$ROOTFS/etc/locale.conf" <<'EOF'
LANG=C.UTF-8
EOF

cat > "$ROOTFS/etc/vconsole.conf" <<'EOF'
KEYMAP=us
EOF

log "Configuring initramfs modules"
cat > "$ROOTFS/etc/initramfs-tools/modules" <<'EOF'
ext4
virtio
virtio_pci
virtio_blk
virtio_scsi
virtio_net
EOF

log "Creating the development user"
chroot "$ROOTFS" /usr/sbin/useradd -m -s /bin/bash -G sudo "$DEV_USER"
printf '%s:%s\n' "$DEV_USER" "$DEV_PASSWORD" | chroot "$ROOTFS" /usr/sbin/chpasswd
chroot "$ROOTFS" /usr/bin/passwd -l root >/dev/null 2>&1 || true

log "Enabling serial console and boot marker"
chroot "$ROOTFS" /bin/systemctl enable serial-getty@ttyS0.service
chroot "$ROOTFS" /bin/systemctl set-default multi-user.target

cat > "$ROOTFS/etc/systemd/system/gap-boot-marker.service" <<'EOF'
[Unit]
Description=GAP OS boot verification marker
After=multi-user.target

[Service]
Type=oneshot
StandardOutput=journal+console
StandardError=journal+console
ExecStart=/bin/sh -c 'echo GAP_OS_BOOT_OK > /dev/console'

[Install]
WantedBy=multi-user.target
EOF
chroot "$ROOTFS" /bin/systemctl enable gap-boot-marker.service

if [ -n "$POST_CONFIG" ]; then
  log "Running profile post-config: $POST_CONFIG"
  [ -f "$POST_CONFIG" ] || fail "post-config not found: $POST_CONFIG"
  bash "$POST_CONFIG" "$ROOTFS"
fi

if [ -n "$PRE_IMAGE_HOOK" ]; then
  log "Running pre-image hook: $PRE_IMAGE_HOOK"
  [ -f "$PRE_IMAGE_HOOK" ] || fail "pre-image hook not found: $PRE_IMAGE_HOOK"
  ROOTFS="$ROOTFS" SRC="${SRC:-/src}" bash "$PRE_IMAGE_HOOK"
fi

log "Updating initramfs"
chroot "$ROOTFS" /usr/sbin/update-initramfs -u -k all

log "Locating kernel and initramfs"
KERNEL="$(find "$ROOTFS/boot" -maxdepth 1 -type f -name 'vmlinuz-*' | sort -V | tail -1)"
INITRD="$(find "$ROOTFS/boot" -maxdepth 1 -type f -name 'initrd.img-*' | sort -V | tail -1)"
[ -n "$KERNEL" ] || fail "kernel not found in target rootfs"
[ -n "$INITRD" ] || fail "initramfs not found in target rootfs"

log "Unmounting pseudo-filesystems before image creation"
unmount_pseudo

log "Preparing ESP tree"
mkdir -p "$ESP_ROOT/EFI/BOOT" "$ESP_ROOT/EFI/systemd" "$ESP_ROOT/loader/entries"
BOOTLOADER="$(find "$ROOTFS/usr/lib/systemd/boot/efi" -maxdepth 1 -type f -name 'systemd-bootx64.efi' | head -1)"
[ -n "$BOOTLOADER" ] || fail "systemd-bootx64.efi not found in target rootfs"
cp "$BOOTLOADER" "$ESP_ROOT/EFI/BOOT/BOOTX64.EFI"
cp "$BOOTLOADER" "$ESP_ROOT/EFI/systemd/systemd-bootx64.efi"
cp "$KERNEL" "$ESP_ROOT/vmlinuz"
cp "$INITRD" "$ESP_ROOT/initrd.img"

cat > "$ESP_ROOT/loader/loader.conf" <<'EOF'
default gap.conf
timeout 3
console-mode max
editor no
EOF

cat > "$ESP_ROOT/loader/entries/gap.conf" <<EOF
title GAP OS 0.1 (Developer Preview)
linux /vmlinuz
initrd /initrd.img
options root=UUID=$ROOT_UUID rw rootwait console=tty0 console=ttyS0,115200n8
EOF

log "Creating filesystem images"
truncate -s "${ESP_SIZE_MB}M" "$ESP_IMG"
mkfs.vfat -F 32 -n GAPEFI "$ESP_IMG" >/dev/null
MTOOLS_SKIP_CHECK=1 mcopy -i "$ESP_IMG" -s "$ESP_ROOT"/* ::/

truncate -s "${ROOT_SIZE_MB}M" "$ROOT_IMG"
mkfs.ext4 -F -L GAPROOT -U "$ROOT_UUID" -d "$ROOTFS" "$ROOT_IMG" >/dev/null

log "Assembling GPT disk image"
DISK_SIZE_MB=$((1 + ESP_SIZE_MB + ROOT_SIZE_MB + 1))
truncate -s "${DISK_SIZE_MB}M" "$IMG"
sgdisk --clear \
  --set-alignment=2048 \
  --new=1:0:+${ESP_SIZE_MB}M --typecode=1:EF00 --change-name=1:"GAP EFI" \
  --new=2:0:0 --typecode=2:8300 --change-name=2:"GAP Root" \
  --disk-guid="$DISK_GUID" \
  "$IMG" >/dev/null
dd if="$ESP_IMG" of="$IMG" bs=1M seek=1 conv=notrunc status=none
dd if="$ROOT_IMG" of="$IMG" bs=1M seek=$((1 + ESP_SIZE_MB)) conv=notrunc status=none
sync

log "Verifying image structure"
sgdisk --verify "$IMG" >/dev/null
sgdisk --print "$IMG"

log "Writing manifest and checksum"
{
  echo "name=GAP OS"
  echo "profile=$PROFILE"
  echo "suite=$SUITE"
  echo "mirror=$MIRROR"
  echo "built_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "image=$IMAGE_NAME"
  echo "size_mb=$DISK_SIZE_MB"
  echo "root_uuid=$ROOT_UUID"
  echo "kernel=$(basename "$KERNEL")"
  echo "initrd=$(basename "$INITRD")"
} > "$OUT/manifest.txt"
( cd "$OUT" && sha256sum "$IMAGE_NAME" > "$IMAGE_NAME.sha256" )

log "Build complete"
printf 'Image: %s\n' "$IMG"
printf 'Root UUID: %s\n' "$ROOT_UUID"
printf 'Size: %s MB\n' "$DISK_SIZE_MB"
