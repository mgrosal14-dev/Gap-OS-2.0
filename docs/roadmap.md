# GAP OS — Development Roadmap

**Status:** Phase 1 complete after verification
**Rule:** A phase is not complete because code exists. It is complete when its exit criteria pass.

---

## Schedule reality

A complete operating system with a custom desktop, twenty real applications, a store, multi-user security, an installer, and hardware support is a multi-year product.

Order-of-magnitude estimates:

| Team | Time to a credible v1.0 |
| --- | --- |
| One full-time developer | 30–48+ months |
| Small team (3–5 people) | 18–30 months |
| Funded team (8–12 people) | 12–18 months |

These are planning ranges, not promises. The phases below are sequenced so each one produces something real and testable.

---

## Phase 1 — Identity & Architecture

**Status:** Complete after Phase 1 verification

### Goal
Establish the product identity, technical foundation, and development discipline before writing system code.

### Deliverables
- Product vision and non-goals.
- Kernel/base decision with alternatives.
- Complete layered architecture.
- Desktop, app, service, security, update, boot, and hardware strategy.
- Architecture Decision Records.
- Original GAP OS logo, icon, wordmark, and design tokens.
- Requirements traceability matrix.
- Development progress checklist.
- Verification scripts.

### Exit criteria
- [x] Architecture and ADRs reviewed and internally consistent.
- [x] Logo and design tokens exist and validate.
- [x] Roadmap has testable exit criteria.
- [x] Phase 1 deliverables are documented separately from later boot evidence.
- [x] Phase 2 prerequisites and technical gates are documented.

### Non-goals
- No kernel build.
- No bootable image.
- No shell or apps.
- No installer.

---

## Phase 2 - Bootable Base & Desktop Environment (v0.1)

**Status:** 2A boot verified. The [Phase 2 record](phase-2.md) tracks base hardening, compositor validation, and shell work.

### Goal
Produce the first real GAP OS developer image: it boots in a VM, logs in, runs a minimal GAP Shell, and manages real windows.

### Workstreams

#### 2A. Build laboratory
- Provision Debian 13 build VM.
- Install `debootstrap`, `live-build` or `mkosi`, QEMU/KVM, and build dependencies.
- Establish reproducible build scripts and artifact directories.
- Add a `make image` target that builds a raw disk image.
- Document the build on Windows via a Linux VM.

#### 2B. Base image
- Minimal Debian stable bootstrap.
- `gap-kernel` package from a pinned Linux LTS source.
- systemd, D-Bus, Polkit, udev, NetworkManager, PipeWire, BlueZ, CUPS.
- Firmware packages for common hardware.
- GAP release identity, `/etc/os-release`, Plymouth boot splash.
- UEFI systemd-boot + UKI.
- QEMU boot test.

#### 2C. Compositor gate
- Run KWin Wayland without `plasmashell`.
- Validate LayerShellQt panels, window list, workspace events, and screenshots.
- Validate XWayland and a Qt app.
- If the gate fails, document the failure and evaluate Wayfire or a maintained KWin fork before proceeding.

#### 2D. GAP Shell v0.1
- Top panel with clock, workspace indicator, and system status.
- Dock with pinned/running apps.
- Start menu with app search and power actions.
- Window list/focus integration through `gap-wm-bridge`.
- Basic quick settings: Wi-Fi, volume, brightness, power.
- GAP wallpaper and accent theme.
- Smooth open/close/minimize animations where compositor support allows.
- Window snapping and workspace switching.

#### 2E. Launchable apps
Use existing real applications during the transition, clearly labeled as placeholders if they are not GAP apps:
- Terminal (real).
- File manager (real).
- Settings shell (real pages only; no fake controls).
- Text editor (real).
- Browser (real engine).

### Exit criteria
- [ ] Image boots to GAP login in QEMU with UEFI.
- [ ] User logs in and reaches GAP Shell.
- [ ] Dock launches at least three real applications.
- [ ] Windows can be moved, resized, minimized, maximized, closed, and snapped.
- [ ] Multiple workspaces work.
- [ ] Quick settings change real Wi-Fi/volume/brightness state.
- [ ] Shutdown and reboot work cleanly.
- [ ] Build is reproducible from a clean VM.
- [ ] Known limitations are documented.

### Non-goals
- Installer.
- Store.
- Full app suite.
- Production security certification.

---

## Phase 3 — GAP Core Services (v0.2)

**Status:** Not started

### Goal
Give the desktop a stable, GAP-owned service layer instead of ad-hoc app logic.

