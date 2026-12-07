# GAP OS — Technical Architecture

**Status:** Phase 1 decision baseline
**Scope:** architecture and technology choices, not implementation

---

## 1. Executive decision

GAP OS will be a **Linux distribution**, not an independent kernel project.

The practical foundation is:

| Layer | Decision |
| --- | --- |
| Kernel | Linux LTS, downstream-packaged as **GAP Kernel** |
| Distribution base | **Debian stable**, pinned to a tested snapshot |
| Init and service model | systemd + D-Bus + Polkit |
| Display server | **Wayland** |
| Compositor foundation | **KWin** (Plasma 6 generation) |
| Desktop shell | **GAP Shell**, custom Qt 6/QML + LayerShellQt |
| Native app framework | Qt 6 / Qt Quick / C++ with shared GAP UI modules |
| System services | Rust, exposed over D-Bus |
| Audio | PipeWire + WirePlumber |
| Networking | NetworkManager |
| Bluetooth | BlueZ |
| Printing | CUPS |
| Storage | Btrfs + LUKS2 + snapshots |
| System packages | APT with a signed GAP repository |
| Third-party apps | Flatpak + xdg-desktop-portal |
| Installer | Customized Calamares, with a GAP-native installer as a later option |
| Boot | UEFI, systemd-boot, Unified Kernel Image, Plymouth, Secure Boot path |
| Updates | Signed APT/Flatpak repositories + Btrfs snapshot rollback |

The key honesty constraint: **GAP Kernel is not a new kernel.** It is a Linux LTS kernel built with a GAP configuration, branding, and eventually a small patch set. “GAP Core” is the GAP-owned user-space platform, not a kernel.

---

## 2. Why Linux, and why not an independent kernel

### 2.1 Kernel architecture options considered

| Option | Advantages | Problems | Verdict |
| --- | --- | --- | --- |
| Independent monolithic kernel | Full control, true independence | Years of driver work; no GPU, Wi-Fi, USB, camera, printer, or filesystem ecosystem; cannot run Linux apps | Rejected for v1.0 |
| Independent microkernel + drivers in user space | Strong isolation, clean design | Even more driver work; IPC performance and ecosystem risk; no practical app compatibility | Research only |
| Hybrid kernel | Balance of isolation and performance | Still requires an entire driver and app ecosystem | Research only |
| Downstream Linux kernel | Mature drivers, security model, Wayland/PipeWire support, Linux app compatibility | Large codebase; dependent on upstream; kernel is monolithic with modules | **Selected** |
| BSD kernel foundation | Permissive license, coherent system | Weaker consumer hardware support, smaller app ecosystem, less Wayland/PipeWire integration | Rejected |

Linux is a **monolithic kernel with loadable modules**. That is not a compromise we hide; it is the correct engineering choice for a first product that must support real hardware.

### 2.2 What “GAP Kernel” means

`gap-kernel` will be a downstream package that provides:

- A pinned Linux LTS source tree.
- A desktop-oriented configuration: Btrfs, LUKS2, AppArmor, nftables, cgroups, namespaces, zram, common Wi-Fi/Ethernet/GPU/input/audio drivers.
- Debian-compatible module packaging and initramfs integration.
- GAP branding and version metadata.
- A small, documented patch set only where a real need is proven.
- Signed kernels/UKIs for the Secure Boot path.

It will not fork drivers without an upstream strategy. Hardware support work should go upstream first.

### 2.3 Why Debian stable

Debian stable is the best starting point for a reliable first distribution:

- Predictable release and support lifecycle.
- Mature Secure Boot, package signing, and archive infrastructure.
- `debootstrap`, `live-build`, `mkosi`, and Calamares support.
- KDE Plasma 6/KWin available.
- Broad hardware enablement and a large package archive.
- APT is well understood by developers and organizations.
- Flatpak covers modern third-party app delivery.

Trade-offs:

- Some desktop packages lag upstream. Use Debian backports only where needed, and ship GAP-owned apps independently.
- Debian’s default kernel may not match our desired config. Build `gap-kernel` from source.
- A rolling release would provide newer graphics stacks but weaker stability guarantees. We choose stability and controlled updates.

**Base snapshot policy:** GAP OS builds use a pinned Debian snapshot date. Users receive tested update batches, not arbitrary archive state.

