# Phase 1 — Identity & Architecture

**Status:** Complete after verification
**Produces:** decisions, brand foundation, project tracking
**Does not produce:** a bootable OS, shell, apps, installer, or kernel build

---

## 1. Purpose

Phase 1 prevents the most expensive mistake in an operating-system project: building the wrong thing on the wrong foundation.

It answers:

1. What is GAP OS, and what is it not?
2. Which kernel and distribution foundation are realistic?
3. How do the desktop, services, apps, security, updates, and hardware layers fit together?
4. What does the brand look and feel like?
5. What are the phases, exit criteria, and honest current status?

## 2. Deliverables

| Deliverable | File |
| --- | --- |
| Product vision | `docs/vision.md` |
| Technical architecture | `docs/architecture.md` |
| Roadmap | `docs/roadmap.md` |
| Brand system | `docs/brand.md` |
| Phase 1 record | `docs/phase-1.md` |
| Requirements traceability | `docs/requirements-matrix.md` |
| Living progress checklist | `docs/PROGRESS.md` |
| Kernel/base decision | `docs/adr/0001-linux-foundation.md` |
| Display/shell decision | `docs/adr/0002-wayland-kwin-shell.md` |
| App/service stack | `docs/adr/0003-qt-rust-stack.md` |
| Packaging/update strategy | `docs/adr/0004-packaging-updates.md` |
| Build/installer/boot | `docs/adr/0005-build-installer-boot.md` |
| Security model | `docs/adr/0006-security-model.md` |
| Primary mark | `brand/logo/gap-os-mark.svg` |
| App icon | `brand/logo/gap-os-icon.svg` |
| Dark lockup | `brand/logo/gap-os-logo.svg` |
| Light lockup | `brand/logo/gap-os-logo-light.svg` |
| Mono marks | `brand/logo/gap-os-mark-mono-light.svg`, `gap-os-mark-mono-dark.svg` |
| Design tokens | `brand/tokens/design-tokens.json`, `tokens.css` |
| Wallpaper sample | `brand/wallpapers/gap-threshold-dark.svg` |
| Verification | `scripts/verify-phase1.ps1`, `scripts/verify-phase1.sh` |

## 3. Decisions made

1. **GAP OS is a Linux distribution**, not a new kernel.
2. **GAP Kernel** is a downstream Linux LTS package with a GAP configuration and branding.
3. **Debian stable** is the base, pinned to tested snapshots.
4. **Wayland** is the display protocol.
5. **KWin** is the compositor foundation, subject to a Phase 2 standalone-shell gate.
6. **GAP Shell** is a custom Qt 6/QML shell, not a Plasma theme.
7. **Qt/QML** powers native apps; **Rust** powers GAP-owned system services.
8. **APT** handles system software; **Flatpak** handles third-party apps.
9. **Btrfs** is the default for snapshots and rollback; ext4 remains supported.
10. **Calamares** is the initial installer; a GAP-native installer is a later option.
11. **UEFI first**, with systemd-boot, UKI, Plymouth, LUKS2, and a Secure Boot path.
12. Security claims are gated on implementation and testing.

## 4. Explicit non-goals

Phase 1 does not:

- Vendor or build a kernel.
- Produce an ISO or disk image.
- Implement a compositor, shell, or app.
- Wire any settings toggle.
- Implement sandboxing, firewall, encryption, or Secure Boot.
- Claim hardware support.
- Publish a release.

## 5. Acceptance checks

### Documents
- [x] Vision exists and defines “real OS” testably.
- [x] Architecture covers kernel, base, desktop, apps, services, security, updates, boot, hardware, and performance.
- [x] Six ADRs record decisions and alternatives.
- [x] Roadmap has phases 1–9 with exit criteria.
- [x] Requirements matrix maps the full brief to phases.
- [x] Progress checklist exists.

### Brand
- [x] Original mark and app icon exist as valid SVG.
- [x] Dark and light lockups exist.
- [x] Mono marks exist.
- [x] Design tokens parse as JSON.
- [x] CSS tokens expose dark/light/accent variables.
- [x] Wallpaper sample exists.

### Honesty
- [x] README distinguishes Phase 1 deliverables from the recorded Phase 2 boot milestone.
- [x] Architecture states that GAP Kernel is Linux, not a new kernel.
- [x] Security documentation lists limitations.
- [x] Roadmap does not mark future phases as complete.
- [x] No fake application or control is shipped.

### Verification
- [x] `scripts/verify-phase1.ps1` exists and passes on Windows.
- [x] `scripts/verify-phase1.sh` exists for Linux/macOS.
- [x] Verification checks file presence, JSON parsing, SVG well-formedness, and required token variables.

## 6. Build environment prerequisite for Phase 2

Phase 2 cannot be validated on the Windows host alone. Required:

- Debian 13 VM (Hyper-V, VMware, VirtualBox, or dedicated hardware).
- 8+ CPU cores, 16 GB RAM, 80+ GB free disk.
- QEMU/KVM for image tests.
- UEFI firmware in the VM.
- A spare physical UEFI machine for later hardware tests.
- Network access to Debian package mirrors and Flatpak repositories.

## 7. Phase 2 entry plan

1. Create the build VM and record exact tool versions.
2. Bootstrap a minimal Debian root filesystem.
3. Add GAP identity files (`os-release`, issue, Plymouth theme placeholder).
4. Build a raw UEFI image and boot it in QEMU.
5. Run the KWin standalone-shell gate.
6. Build GAP Shell v0.1 only after the gate passes.
7. Add smoke tests and update `PROGRESS.md`.

## 8. Open decisions for Phase 2

These are intentionally unresolved until tested:

- Exact Debian snapshot and kernel version.
- KWin standalone viability.
- Whether LayerShellQt is sufficient for all shell surfaces.
- Greeter choice: greetd + GAP greeter vs SDDM during development.
- Lock-screen integration path.
- Initial display server configuration for NVIDIA hardware.
- Packaging layout for GAP apps and QML modules.
- Whether to use mkosi, live-build, or both in the first image pipeline.

Phase 2 starts with evidence, not assumptions.