### Deliverables
- `gap-sessiond`: session startup, environment, recovery after shell crash.
- `gap-settingsd`: schema-backed settings with D-Bus API and migrations.
- `gap-notifyd`: notification server, history, grouping, Do Not Disturb.
- `gap-searchd`: local indexer for apps, files, settings, and actions.
- `gap-wm-bridge`: compositor-neutral window/workspace API.
- `gap-deviced`: hardware events and capability reporting.
- `gap-permissionsd`: permission policy and audit log foundations.
- `gap-updated` skeleton with real APT/Flatpak status queries.
- Structured logging and crash reporting.
- systemd user units and service supervision.

### Exit criteria
- [ ] Services start, stop, and restart cleanly.
- [ ] Settings persist across reboot and migrate between schema versions.
- [ ] Notifications appear and are stored.
- [ ] Search returns real apps/files/settings.
- [ ] Window list and workspace state are accurate.
- [ ] No service polls unnecessarily at idle.
- [ ] D-Bus APIs are documented and tested.

---

## Phase 4 — File System & Hardware (v0.3)

**Status:** Not started

### Goal
Make GAP OS a usable daily computer: real files, storage, network, audio, displays, input, and devices.

### Workstreams
- GAP File Manager: tabs, create/delete/rename, copy/move, drag-and-drop, previews, properties, trash, search.
- Storage: internal disks, removable media, mounting, SMART, snapshots, storage usage.
- USB: hotplug, safe removal, device notifications.
- Display: resolution, refresh rate, scaling, arrangement, night light.
- Audio: output/input selection, per-app volume, microphone mute indicator.
- Bluetooth: pairing, trust, connect/disconnect.
- Wi-Fi/Ethernet: NetworkManager integration, known networks, captive portals.
- Keyboard, mouse, touchpad, touchscreen settings through libinput/KWin.
- Power: battery, suspend, power profiles, lid behavior.
- Printers: CUPS discovery and queue management.
- Camera: V4L2/PipeWire portal access and permissions.
- File search indexer integration.
- Common format support: images, audio, video, archives, PDFs, text, Office documents where a real engine exists.

### Exit criteria
- [ ] File operations are real and safe (no fake progress bars).
- [ ] Trash follows the freedesktop specification.
- [ ] Search returns correct results and can be disabled.
- [ ] USB drives mount/unmount safely.
- [ ] Wi-Fi, Bluetooth, audio, display, and power changes are real.
- [ ] Settings pages cover each area with tested backends.
- [ ] Hotplug and suspend/resume pass on at least two devices.

---

## Phase 5 — GAP Applications (v0.5)

**Status:** Not started

### Goal
Replace transitional apps with the GAP application suite.

### Priority order
1. GAP Terminal
2. GAP Settings
3. GAP File Manager
4. GAP Text Editor
5. GAP Calculator
6. GAP Notes
7. GAP Calendar
8. GAP Clock
9. GAP Photos
10. GAP Music
11. GAP Video Player
12. GAP Task Manager
13. GAP System Monitor
14. GAP Screenshot
15. GAP Screen Recorder
16. GAP Archive Manager
17. GAP Network Manager
18. GAP Control Center
19. GAP Browser
20. GAP Store (initial)

### Application rules
- Every visible control is wired or disabled with an explanation.
- Every app has a real data model and persistence path.
- Every app supports keyboard navigation and accessibility.
- Every app uses the shared GAP UI library.
- Every app is tested on the supported display scaling matrix.
- Browser and terminal engines are disclosed honestly.

### Exit criteria
- [ ] All twenty apps launch and perform their core task.
- [ ] Core apps survive a full day of normal use without data loss.
- [ ] File formats are handled by real decoders.
- [ ] Media playback works with PipeWire and hardware acceleration where available.
- [ ] Screen capture/recording works through portals.
- [ ] No placeholder buttons remain in core apps.
- [ ] Accessibility smoke tests pass.

---

## Phase 6 — GAP Store & Developer Platform (v0.6)

**Status:** Not started

### Goal
Make software installation, updates, and third-party publishing real.

### Deliverables
- Store UI: discover, search, categories, screenshots, descriptions, ratings/reviews policy, installed apps, updates.
- APT catalog for native system packages.
- Flatpak catalog and runtime management.
- Install, uninstall, update, cancel, and retry with real progress.
- Permission display and management.
- Signed repository metadata.
- Developer CLI: `gap dev init`, `gap dev build`, `gap dev validate`, `gap dev publish`.
- Publisher accounts, signing keys, manifest validation, review workflow.
- Store update history and rollback notes.