---

## 3. System layers

```mermaid
flowchart TB
    HW["Hardware<br/>CPU · GPU · storage · input · audio · network · USB · camera · printer"]
    K["GAP Kernel<br/>Linux LTS + modules + firmware"]
    CORE["GAP Core<br/>systemd · udev · D-Bus · Polkit · PipeWire · NetworkManager · BlueZ · CUPS"]
    SVC["GAP Services<br/>sessiond · settingsd · notifyd · searchd · permissionsd · updated · device service"]
    RT["GAP Runtime<br/>Wayland · KWin · Qt 6 · Flatpak · portals"]
    SHELL["GAP Shell<br/>panel · dock · launcher · widgets · quick settings · notifications"]
    APPS["GAP Apps<br/>20 native applications"]
    STORE["GAP Store<br/>APT catalog · Flatpak catalog · developer platform"]

    HW --> K --> CORE --> SVC --> RT --> SHELL
    RT --> APPS
    SVC --> APPS
    STORE --> APPS
    SHELL --> APPS
```

### 3.1 Layer responsibilities

| Layer | Responsibility | Owned by GAP? |
| --- | --- | --- |
| Hardware | Physical devices and firmware | No |
| GAP Kernel | Hardware abstraction, scheduling, memory, drivers, security primitives | Configuration + patches |
| GAP Core | System services, device management, audio, network, accounts, security policy | Integration + GAP services |
| GAP Runtime | Wayland compositor, Qt, portals, sandbox runtime | Mostly upstream |
| GAP Shell | Desktop experience and window-management bridge | Yes |
| GAP Apps | Productivity, media, system, and developer applications | Yes |
| GAP Store | Software discovery, installation, updates, publishing | Yes |

---

## 4. Process, memory, and file-system strategy

GAP OS does **not** reimplement mature kernel subsystems. It builds management surfaces and policy on top of them.

| Subsystem | Foundation | GAP layer |
| --- | --- | --- |
| Process scheduling | Linux CFS/EEVDF scheduler | systemd units, cgroups, `gap-taskmanager` |
| Memory management | Linux MM, zram, swap | tuning profiles, `gap-systemmonitor` |
| File systems | Btrfs, ext4, FAT/exFAT, NTFS read/write via kernel | GAP File Manager, snapshots, storage UI |
| Device model | Linux drivers, udev, firmware | `gap-deviced`, Settings, hotplug UI |
| Networking | Linux network stack | NetworkManager, `gap-network` UI |
| Audio | ALSA + PipeWire | WirePlumber policy, GAP audio UI |
| Security primitives | DAC, capabilities, namespaces, seccomp, AppArmor, LUKS2 | Polkit policy, permission UI, audit log |

### 4.1 Process manager

There is no custom scheduler in v1.0. The “process manager” is a management layer:

- systemd manages system and user services.
- cgroups isolate and account for resources.
- `gap-taskmanager` reads `/proc`, cgroup data, and systemd state.
- GAP Task Manager can stop, prioritize, and inspect processes through privileged, audited helpers.
- GAP System Monitor displays CPU, memory, disk, network, GPU, and thermal data from real kernel interfaces.

### 4.2 Memory manager

The Linux kernel owns memory management. GAP OS provides:

- zram by default on low-memory devices.
- A documented swap policy.
- Per-application memory accounting.
- OOM and pressure notifications based on real events.
- No fake “memory optimizer” button.

### 4.3 File system

Default installation layout:

```text
/boot/efi        FAT32 EFI System Partition
/boot            ext4 or Btrfs, UKI and boot entries
/                Btrfs subvolume @
/home            Btrfs subvolume @home
/.snapshots      Btrfs subvolume @snapshots
/var/log         Btrfs subvolume @log
/var/lib/flatpak Btrfs subvolume @flatpak (optional)
swap             zram by default; swapfile/partition optional
```

- Btrfs is the default for snapshots and rollback.
- ext4 remains supported for users who do not want snapshots.
- LUKS2 full-disk encryption is offered by the installer.
- Snapshots are taken before and after system updates and major package operations.
- The freedesktop.org trash specification is used for the Trash.
- File search is opt-in and local; no cloud indexing by default.

---

## 5. Display and desktop architecture

### 5.1 Wayland

