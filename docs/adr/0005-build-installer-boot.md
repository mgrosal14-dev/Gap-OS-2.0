# ADR-0005 — Debian Build, Calamares Installer, UEFI-First Boot

- **Status:** Accepted
- **Date:** 2026-12-06
- **Phase:** 1
- **Deciders:** GAP OS architecture team

## Context

GAP OS must become an installable distribution, not only a live environment. The project needs a reproducible build, a real installer, and a boot path that supports encryption and Secure Boot.

## Decision

### Base image
- **Debian stable**, pinned snapshot.
- `debootstrap` and/or `mkosi` for base images.
- `live-build` for live ISO images.
- QEMU/KVM for automated boot tests.

### Installer
- **Calamares**, customized and branded for Phase 8.
- Real partitioning, Btrfs layout, LUKS2, user creation, locale, bootloader.
- A GAP-native installer is a later option, not a v1.0 requirement.

### Boot
- **UEFI first.**
- **systemd-boot** with Unified Kernel Images.
- **Plymouth** for the GAP boot animation.
- **LUKS2** unlock in initramfs.
- **Secure Boot** through a signed shim and signed UKI, with MOK enrollment for custom keys.
- Legacy BIOS is a later compatibility project.

### Testing
- QEMU/KVM for functional tests.
- At least two physical UEFI machines for boot, suspend, Wi-Fi, audio, and Secure Boot validation.
- A recovery USB and snapshot rollback test in every release cycle.

## Rationale

Calamares is a mature installer with the required storage and encryption features. Replacing it before the OS itself is stable would delay the first installable release. systemd-boot and UKIs simplify signed boot and kernel command-line management. UEFI-first reflects the supported hardware target and avoids carrying legacy complexity into v1.0.

## Consequences

### Positive
- Real installable path earlier.
- Mature encryption and partitioning.
- Signed boot has a clear implementation route.
- Reproducible image builds.

### Negative
- Calamares branding and custom modules require work.
- Secure Boot key management is operationally complex.
- UEFI-only excludes some older hardware.
- Calamares may be replaced later, which is migration work.

## Gates

- Phase 2: bootable developer image in QEMU.
- Phase 8: clean install on physical UEFI hardware.
- Phase 8: encrypted install and recovery test.
- Phase 9: Secure Boot install on tested firmware.

No “installer supported” claim before the Phase 8 gates pass.
