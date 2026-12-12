# Phase 2 — Bootable Base & Desktop Environment

**Status:** Base boot and standalone KWin verified in QEMU. Base hardening, the remaining compositor integrations, and GAP Shell are pending.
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

### Phase 2A milestone — standalone KWin validation

The December 12 validation brief calls this test Phase 2A. This section retains the original Phase 2C location in the roadmap and the earlier base-boot record remains above.

The original `gap-os-dev.img` was inspected read-only. It has an EFI system partition, an ext4 root, and 145 installed packages from Debian 13.8. Its package database shows Linux `6.12.117-1` and systemd `257.13-1~deb13u1`. The compositor runs from a separate test disk. The source image SHA-256 stayed `53b752427271f45ef678d54ef8f1f625f1c7f6830f33c3d6656566b52a6fcc1d` before and after inspection. [Base image package inventory](evidence/phase-2a-kwin-base-packages.tsv)

The standalone test passed on December 12 and passed again after a clean rebuild through `image/build-gate.ps1`. The clean run recorded 14 passes, zero failures, and zero skips. It used Debian's `kwin-wayland` `4:6.3.6-1+deb13u1`, `qt6-wayland` `6.8.2-4`, LayerShellQt `6.3.4-1`, libinput `1.28.1-1+deb13u1`, and `polkitd` `126-2`. [Clean build record](evidence/phase-2a-kwin-clean-build.log) · [Gate package inventory](evidence/phase-2a-kwin-packages.tsv)

| Check | Recorded result |
| --- | --- |
| Boot and standalone KWin | Pass. QEMU 10.0.13 with OVMF and a software-backed virgl GPU booted the Debian 13 GAP gate image. KWin 6.3.6 ran on its DRM backend in the active `seat0` session without `plasmashell`. |
| Keyboard and mouse | Pass. QEMU submitted a USB tablet click and a keyboard `K` event. The native Qt Wayland client recorded receipt of both. |
| Window operations | Pass. KWin found the Qt window, moved it, applied a resize, maximized it, minimized it, and restored its size and focus. The test used KWin's scripting API to drive the window manager. |
| Virtual desktops | Pass. KWin switched between two desktops, dropped focus on the inactive desktop, and restored it on return. |
| Rendering | Pass. KWin's captured output contains the LayerShellQt panel and native Qt window. The maximized frame starts below the panel's reserved 40 px. |
| Stability smoke test | Pass. KWin and both Qt clients stayed alive through the interaction checks and a 20-second observation period. A second compositor frame contained both fixtures. |

The initial clean build tried to resolve the guest user `gap` on the host. Creating the log directory inside the target root fixed the build failure. The first runtime attempt used virtual output and hit capture timeouts. Software rendering for the Qt fixtures restored frame capture, and copying the original geometry values corrected the movement and resize assertions. The next run had a virgl render node, but logind still refused to activate the session. Adding `polkitd` let KWin acquire the DRM seat and made the real input test possible. [Early failure records](evidence/phase-2a-kwin-attempts.log)

The archived base image had a pending ext4 journal. Journal replay on a disposable copy cleared the directory and bitmap errors, with free-block and free-inode count discrepancies still reported. The passing compositor run also recorded a guest `virtio_gpu` warning during shutdown, after the stability result. Track both findings under image hardening and GPU validation. [Filesystem diagnostics](evidence/phase-2a-kwin-base-filesystem.log) · [Serial log](evidence/phase-2a-kwin-serial.log)

[Session log](evidence/phase-2a-kwin-session.log) · [QEMU input log](evidence/phase-2a-kwin-input.log) · [Initial compositor frame](evidence/phase-2a-kwin-screen.png) · [Stability compositor frame](evidence/phase-2a-kwin-screen-stable.png)

The runner preserves a virtual-output fallback for diagnostics. It marks input skipped on that backend, which makes the full gate fail. See the [build and rerun instructions](../image/README.md#phase-2a-standalone-kwin-test-image).

### Remaining desktop integration checks

- [ ] Exercise panel input and compositor window-list and snapping integration.
- [ ] Launch and manage an XWayland client.
- [ ] Validate screenshot and screencast through desktop portals.
- [ ] Repeat the gate on a GPU-capable VM or native UEFI machine with a longer stability run.

Retain KWin for Phase 2B. Pin the Debian snapshot and package manifest, then use the pinned image for the remaining integration checks before starting GAP Shell.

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