Wayland is the display protocol. X11 is available only through XWayland for legacy applications. GAP OS will not build a new X11 desktop.

Reasons:

- Modern compositing, HiDPI, multiple displays, and frame pacing.
- Per-application input isolation and screen capture through portals.
- Better security model than unrestricted X11 clients.
- Required direction for KWin, Qt, PipeWire, and Flatpak portals.

### 5.2 Compositor: KWin

KWin is the compositor and window manager foundation because it already provides:

- Wayland compositing and XWayland.
- Window rules, workspaces, snapping, and multi-output handling.
- Effects and animation infrastructure.
- KDecoration window-decoration plugins.
- Screen locking and screenshot integration.
- Mature input, tablet, touch, and accessibility handling.
- Integration with Qt and KDE Frameworks.

**Phase 2 technical gate:** validate that KWin can run with GAP Shell instead of `plasmashell` in a supported, non-hacky way. If it cannot, the fallback is a wlroots compositor such as Wayfire, or a maintained KWin fork. The GAP Shell talks to compositor features through `gap-wm-bridge`, so the shell is not hard-wired to one compositor.

### 5.3 GAP Shell

GAP Shell is a custom Qt 6/QML desktop shell, not a Plasma theme.

Components:

- Top panel: workspace indicator, app menu/search, system tray, clock, notification badge.
- Dock: pinned and running apps, magnification option, progress indicators, context menus.
- Start menu: searchable app grid, recent files, power actions.
- Universal search: apps, files, settings, actions, calculator, web suggestions (opt-in).
- Notification center: history, grouping, per-app controls, Do Not Disturb.
- Quick settings: Wi-Fi, Bluetooth, audio, brightness, power mode, night light, focus, screen recording indicator.
- Desktop: icons, widgets, context menus, wallpaper management.
- Window management bridge: focus, workspaces, snapping, tiling, move/resize.
- Lock screen and login UI (later phases).

Technologies:

- Qt 6 / Qt Quick / QML for UI.
- C++ for shell plugins and performance-critical models.
- LayerShellQt for panels and overlays.
- KDecoration3 for GAP window decorations.
- D-Bus for system services.
- A shared `gap-ui` QML module for all GAP apps.

### 5.4 Window management

KWin provides the actual window management. GAP Shell provides the experience:

- Custom title bars and window controls via KDecoration.
- Snap layouts and split-screen presets.
- Drag-to-edge snapping with visual previews.
- Workspace switching with animated overview.
- Window tiling options and keyboard shortcuts.
- Per-app window rules stored in a GAP settings schema.

### 5.5 Animations and performance

Motion is part of the design system, not an afterthought:

- 120 ms for direct feedback.
- 200 ms for small transitions.
- 320 ms for surfaces and windows.
- 500 ms for expressive, infrequent transitions.
- All motion respects reduced-motion settings.
- Frame budget targets: 16.7 ms at 60 Hz; 8.3 ms at 120 Hz.
- Effects degrade gracefully on low-power GPUs.

---

## 6. Application framework

### 6.1 Native GAP apps

Native apps use:

- Qt 6 and Qt Quick/QML.
- C++ for models, file I/O, media, and platform integration.
- The shared `gap-ui` component library.
- XDG desktop entries, icons, and MIME associations.
- Portals for file chooser, screen capture, notifications, and permissions.
- systemd user services where a background component is required.

The component library includes windows, sidebars, navigation, lists, forms, dialogs, toast notifications, command palettes, empty states, and accessibility primitives.

### 6.2 Rust system services

Rust is used for GAP-owned daemons because it provides memory safety and good concurrency without a garbage collector.

Initial services:

- `gap-sessiond` — session lifecycle and startup coordination.
- `gap-settingsd` — schema-backed settings with D-Bus API.
- `gap-notifyd` — freedesktop notification server and history.
- `gap-searchd` — local indexer with SQLite FTS5.
- `gap-permissionsd` — permission policy and audit trail over portals.
- `gap-updated` — update orchestration and rollback.
- `gap-deviced` — hardware events and device capability API.
- `gap-wm-bridge` — compositor-neutral window/workspace API.

Services are small, independently restartable, and observable. They do not duplicate systemd, NetworkManager, PipeWire, or BlueZ.

### 6.3 Third-party applications

Third-party apps are delivered as **Flatpak** packages:

