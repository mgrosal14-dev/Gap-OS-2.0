# ADR-0001 — Use Linux as the Kernel Foundation

- **Status:** Accepted
- **Date:** 2026-12-06
- **Phase:** 1
- **Deciders:** GAP OS architecture team

## Context

GAP OS must eventually boot on real hardware, support modern GPUs, Wi-Fi, Bluetooth, audio, cameras, printers, USB devices, and run real applications. It also needs multi-user security, sandboxing, encryption, and a path to Linux application compatibility.

A new kernel would require years of driver development before the first usable desktop. A Linux-based foundation provides the hardware and security primitives immediately, while still allowing GAP to own the desktop, services, applications, and distribution identity.

## Decision

GAP OS will be a **Linux distribution** built on a downstream **Linux LTS kernel**, packaged as `gap-kernel`.

- GAP Kernel is a configured, branded, and lightly patched Linux kernel package.
- It is not an independent kernel.
- The distribution base is **Debian stable**, pinned to tested snapshots.
- Process, memory, and file-system primitives come from Linux and established Linux services.
- GAP-owned value is in the desktop environment, system services, applications, installer, update model, and security integration.

## Consequences

### Positive
- Real hardware support from day one.
- Modern graphics through Mesa/Vulkan and Wayland.
- Mature security primitives: namespaces, cgroups, seccomp, AppArmor, LUKS2, nftables.
- Access to the Linux application ecosystem.
- A realistic path to a bootable product.

### Negative
- The kernel is large and monolithic with loadable modules.
- GAP depends on upstream kernel and Debian security work.
- “Independent OS” is a product and userland claim, not a claim of a new kernel.
- Kernel customization must be maintained as upstream changes.

## Rejected alternatives

- **Independent monolithic kernel:** not viable for a first product due to driver and application ecosystem requirements.
- **Microkernel:** attractive isolation model, but even more driver work and no practical app compatibility.
- **BSD kernel:** strong system design, but weaker consumer hardware and Wayland/PipeWire ecosystem for this target.
- **Custom Linux fork with heavy patches:** creates maintenance burden without a compelling user benefit.

## Review triggers

Revisit only if:
- Linux cannot meet a critical product requirement.
- A long-term funded kernel team exists.
- Hardware or regulatory requirements demand a different foundation.

Until then, the independent-kernel path remains a research project, not a release dependency.
