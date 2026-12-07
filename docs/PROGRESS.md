# GAP OS — Development Progress

**Last updated:** 2026-12-06
**Current phase:** Phase 1 — Identity & Architecture
**Release status:** No bootable image exists.

Legend:

- `[x]` complete and verified
- `[~]` in progress
- `[ ]` not started
- **Gate** — requires a specific test before it can be claimed

---

## Phase status

| Phase | Name | Status |
| --- | --- | --- |
| 1 | Identity & Architecture | **Complete (after verification)** |
| 2 | Bootable Base & Desktop Environment | Not started |
| 3 | GAP Core Services | Not started |
| 4 | File System & Hardware | Not started |
| 5 | GAP Applications | Not started |
| 6 | GAP Store & Developer Platform | Not started |
| 7 | Security & Accounts | Not started |
| 8 | Installer & Boot System | Not started |
| 9 | Testing & Release | Not started |

---

## Phase 1 checklist

### Vision and scope
- [x] Define GAP OS as a real Linux distribution, not a simulator.
- [x] Define “real operating system” acceptance criteria.
- [x] Define non-goals for v1.0.
- [x] Document the product principles.
- [x] Document the target users.

### Architecture
- [x] Choose Linux as the kernel foundation.
- [x] Define GAP Kernel as a downstream Linux LTS package.
- [x] Choose Debian stable as the distribution base.
- [x] Define system layers and responsibilities.
- [x] Define the process/memory/file-system strategy.
- [x] Define Wayland/KWin/GAP Shell.
- [x] Define the Qt/QML native app framework.
- [x] Define Rust system services.
- [x] Define Flatpak for third-party apps.
- [x] Define APT for system packages.
- [x] Define Btrfs snapshots and rollback.
- [x] Define security boundaries and limitations.
- [x] Define hardware integration.
- [x] Define update architecture.
- [x] Define boot and installer architecture.
- [x] Define build and release tooling.
- [x] Define performance targets.
- [x] Document risks and mitigations.

### ADRs
- [x] ADR-0001: Linux foundation.
- [x] ADR-0002: Wayland/KWin/GAP Shell.
- [x] ADR-0003: Qt/QML + Rust.
- [x] ADR-0004: APT + Flatpak + Btrfs.
- [x] ADR-0005: Debian build + Calamares + UEFI.
- [x] ADR-0006: Security model.

### Brand
- [x] Define brand idea and attributes.
- [x] Create original “Threshold” mark.
- [x] Create app icon.
- [x] Create dark and light lockups.
- [x] Create mono marks.
- [x] Define color system.
- [x] Define accent presets.
- [x] Define typography.
- [x] Define spacing, radii, elevation, blur.
- [x] Define motion tokens.
- [x] Define iconography rules.
- [x] Define wallpaper direction.
- [x] Create a sample wallpaper.
- [x] Define boot-animation concept (not implemented).
- [x] Define voice/copy rules.
- [x] Define accessibility rules.
- [x] Create design tokens.

### Project tracking
- [x] Create requirements traceability matrix.
- [x] Create phase roadmap.
- [x] Create progress checklist.
- [x] Create Phase 1 acceptance checks.
- [x] Create verification scripts.

---

## Phase 2 checklist

### Build laboratory
- [ ] Provision Debian 13 build VM.
- [ ] Record tool versions.
- [ ] Install `debootstrap`, `live-build`/`mkosi`, QEMU/KVM.
- [ ] Create reproducible build scripts.
- [ ] Create `make image` workflow.
- [ ] Document Windows-host workflow.

### Base image
- [ ] Minimal Debian bootstrap.
- [ ] Build `gap-kernel` package.
- [ ] Add GAP `/etc/os-release` and identity.
- [ ] Add systemd, D-Bus, Polkit, udev.
- [ ] Add NetworkManager, PipeWire, BlueZ, CUPS.
- [ ] Add common firmware.
- [ ] Add Plymouth boot theme.
- [ ] Create UEFI systemd-boot + UKI.
- [ ] Boot image in QEMU.