- Sandboxed with bubblewrap.
- Permissions mediated by xdg-desktop-portal.
- Signed repository metadata.
- Runtime updates independent of the OS.
- Compatible with existing Linux desktop apps.

GAP Store manages both Flatpak apps and native system packages. Third-party developers do not get root by default.

### 6.4 Browser and terminal engines

These are too large to build from zero for v1.0, so GAP OS uses maintained engines and builds its own product experience around them:

- **GAP Browser:** QtWebEngine (Chromium-based) with GAP UI, tabs, history, bookmarks, downloads, privacy controls, and sandboxing.
- **GAP Terminal:** a Qt/QML frontend over a real PTY, using a maintained terminal-emulation library where appropriate; the `gap` CLI is GAP-owned.

This is disclosed in the product and documentation. Replacing either engine later is a separate project.

---

## 7. System services and settings

### 7.1 Settings architecture

GAP Settings is a frontend over real services, not a local mock store.

| Settings area | Backend |
| --- | --- |
| Personalization | `gap-settingsd`, theme assets, accent tokens |
| Display | KWin output configuration, RandR-equivalent Wayland protocols |
| Sound | PipeWire / WirePlumber |
| Bluetooth | BlueZ |
| Wi-Fi / Network | NetworkManager |
| Storage | UDisks2, Btrfs, SMART |
| Power and battery | UPower, systemd-logind |
| Accounts | systemd-logind, PAM, `gap-accountsd` |
| Privacy | portal permission store, `gap-permissionsd` |
| Security | nftables/firewalld, AppArmor, LUKS2 status, Secure Boot state |
| Accessibility | Qt accessibility, Orca, desktop settings |
| Keyboard | libinput, XKB, KWin input configuration |
| Mouse/touchpad | libinput, KWin input configuration |
| Applications | desktop entries, Flatpak, APT |
| Default applications | XDG MIME associations |
| Updates | `gap-updated` |
| Developer options | real toggles only; no hidden fake modes |
| System information | `/proc`, `/sys`, DMI, systemd, GPU/display data |

Every control must either:

1. work against a real backend, or
2. be disabled with an explanation that the capability is unavailable on this system.

### 7.2 Notifications

`gap-notifyd` implements the freedesktop notification specification, stores history in SQLite, and exposes grouping and per-app controls. The shell renders notifications. Do Not Disturb is a real policy, not a visual toggle.

### 7.3 Search

`gap-searchd` indexes:

- Desktop applications.
- User files (opt-in per folder).
- Settings pages and actions.
- Recent documents.
- Calculator expressions.
- Optional web suggestions.

Index data is local. Users can exclude folders, clear the index, and disable indexing entirely.

---

## 8. Multi-user and accounts

GAP OS uses the Linux account model rather than inventing a parallel one.

| Role | Implementation |
| --- | --- |
| Administrator | Member of `sudo`/`wheel`-equivalent group; Polkit admin identity |
| Standard user | Normal Unix account; no administrative rights |
| Guest | Ephemeral account with a temporary home, removed at logout |
| System accounts | No interactive login; restricted shell |

- Login: greetd with a GAP greeter (or SDDM during development).
- Lock screen: a dedicated session-lock client integrated with KWin.
- User switching: systemd-logind and compositor session management.
- Passwords: PAM, quality checks, rate limiting, and optional hardware tokens later.
- Home directories: per-user permissions; optional encryption later.
- Account deletion: explicit data-retention choice, no silent data loss.

---

## 9. Security architecture

Security is a set of boundaries, not a badge.

### 9.1 Boundaries

| Boundary | Mechanism |
| --- | --- |
| User isolation | Linux DAC, user namespaces, per-user sessions |
| Privilege escalation | Polkit + narrow privileged helpers; no blanket root daemon |
| App sandbox | Flatpak/bubblewrap for third-party apps; AppArmor and systemd hardening for native apps |
| Device access | xdg-desktop-portal + GAP permission policy |
| Network | nftables/firewalld, default-deny inbound |
| Disk | LUKS2 full-disk encryption; TPM2 unlock optional |
| Boot | UEFI Secure Boot, signed shim/UKI, MOK enrollment for custom keys |
| Updates | Signed APT and Flatpak metadata; signature verification before install |
| Secrets | kernel keyring, portal secret service, no plaintext credentials in settings |

