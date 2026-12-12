# Phase 2 — Bootable Base & Desktop Environment

**Status:** 2A boot verified. 2B planned. 2C harness implemented and awaiting a recorded result. 2D planned.
**Goal:** Produce the first real GAP OS developer image: it boots in a VM, logs in, runs a minimal GAP Shell, and manages real windows.

This document tracks Phase 2 in four gated sub-phases. A sub-phase is only marked complete when its exit test passes and the result is recorded here.

---

## 2A. Build laboratory and base image

### What was built

| Component | Path | Purpose |
| --- | --- | --- |
| Build container | `image/docker/Dockerfile` | Debian 13 image with `debootstrap`, QEMU, OVMF, `systemd-boot`, `mtools`, `gdisk` |
| Image build script | `image/scripts/build-base-image.sh` | Bootstraps Debian, applies GAP identity, builds GPT disk image |
| Boot test script | `image/scripts/run-qemu.sh` | Boots the image under OVMF and asserts the serial marker |
| Windows wrapper | `image/build.ps1` | `-Boot`, `-Export`, `-RebuildImage` |
| Linux wrapper | `image/build.sh` | `BOOT=1`, `EXPORT=1` |
| Documentation | `image/README.md` | Build, boot, artifact, and limitation notes |

### Base image contents

- Debian 13 (trixie) minimal userland via `debootstrap`.
- `linux-image-amd64` 6.12 kernel and Debian initramfs.
- systemd, udev, D-Bus, serial console on `ttyS0`.
- GPT layout: 512 MiB FAT32 ESP + 3 GiB ext4 root.
- systemd-boot with a `gap.conf` loader entry.
- GAP identity in `/etc/os-release`, `/etc/issue`, `/etc/motd`.
- `gap-boot-marker.service` printing `GAP_OS_BOOT_OK` to the serial console.

### Exit test

- [x] Image builds without error.
- [x] QEMU/OVMF boots the image and the serial log contains `GAP_OS_BOOT_OK`.
- [x] Boot log archived at `docs/evidence/phase-2a-serial.log`.

**Result (2026-12-07):** PASS. The image booted under OVMF with QEMU TCG, reached `multi-user.target`, and printed `GAP_OS_BOOT_OK` 28 seconds after QEMU start. Kernel: `6.12.117+deb13-amd64`. Root UUID: `a4437b23-6b93-4e0c-b696-000c3974be6e`.

### Deliberately not in 2A

- No `gap-kernel` package (still Debian's `linux-image-amd64`).
- No Plymouth theme.
- No UKI or Secure Boot.
- No desktop, compositor, apps, installer, updates, or security hardening.
- No network configuration.

### Known technical debt

1. Debian mirror is unpinned. Release builds need a snapshot + package lock.
2. Kernel and initrd are copied as loose ESP files; the UKI path replaces this.
3. Development credentials are `gap` / `gap` and must never ship.
4. The image is not compressed or checksummed.
5. The build runs in Docker on Windows; the supported release environment is a native Debian 13 VM.

---

## 2B. Base image hardening and boot experience

Planned work, not started:

- [ ] Pin Debian snapshot and record a package manifest.
- [ ] Build `gap-kernel` from a pinned Linux LTS source.
- [ ] Add Polkit, NetworkManager, PipeWire, BlueZ, CUPS.
- [ ] Add common firmware packages.
- [ ] Add the GAP Plymouth theme (using `brand/logo/gap-os-mark.svg`).
- [ ] Produce a Unified Kernel Image and boot it through systemd-boot.
- [ ] Record a clean-VM rebuild with tool versions.

**Exit test:** the image boots to a graphical login prompt with GAP branding and no Debian branding, built twice from a pinned snapshot with identical package versions.

---

## 2C. Compositor gate

Gate harness built; result pending:

- [x] Install KWin and its Wayland dependencies without Plasma Shell.
- [x] Start `kwin_wayland` standalone with a LayerShellQt panel and a Qt 6 client.
- [ ] Validate LayerShellQt panel placement and input.
- [ ] Validate window list, workspace events, snapping, and focus.
- [ ] Validate XWayland.
- [ ] Validate a Qt 6 app rendering.
- [ ] Validate screencast and screenshot portals.
- [ ] Document pass/fail and the fallback decision (Wayfire or a maintained KWin fork).

The gate session prefers KWin's DRM backend. The Windows Docker CI host has no `/dev/kvm`, GPU, or QEMU EGL display backend, so plain `virtio-vga` exposes no DRM render node and KWin's DRM backend cannot start. The session therefore falls back to KWin's supported `--virtual` backend for the CI gate and records `GAP_COMPOSITOR_DRM_UNAVAILABLE`. This validates the standalone compositor, LayerShellQt, and Qt client path, but not the DRM modeset path; that must be validated on real hardware or a GPU-capable VM.

The gate captures its proof inside the guest through KWin's `org.kde.KWin.ScreenShot2` D-Bus API using the small `gap-screenshot` helper. A QEMU framebuffer screendump would only show the text console when KWin uses the virtual backend.

**Exit test:** KWin runs as a standalone Wayland compositor, hosts a LayerShellQt panel and a Qt app, and handles window management — or the failure is documented and a fallback is chosen before any shell work begins.

---

## 2D. GAP Shell v0.1

Planned work, not started:

- [ ] Top panel with clock and workspace indicator.
- [ ] Dock and start menu with app search.
- [ ] Window list and focus integration.
- [ ] Quick settings for Wi-Fi, volume, brightness, power.
- [ ] Wallpaper and accent theming from `brand/tokens/`.
- [ ] Window snapping and workspace switching.
- [ ] Shutdown and restart.
- [ ] Reduced-motion support.

**Exit test:** log in to GAP Shell, launch three real apps, move/resize/snap/close windows, change a real quick setting, and shut down cleanly.

---

## Phase 2 exit criteria (overall)

- [ ] UEFI boot to login on a clean VM.
- [ ] Login to GAP Shell.
- [ ] Three real apps launch and are managed.
- [ ] Snapping and workspace switching work.
- [ ] At least one quick setting changes real system state.
- [ ] Clean shutdown and reboot.
- [ ] Clean-VM rebuild reproduces the image.
- [ ] Known-limitations document updated.
