# GAP OS — Development Environment

Phase 1 is documentation and design; it can be reviewed on any OS. Phase 2 onward requires a Linux build machine because GAP OS must produce and boot a real Linux image.

---

## 1. Host options

### Recommended: Debian 13 VM

Use a dedicated Debian 13 VM on the Windows host:

- Hyper-V, VMware Workstation, or VirtualBox.
- 8+ virtual CPU cores.
- 16 GB RAM (24 GB preferred for ISO builds).
- 120 GB dynamically allocated disk.
- UEFI firmware enabled.
- Nested virtualization enabled if you plan to run QEMU/KVM inside the VM.

Advantages:

- Clean, reproducible toolchain.
- Safe place to install build dependencies.
- QEMU/KVM can boot test images.
- Easy snapshots before risky experiments.

### Alternative: dedicated Linux machine

A spare x86-64 machine is strongly preferred for later hardware validation:

- UEFI firmware with Secure Boot controls.
- Intel/AMD GPU supported by Mesa.
- Wi-Fi and Bluetooth for driver testing.
- At least 16 GB RAM and 100 GB free disk.
- A second machine or phone for recovery instructions.

### WSL2

WSL2 is useful for editing and running Rust/Qt unit tests, but it is **not sufficient** for validating:

- A real Wayland session.
- UEFI boot.
- Secure Boot.
- Disk encryption and initramfs.
- Hardware drivers.
- Installer partitioning.

Do not claim boot or hardware validation from a WSL2 result.

---

## 2. Base packages

On Debian 13:

```bash
sudo apt update
sudo apt install -y \
  build-essential git curl wget ca-certificates \
  debootstrap live-build mkosi qemu-system-x86 qemu-utils \
  ovmf uuid-runtime dosfstools mtools squashfs-tools xorriso \
  btrfs-progs cryptsetup-bin systemd-boot-efi \
  python3 python3-venv python3-pip \
  meson ninja-build cmake pkg-config \
  qt6-base-dev qt6-declarative-dev qt6-tools-dev \
  libkf6windowsystem-dev libkdecorations3-dev \
  rustup \
  shellcheck jq xmllint
```

Package names may change between Debian releases. Record the exact versions in `docs/build-environment.md` when the Phase 2 lab is created.

---

## 3. Rust toolchain

Use a pinned toolchain:

```bash
rustup toolchain install 1.85.0
rustup default 1.85.0
rustup component add rustfmt clippy
```

The repository will add `rust-toolchain.toml` in Phase 3 when the first service is created.

---

## 4. QEMU test setup

Phase 2 target:

```bash
qemu-system-x86_64 \
  -enable-kvm \
  -machine q35 \
  -m 4096 \
  -smp 4 \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE.fd \
  -drive if=pflash,format=raw,file=./OVMF_VARS.fd \
  -drive file=./gap-os-dev.img,format=raw,if=virtio \
  -device virtio-gpu-pci \
  -device qemu-xhci \
  -device usb-kbd \
  -device usb-tablet \
  -nic user,model=virtio-net-pci
```

Notes:

- Copy `OVMF_VARS.fd` before boot; do not modify the system copy.
- Use `-display gtk` or `-display sdl` for interactive testing.
- Use `-serial mon:stdio` for kernel/serial logs.
- Add a second disk for storage tests.
- Add `-device virtio-vga-gl` and `-display gtk,gl=on` for GPU-accelerated tests where supported.

---

## 5. Build directory conventions

```text
build/
├─ cache/            downloaded source and packages
├─ rootfs/           bootstrap root filesystem
├─ image/            raw disk image
├─ iso/              live ISO output
└─ logs/             build logs
```

`build/` is ignored by Git. Build scripts must be deterministic and log their inputs.

---

## 6. Phase 2 build order

1. Bootstrap Debian root filesystem.
2. Apply GAP identity and package set.
3. Build `gap-kernel`.
4. Create UEFI disk image.
5. Boot in QEMU.
6. Run the compositor gate.
7. Add GAP Shell v0.1.
8. Add smoke tests.

Do not skip the compositor gate. It decides whether the KWin foundation is viable before the shell investment grows.

---

## 7. Evidence to record

For every Phase 2 build, record:

- Build date and Git commit.
- Debian snapshot date.
- Kernel version and config hash.
- Package versions.
- QEMU command line.
- Boot result and screenshots.
- Known failures.
- Whether the compositor gate passed.

This evidence belongs in `docs/build-environment.md` and the release notes, not only in chat.