### 9.2 App permissions

- Third-party apps request capabilities through portals.
- GAP shows a permission prompt with a clear explanation.
- Users can review and revoke permissions in Settings.
- Permission decisions are stored in a portal-compatible permission store.
- Native GAP apps are trusted but still run with reduced privileges where practical.
- A native app is **not** claimed to be sandboxed unless it has an enforced AppArmor/systemd/Flatpak profile.

### 9.3 Firewall

- nftables is the packet filter.
- A GAP firewall service applies default policies and user rules.
- The Settings UI displays real rule state and real connection events.
- Default: deny unsolicited inbound; allow established/related; allow essential local discovery only where needed.

### 9.4 Secure Boot and encryption

- Secure Boot support uses a signed shim and signed Unified Kernel Images.
- Custom kernels require key enrollment (MOK) or a GAP-controlled signing key.
- LUKS2 encryption is offered at install time; TPM2 auto-unlock is optional and clearly explained.
- Recovery keys are generated and displayed once, with instructions to store them offline.
- The project will not claim “Secure Boot supported” until a clean install boots with Secure Boot enabled on test hardware.

### 9.5 Security limitations to disclose

- Native apps are not automatically sandboxed just because they are GAP apps.
- Secure Boot depends on firmware, key enrollment, and signed artifacts.
- Encryption protects data at rest, not a compromised running session.
- A compromised administrator account can change system policy.
- No operating system can promise absolute security.

---

## 10. Hardware abstraction and drivers

GAP OS uses the Linux hardware model. It does not create a fake “HAL” process that intercepts every device.

| Hardware | Foundation | GAP integration |
| --- | --- | --- |
| CPU | Linux scheduler, cpufreq, thermal | power profiles, system monitor |
| GPU | Mesa, Vulkan, vendor drivers | display settings, GPU monitor |
| Storage | block layer, UDisks2, SMART | file manager, storage settings, snapshots |
| USB | kernel, udev, UDisks2 | device notifications, safe removal |
| Wi-Fi/Ethernet | kernel, firmware, NetworkManager | network manager UI |
| Bluetooth | BlueZ | device pairing UI |
| Audio | ALSA, PipeWire, WirePlumber | sound settings, per-app routing |
| Microphone | ALSA/PipeWire | permission prompts, mute indicators |
| Camera | V4L2, PipeWire camera portal | camera permissions, app access |
| Keyboard/mouse/touch | libinput, KWin | input settings, gestures |
| Printers | CUPS | printer setup and queue UI |
| Displays | KWin, DRM | resolution, scaling, HDR where supported |
| Power | ACPI, UPower, logind | battery, suspend, power modes |

Driver policy:

1. Prefer upstream Linux drivers.
2. Ship firmware only where redistribution is permitted.
3. Provide a hardware compatibility list with tested devices.
4. Do not claim support for a device until it has been tested.
5. Offer a proprietary GPU driver path only if legally and technically sustainable.

---

## 11. Update architecture

### 11.1 Channels

- **Stable:** tested batches, recommended for users.
- **Insider:** earlier access for testing; clearly labeled.
- **Security:** urgent fixes that may bypass the normal batch cadence.

### 11.2 Update flow

```mermaid
sequenceDiagram
    participant UI as GAP Settings / Update Manager
    participant U as gap-updated
    participant A as APT/Flatpak
    participant S as Snapshot Service
    participant B as Boot/Recovery

    UI->>U: Check for updates
    U->>A: Refresh signed metadata
    A-->>U: Available updates
    UI->>U: Download and stage
    U->>A: Download packages/apps
    U->>S: Create pre-update snapshot
    U->>A: Apply update
    U->>S: Create post-update snapshot
    U->>B: Verify bootability / mark generation
    U-->>UI: Result + history entry
    UI->>U: Schedule restart (optional)
```

### 11.3 Rollback

- Btrfs snapshot before update.
- Boot entry for the previous generation where feasible.
- Package-level rollback for Flatpak runtimes.
- Recovery environment on the live image.
- Update history with timestamps, packages, results, and reasons.
- If an update fails to boot, the previous snapshot remains selectable.

### 11.4 What will not be claimed