### Exit criteria
- [ ] A real Flatpak app can be installed, launched, updated, and removed.
- [ ] A native system package can be installed/removed with authentication.
- [ ] Updates are signature-verified.
- [ ] Store search and categories return real results.
- [ ] A developer can package and publish a test app to a staging repository.
- [ ] Permission changes are reflected in the app’s sandbox.
- [ ] No fake ratings or install counts.

---

## Phase 7 — Security & Accounts (v0.8)

**Status:** Not started

### Goal
Deliver multi-user operation and defensible security boundaries.

### Deliverables
- Administrator, standard, and guest accounts.
- Login greeter and lock screen.
- User switching.
- Password policy, PAM integration, rate limiting.
- Permission prompts and permission management UI.
- Flatpak sandboxing and portal policies.
- AppArmor/systemd hardening for native apps where feasible.
- Firewall service and Settings UI.
- LUKS2 encryption in the installer.
- Secure Boot signing and key-enrollment flow.
- Signed updates.
- Security event log and notifications.
- Recovery-key workflow.

### Exit criteria
- [ ] Two users can log in, switch, and keep separate data.
- [ ] Standard users cannot perform administrative actions without authentication.
- [ ] Guest data is removed at logout.
- [ ] Permission prompts are accurate and revocable.
- [ ] Firewall rules are real and testable.
- [ ] An encrypted install boots and unlocks correctly.
- [ ] Secure Boot install passes on at least one test machine.
- [ ] Security documentation states limitations clearly.
- [ ] No security feature is claimed without a test.

---

## Phase 8 — Installer & Boot System (v0.9)

**Status:** Not started

### Goal
Turn the developer image into an installable operating system.

### Deliverables
- Branded Calamares installer.
- Guided and manual partitioning.
- Btrfs subvolume layout and snapshots.
- LUKS2 encryption and recovery key.
- User/administrator creation.
- Locale, keyboard, timezone.
- Bootloader installation and UKI generation.
- First-boot setup.
- Recovery environment and boot entry.
- Live ISO build pipeline.
- Secure Boot signing/verification.
- Upgrade path from beta installs.
- Rollback testing.

### Exit criteria
- [ ] Clean install on UEFI hardware completes without terminal intervention.
- [ ] Installed system boots to GAP login.
- [ ] Encrypted install works.
- [ ] Secure Boot install works on tested firmware.
- [ ] Recovery/rollback restores a bootable system after a failed update.
- [ ] Installer handles disk errors without data loss.
- [ ] ISO checksums and signatures are published.
- [ ] Installation documentation is accurate.

---

## Phase 9 — Testing & Release (v1.0)

**Status:** Not started

### Goal
Ship a release that is honest about what works.

### Deliverables
- Hardware compatibility matrix.
- Automated boot, install, update, and rollback tests.
- Performance benchmarks and regression budgets.
- Accessibility audit.
- Security review and threat-model update.
- Localization framework and initial languages.
- Documentation: user guide, admin guide, recovery guide, developer guide.
- Release notes and known issues.
- Beta program and feedback loop.
- Signed release artifacts, checksums, provenance.
- Support and update policy.

### Exit criteria
- [ ] Release candidate passes the test matrix.
- [ ] No critical data-loss or boot-blocking bugs.
- [ ] Update and rollback pass repeated tests.
- [ ] Supported hardware list is accurate.
- [ ] Known issues are published.
- [ ] Upgrade path from the previous beta is tested.
- [ ] v1.0 artifacts are signed and archived.

---

## Cross-phase engineering rules

1. **One source of truth.** Settings, permissions, and state live in services, not duplicated across apps.
2. **No mock backends in shipped builds.** Development mocks must be compile-time gated and clearly labeled.
3. **Test on hardware, not only in a VM.**
4. **Snapshot before destructive operations.**
5. **Measure performance before optimizing.**
6. **Do not add a background service without a lifecycle, idle budget, and failure mode.**
7. **Every release updates `docs/PROGRESS.md` and the known-issues list.**
8. **A feature is done when it is implemented, integrated, tested, documented, and honest.**

---

## Next milestone

Run the Phase 2C compositor gate and record which checks pass for standalone KWin, the LayerShellQt panel, and the Qt test client. Validate the required window-management and portal paths before starting GAP Shell. Track the Debian snapshot and boot branding under Phase 2B. [Phase 2 details](phase-2.md)
