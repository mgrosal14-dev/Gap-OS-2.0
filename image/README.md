# GAP OS Image Build — Phase 2A

This directory builds the first **bootable GAP OS base image**. It is deliberately small: it proves the Debian foundation, kernel, initramfs, systemd, and UEFI boot path before the desktop is added.

> **Status: Phase 2A boot-verified (2026-12-07).** The image boots under OVMF in QEMU and prints `GAP_OS_BOOT_OK` to the serial console. Evidence: [`docs/evidence/phase-2a-serial.log`](../docs/evidence/phase-2a-serial.log). The image does **not** contain GAP Shell, KWin, GAP apps, the installer, updates, or production security.

---

## What the base image contains

- Debian 13 (trixie) minimal userland.
- GAP OS identity in `/etc/os-release`, `/etc/issue`, and `/etc/motd`.
- Linux `linux-image-amd64` kernel and Debian initramfs.
- systemd, udev, D-Bus, and a serial console.
- systemd-boot on a FAT32 EFI System Partition.
- A GPT disk image with an EFI partition and an ext4 root partition.
- A development user `gap` with password `gap` (development image only).
- A `gap-boot-marker.service` that prints `GAP_OS_BOOT_OK` to the serial console.

## What it does not contain

- GAP Shell or KWin.
- GAP applications.
- GAP Store.
- Installer.
- Update manager.
- LUKS encryption.
- Secure Boot signing.
- Firewall or sandbox policy.
- Hardware certification.

Do not use this image for real data or expose it to a network.

---

## Build requirements

- Docker Desktop on Windows, or Docker Engine on Linux.
- 8 GB free disk for the build container and image (more recommended).
- Network access to Debian mirrors.

The build container is Debian 13 and contains `debootstrap`, `qemu-system-x86`, OVMF, `systemd-boot`, `mtools`, `e2fsprogs`, and `gdisk`.

---

## Windows

From the repository root:

```powershell
.\image\build.ps1
```

Build and boot-test:

```powershell
.\image\build.ps1 -Boot
```

Build, boot-test, and export artifacts to `.\out\`:

```powershell
.\image\build.ps1 -Boot -Export
```

Rebuild the build container:

```powershell
.\image\build.ps1 -RebuildImage
```

## Linux

```bash
./image/build.sh
BOOT=1 ./image/build.sh
BOOT=1 EXPORT=1 ./image/build.sh
```

---

## Artifacts

Inside the Docker volume `gap-os-build`:

| Path | Meaning |
| --- | --- |
| `/work/out/gap-os-dev.img` | Bootable GPT disk image |
| `/work/out/serial.log` | Serial console output from the QEMU boot test |
| `/work/out/esp.img` | EFI System Partition image |
| `/work/out/root.img` | Root file system image |
| `/work/rootfs/` | Staged Debian root filesystem |

Use `-Export` to copy the disk image and serial log to `.\out\`.

---

## Boot test

`run-qemu.sh` boots with OVMF/UEFI. It uses KVM when `/dev/kvm` is available and falls back to TCG otherwise.

Pass criteria:

- Firmware finds `EFI/BOOT/BOOTX64.EFI`.
- systemd-boot starts.
- The Linux kernel boots.
- systemd reaches `multi-user.target`.
- The serial log contains `GAP_OS_BOOT_OK`.

A login prompt alone is not enough for automation; the marker is an explicit acceptance check.

### Verified result

On 2026-12-07 the base image passed:

```text
BOOT CHECK: PASS (GAP_OS_BOOT_OK found after 28s)
```

- Firmware: OVMF (UEFI), QEMU `q35`, TCG acceleration.
- Kernel: `6.12.117+deb13-amd64`.
- systemd reached `multi-user.target`; `serial-getty@ttyS0` and `gap-boot-marker.service` started.
- Archived serial log: [`docs/evidence/phase-2a-serial.log`](../docs/evidence/phase-2a-serial.log).

The boot test exits as soon as the marker appears. The test does not prove the absence of later errors; it proves the boot path and systemd target were reached.

---

## Phase 2C compositor gate image

`image/scripts/build-desktop-image.sh` builds `gap-os-gate.img` with a 5 GiB root partition. It adds:

- KWin Wayland, standalone, with no Plasma Shell.
- Qt 6 Wayland runtime and QML.
- LayerShellQt and its QML module.
- XWayland and `x11-apps`.
- The gate fixtures in `desktop/gate/`, installed to `/usr/local/share/gap-gate/`.
- Autologin on tty1 running `gap-gate-session`.

`image/scripts/run-compositor-gate.sh` boots the image with a virtio GPU, waits for `GAP_COMPOSITOR_READY` on the serial console, stops QEMU, and extracts `gate-screen.png` from the guest. The screenshot is taken inside the guest through KWin's `org.kde.KWin.ScreenShot2` D-Bus API by the small `gap-screenshot` helper, so it is the compositor's own output.

The guest tries KWin's DRM backend first. This CI container's QEMU has no GPU/EGL display backend, so plain `virtio-vga` exposes no render node; in that case the session falls back to KWin's `--virtual` backend and records `GAP_COMPOSITOR_DRM_UNAVAILABLE` in the serial log. Real hardware takes the DRM path.

Windows:

```powershell
.\image\build-gate.ps1
```

Linux:

```bash
./image/build-gate.sh
```

Pass criteria:

- KWin creates its Wayland socket without Plasma Shell.
- The LayerShellQt panel and the Qt client stay alive.
- The serial log contains `GAP_COMPOSITOR_READY`.
- `gate-screen.png` is a valid PNG larger than 5 KB, captured from the compositor.
- `gate-session.log` contains the KWin backend and helper output.

> **Status: gate scripts updated after the first run exposed a missing DRM render node; not yet re-run.**

---

## Known limitations

1. No desktop environment yet.
2. Development password is intentionally weak and must never ship.
3. No encryption, firewall, or Secure Boot.
4. No installer; the image is written directly to a disk or booted in QEMU.
5. No network configuration is included in the base image.
6. The image is built from a moving Debian mirror. A pinned snapshot and package lockfile are required before release builds.
7. The build currently requires Docker on the Windows host. A native Debian build VM remains the recommended release environment.

---

## Next steps

1. Confirm the base image boots and the marker appears.
2. Add package and Debian snapshot pinning.
3. Add the GAP Plymouth theme.
4. Convert the separate kernel/initrd boot to a signed UKI path.
5. Install KWin and run the Phase 2C compositor gate.
6. Only then build GAP Shell v0.1.