- Instant rollback on file systems without snapshots.
- Zero-downtime kernel updates.
- Automatic recovery from every possible failure.
- Signed updates until signing infrastructure and verification are actually in place.

---

## 12. Boot and installer architecture

### 12.1 Boot

- UEFI first; legacy BIOS support is a later compatibility project.
- systemd-boot as the boot manager.
- Unified Kernel Image containing kernel, initramfs, and command line.
- Plymouth for the GAP boot animation.
- LUKS2 unlock integrated into the initramfs.
- Secure Boot via signed shim and UKI.
- Recovery boot entry and live recovery environment.

### 12.2 Installer

Phase 8 uses a customized **Calamares** installer:

- Branded GAP UI.
- Disk selection and guided partitioning.
- Btrfs subvolume layout.
- LUKS2 encryption.
- User creation and administrator role.
- Locale, keyboard, timezone.
- Optional third-party drivers/firmware.
- Post-install snapshot and first-boot setup.

A GAP-native installer is a later option, not a prerequisite for v1.0. Calamares is a real installer, not a mock-up.

---

## 13. Build and release architecture

| Concern | Tooling |
| --- | --- |
| Base bootstrap | `debootstrap` / `mkosi` |
| Live ISO | `live-build` |
| Installer | Calamares |
| Package repository | aptly or reprepro, signed |
| Flatpak repository | `flatpak build-update-repo`, signed |
| Image testing | QEMU/KVM |
| Hardware testing | spare laptops/desktops, UEFI, Secure Boot |
| CI | reproducible build jobs, artifact signing, checksums |
| Release metadata | version, channel, changelog, known issues, hardware matrix |

Builds must be reproducible enough to audit. Release artifacts are signed and published with checksums and provenance.

---

## 14. Performance targets

These are targets, not current results:

| Metric | Target |
| --- | --- |
| Cold boot to login (NVMe, supported hardware) | under 12 seconds |
| Idle RAM after login (shell + core services) | under 1.5 GB |
| Shell frame budget | 16.7 ms at 60 Hz; 8.3 ms at 120 Hz |
| Native app cold start | under 1.5 seconds for core apps |
| Background CPU at idle | under 2% on a modern 4-core CPU |
| Update download | resumable, delta where supported |
| Suspend/resume | reliable on tested hardware |

Performance work is measured with real profiles, not inferred from a design mock-up.

---

## 15. Risks and mitigations

| Risk | Impact | Mitigation |
| --- | --- | --- |
| KWin standalone shell integration is harder than expected | Desktop schedule slip | Phase 2 gate; fallback to Wayfire/wlroots or maintained KWin fork |
| Driver/hardware coverage | Users cannot install | Start with a tested hardware list; upstream fixes; firmware packages |
| Secure Boot signing complexity | Installation friction | Ship unsigned dev images first; add signed release path with clear docs |
| Qt/KDE dependency drift | Maintenance burden | Pin versions; own the shell and apps; avoid deep Plasma coupling |
| Browser/terminal engine scope | Delays | Use maintained engines; focus on integration and UX |
| Update breakage | Data loss / unbootable systems | Snapshot-first updates; staged channels; recovery environment |
| Sandbox gaps in native apps | Security overclaim | Document; enforce Flatpak for third-party; add AppArmor profiles |
| Solo/small-team capacity | Unrealistic scope | Phase gates; v1.0 scope control; no independent kernel |

---

## 16. Decision records

- [`ADR-0001`](adr/0001-linux-foundation.md) — Linux distribution foundation
- [`ADR-0002`](adr/0002-wayland-kwin-shell.md) — Wayland, KWin, and GAP Shell
- [`ADR-0003`](adr/0003-qt-rust-stack.md) — Qt/QML apps and Rust services
- [`ADR-0004`](adr/0004-packaging-updates.md) — APT, Flatpak, Btrfs snapshots
- [`ADR-0005`](adr/0005-build-installer-boot.md) — Debian build, Calamares, UEFI boot
- [`ADR-0006`](adr/0006-security-model.md) — Security boundaries and claims

---

## 17. What Phase 1 does not build

To keep the project honest:

- No kernel source tree is vendored.
- No bootable image is produced.
- No desktop shell is implemented.
- No settings toggle is wired.
- No installer is built.
- No security feature is claimed as active.

Phase 1 establishes the decisions and design system that later phases must implement and test.
