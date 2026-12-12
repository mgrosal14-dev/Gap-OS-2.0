<p align="center">
  <img src="brand/logo/gap-os-icon.svg" width="112" alt="GAP OS icon">
</p>

<h1 align="center">GAP OS</h1>

<p align="center"><strong>Space to become.</strong></p>

GAP OS is a Linux-based operating system distribution with its own desktop environment, visual identity, system services, applications, installer, and update model. It is not a website, a desktop simulator, or a themed browser page.

> **Current status — standalone KWin verified.** The developer base boots under UEFI in QEMU. The separate Phase 2A test image ran standalone KWin on emulated DRM and passed input, window management, virtual desktops, rendering, and stability checks. [Phase 2 evidence](docs/phase-2.md) · [Progress checklist](docs/PROGRESS.md)

---

## 1. What GAP OS is

GAP OS combines the familiarity of Windows, the coherence and motion of macOS, and the openness and control of Linux without copying any of their branding or exact interfaces.

The product is built from four parts:

| Part | Meaning |
| --- | --- |
| **GAP Kernel** | A downstream, hardened Linux LTS kernel package. It is not a new kernel written from scratch. |
| **GAP Core** | GAP-owned system services: session, settings, notifications, search, permissions, updates, and hardware integration. |
| **GAP Shell** | The signature desktop environment: panel, dock, launcher, widgets, window controls, notifications, and quick settings. |
| **GAP Apps** | Native applications built on a shared Qt/QML framework, with Flatpak for third-party software. |

## 2. Target architecture at a glance

- **Base:** Debian stable, pinned to a tested snapshot.
- **Kernel:** Linux LTS, packaged as `gap-kernel` with a desktop-focused config and GAP patches.
- **Init/system:** systemd, D-Bus, Polkit, udev.
- **Display:** Wayland, KWin as the compositor foundation, and GAP Shell as a custom Qt/QML desktop shell.
- **UI stack:** Qt 6, Qt Quick/QML, LayerShellQt, KDecoration.
- **System services:** Rust, exposed over D-Bus.
- **Audio:** PipeWire and WirePlumber.
- **Networking:** NetworkManager.
- **Bluetooth:** BlueZ.
- **Printing:** CUPS.
- **Storage:** Btrfs by default, LUKS2 encryption, snapshots and rollback.
- **Packages:** APT for the operating system, Flatpak for third-party applications.
- **Installer:** Calamares, customized and branded, with a path to a GAP-native installer.
- **Boot:** UEFI first, systemd-boot, Unified Kernel Image, Plymouth, Secure Boot support through signed images and key enrollment.

The full reasoning, alternatives, and risks are in [`docs/architecture.md`](docs/architecture.md) and [`docs/adr/`](docs/adr/).

## 3. What exists today

Phase 1 deliverables in this repository:

- [x] Product vision and non-goals
- [x] Complete layered architecture
- [x] Kernel/base decision and rejected alternatives
- [x] Desktop, app, security, update, boot, and hardware strategies
- [x] Development roadmap with exit criteria
- [x] Original GAP OS logo and app icon (SVG)
- [x] Design tokens for dark/light themes and accent colors
- [x] Requirements traceability matrix
- [x] Development progress checklist
- [x] Phase 1 verification script

Phase 2 developer milestones:

- [x] Reproducible Debian build-container definition
- [x] Base-image build script (Debian, kernel, initramfs, systemd-boot)
- [x] QEMU serial boot-test script
- [x] Verified boot marker from the built image
- [x] Standalone KWin test harness and Qt/QML test clients
- [x] Verify the standalone compositor on emulated DRM
- [ ] Complete snapping, XWayland client, and portal integration checks before starting GAP Shell
- [ ] Pinned Debian snapshot and package lock
- [ ] GAP Plymouth boot theme
- [ ] Signed UKI boot path

What does **not** exist yet:

- [ ] GAP Shell
- [ ] GAP Core services
- [ ] GAP applications
- [ ] Installer
- [ ] Update service
- [ ] Security hardening or sandbox implementation
- [ ] Hardware certification
- [ ] Release-ready GAP OS image

## 4. Repository map

```text
.
├─ README.md
├─ brand/
│  ├─ logo/                 Original GAP OS marks and lockups
│  ├─ tokens/               Design tokens (JSON + CSS variables)
│  └─ wallpapers/           Original wallpaper direction
├─ docs/
│  ├─ vision.md             Product vision and anti-goals
│  ├─ architecture.md       Complete technical architecture
│  ├─ roadmap.md            Phases 1–9, deliverables, exit criteria
│  ├─ brand.md              Brand system and asset usage
│  ├─ phase-1.md            Phase 1 scope and acceptance checks
│  ├─ phase-2.md            Phase 2 sub-phases, gates, and technical debt
│  ├─ requirements-matrix.md Requirement → architecture → phase mapping
│  ├─ dev-environment.md    Debian build VM and QEMU lab setup
│  ├─ PROGRESS.md           Living development checklist
│  └─ adr/                  Architecture Decision Records
├─ image/
│  ├─ docker/               Debian 13 build container
│  ├─ scripts/              Image build and QEMU boot-test scripts
│  ├─ build.ps1             Windows build wrapper
│  ├─ build.sh              Linux build wrapper
│  └─ README.md             Image build, artifacts, limitations
└─ scripts/
   ├─ verify-phase1.ps1     Windows verification
   └─ verify-phase1.sh      Linux/macOS verification
```

## 5. Verify the Phase 1 foundation

From Windows PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verify-phase1.ps1
```

From a POSIX shell with Python 3:

```bash
bash ./scripts/verify-phase1.sh
```

The checks cover Phase 1 documents, SVG structure, theme tokens, and the documented kernel and security boundaries. The [Phase 2 record](docs/phase-2.md) tracks boot and compositor verification.

## 6. Build environment for later phases

Phase 1 is platform-independent. Phase 2 onwards requires a Linux build machine:

- Debian 13 VM, 8+ CPU cores, 16 GB RAM, 80+ GB free disk.
- QEMU/KVM or a spare test machine for boot testing.
- A UEFI test target for boot and Secure Boot work.
- On Windows, use a Debian VM (Hyper-V, VMware, or VirtualBox) rather than assuming WSL2 can validate a real Wayland session and boot image.

## 7. Development rules for this repository

1. Work in phases; each phase must pass its exit criteria.
2. Explain the next phase before implementing it.
3. Never ship a visible control that is not connected to a real backend.
4. Mark unimplemented features as unavailable, not as working.
5. Keep security claims precise. A feature is only “implemented” when it is built, wired, and tested.
6. Keep the progress checklist current.
7. Test on real hardware before claiming hardware support.

## 8. License

The license is **not decided yet**. Do not assume a license for redistribution or third-party contributions until a license decision is recorded and a `LICENSE` file is added.
