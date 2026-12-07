# ADR-0004 — APT for the OS, Flatpak for Third-Party Apps, Btrfs for Rollback

- **Status:** Accepted
- **Date:** 2026-12-06
- **Phase:** 1
- **Deciders:** GAP OS architecture team

## Context

GAP OS needs two kinds of software delivery:

1. **System software** that is tightly integrated with the OS: kernel, drivers, shell, desktop services, core apps, boot assets.
2. **Third-party applications** that update independently, are sandboxed, and do not require root.

A single package format for both would either make third-party apps too powerful or make system integration too limited.

## Decision

### System packages
- **APT** with a signed GAP repository.
- Debian stable base, pinned snapshot.
- Native GAP apps and services shipped as Debian packages.
- System updates require administrative authentication.

### Third-party apps
- **Flatpak** as the primary third-party format.
- Flathub as an optional remote, plus a signed GAP repository.
- xdg-desktop-portal for permissions.
- Runtimes update independently of the OS.

### Rollback
- **Btrfs** is the default file system.
- Snapshot before and after system updates.
- Bootable previous generation where feasible.
- ext4 remains supported without snapshot rollback.
- Recovery environment on the live image.

### GAP Store
- Manages both APT system packages and Flatpak apps.
- Displays permissions, source, version, and update channel.
- Never hides the difference between system and sandboxed apps.

## Rationale

APT is the correct tool for OS integration and boot-critical updates. Flatpak is the correct tool for sandboxed third-party apps and independent runtimes. Btrfs snapshots provide a practical rollback mechanism without inventing a new update format.

A custom `.gap` package format is rejected for v1.0 because it would add ecosystem and tooling work without solving a user problem that APT + Flatpak do not already solve.

## Consequences

### Positive
- Clear security boundary between system and third-party software.
- Real sandbox for third-party apps.
- Mature update and signing tools.
- Practical rollback with Btrfs.

### Negative
- Two package management systems in the Store UI.
- Flatpak runtimes consume disk space.
- Btrfs adds complexity and requires snapshot testing.
- APT updates can still break a system if not staged and tested; snapshots are not a substitute for QA.

## Rules

- Never install third-party software as root by default.
- Never show a Flatpak app as “system” software.
- Never claim rollback on a non-snapshot file system.
- Update metadata must be signature-verified before installation.
- Kernel and bootloader updates require a post-update bootability check.