### Compositor gate
- [ ] Run KWin without `plasmashell`.
- [ ] Validate LayerShellQt panels.
- [ ] Validate window list/workspace/snap state.
- [ ] Validate XWayland.
- [ ] Validate Qt app.
- [ ] Validate screen capture/portals.
- [ ] Document result and fallback.

### GAP Shell v0.1
- [ ] Top panel.
- [ ] Clock.
- [ ] Workspace indicator.
- [ ] Dock.
- [ ] Start menu.
- [ ] App search.
- [ ] Window list/focus.
- [ ] Quick settings: Wi-Fi.
- [ ] Quick settings: volume.
- [ ] Quick settings: brightness.
- [ ] Quick settings: power.
- [ ] Wallpaper.
- [ ] Accent theme.
- [ ] Notifications placeholder? Only if functional; otherwise omit.
- [ ] Window snapping.
- [ ] Workspace switching.
- [ ] Shutdown/restart.
- [ ] Reduced-motion support.

### Transitional apps
- [ ] Real terminal.
- [ ] Real file manager.
- [ ] Real settings shell.
- [ ] Real text editor.
- [ ] Real browser.
- [ ] Label non-GAP apps honestly.

### Exit tests
- [ ] UEFI boot to login.
- [ ] Login to GAP Shell.
- [ ] Launch three real apps.
- [ ] Move/resize/minimize/maximize/close.
- [ ] Snap windows.
- [ ] Switch workspaces.
- [ ] Real quick-setting changes.
- [ ] Clean shutdown/reboot.
- [ ] Clean-VM rebuild.
- [ ] Known-limitations document.

---

## Application status

| App | Phase | Status | Notes |
| --- | --- | --- | --- |
| GAP Browser | 5 | Not started | QtWebEngine planned |
| GAP File Manager | 4–5 | Not started | KIO planned |
| GAP Settings | 4–5 | Not started | Real backends only |
| GAP Terminal | 5 | Not started | PTY + terminal engine |
| GAP Text Editor | 5 | Not started | |
| GAP Calculator | 5 | Not started | |
| GAP Calendar | 5 | Not started | |
| GAP Clock | 5 | Not started | |
| GAP Photos | 5 | Not started | |
| GAP Music | 5 | Not started | |
| GAP Video Player | 5 | Not started | |
| GAP Store | 6 | Not started | |
| GAP Task Manager | 3–5 | Not started | |
| GAP System Monitor | 3–5 | Not started | |
| GAP Notes | 5 | Not started | |
| GAP Screen Recorder | 5 | Not started | |
| GAP Screenshot | 5 | Not started | |
| GAP Archive Manager | 5 | Not started | |
| GAP Network Manager | 4–5 | Not started | |
| GAP Control Center | 3–5 | Not started | |

---

## Known limitations (current)

1. There is no bootable GAP OS image.
2. There is no GAP kernel build.
3. There is no GAP Shell.
4. There are no GAP applications.
5. There is no installer.
6. There is no update service.
7. There is no sandbox, firewall, encryption, or Secure Boot implementation.
8. The logo wordmark currently uses a font stack; production outlines/embedding are pending.
9. The boot animation is a concept, not an implementation.
10. Hardware support is entirely inherited from Linux in theory; nothing has been tested.

---

## Next actions

1. Run Phase 1 verification.
2. Review and accept ADRs.
3. Provision the Debian 13 build VM.
4. Begin Phase 2A: build laboratory.
5. Run the Phase 2C compositor gate before committing to the full shell.

---

## Decision log

| Date | Decision | Record |
| --- | --- | --- |
| 2026-12-06 | Linux distribution foundation | ADR-0001 |
| 2026-12-06 | Wayland + KWin + custom GAP Shell | ADR-0002 |
| 2026-12-06 | Qt/QML apps + Rust services | ADR-0003 |
| 2026-12-06 | APT + Flatpak + Btrfs snapshots | ADR-0004 |
| 2026-12-06 | Debian build + Calamares + UEFI-first | ADR-0005 |
| 2026-12-06 | Security boundaries and honest claims | ADR-0006 |
