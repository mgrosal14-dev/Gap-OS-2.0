# GAP OS — Development Progress

**Last updated:** 2026-12-12
**Current phase:** Phase 2 — Bootable Base & Desktop Environment
**Release status:** The base image boots in QEMU. The Phase 2A standalone KWin milestone passed on emulated DRM. GAP Shell and release integration are pending.

Legend:

- `[x]` complete and verified
- `[~]` in progress
- `[ ]` not started
- **Gate** — requires a specific test before it can be claimed

---

## Phase status

| Phase | Name | Status |
| --- | --- | --- |
| 1 | Identity & Architecture | **Complete (verified)** |
| 2 | Bootable Base & Desktop Environment | **Base boot and standalone KWin verified** |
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
- [x] Define the build container (Debian 13 + `debootstrap`, QEMU, OVMF, `systemd-boot`).
- [x] Create reproducible build scripts (`image/scripts/build-base-image.sh`).
- [x] Create the Windows build wrapper (`image/build.ps1`).
- [x] Create the Linux build wrapper (`image/build.sh`).
- [x] Document the Windows-host workflow (`image/README.md`).
- [x] Record the first successful image build.
- [ ] Provision a native Debian 13 build VM for release builds.
- [ ] Record tool versions and pin the Debian snapshot.

### Base image
- [x] Minimal Debian bootstrap.
- [x] Add GAP `/etc/os-release` and identity.
- [x] Add systemd, D-Bus, udev, serial console.
- [x] Create UEFI systemd-boot layout.
- [x] Assemble a GPT disk image (ESP + ext4 root).
- [x] Verify QEMU/OVMF boot (`GAP_OS_BOOT_OK`). Evidence: `docs/evidence/phase-2a-serial.log`.
- [ ] Build `gap-kernel` package.
- [ ] Add Polkit, NetworkManager, PipeWire, BlueZ, CUPS.
- [ ] Add common firmware.
- [ ] Add Plymouth boot theme.
- [ ] Convert to a signed UKI boot path.

### Phase 2A standalone KWin milestone
- [x] Create the standalone compositor test harness with LayerShellQt and Qt test clients.
- [x] Run KWin on the guest's DRM backend without `plasmashell`.
- [x] Verify keyboard and mouse input delivery to a Qt Wayland client.
- [x] Verify native window creation, move, resize, minimize, maximize, and restore.
- [x] Switch away from and back to a virtual desktop and verify window focus.
- [x] Validate rendering of the LayerShellQt panel and Qt app and record a second frame after the stability interval.
- [x] Repeat the full test after a clean image rebuild through the Windows wrapper.
- [x] Record failed attempts, fixes, and the passing run in the [Phase 2 record](phase-2.md).
- [ ] Validate panel input, window-list integration, and snapping.
- [ ] Validate XWayland.
- [ ] Validate screenshot and screencast portals.
- [ ] Repeat on a GPU-capable VM or native UEFI machine.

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

1. The base image boots to a login prompt but has no desktop environment, compositor, or apps.
2. There is no `gap-kernel` build; the image uses Debian's `linux-image-amd64`.
3. There is no installer.
4. There is no update service.
5. There is no sandbox, firewall, encryption, or Secure Boot implementation.
6. The Debian mirror is unpinned; release builds need a snapshot and package lock.
7. The logo wordmark currently uses a font stack; production outlines/embedding are pending.
8. The boot animation is a concept, not an implementation.
9. Hardware support is inherited from Linux in theory; nothing has been tested.
10. The archived base image has ext4 summary discrepancies. The KWin gate also recorded a `virtio_gpu` warning at VM shutdown after all 14 assertions passed. [Phase 2 evidence](phase-2.md#phase-2a-milestone--standalone-kwin-validation)

---

## Next actions

1. Pin the Debian snapshot and record the package manifest for Phase 2B.
2. Complete the remaining compositor integration checks on the pinned image and repeat the stability test on a GPU-capable target.
3. Add the GAP Plymouth theme and validate the UKI boot path.
4. Start GAP Shell after the required compositor integration checks pass.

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
| 2026-12-07 | Build base image in a Debian 13 Docker container on Windows | `image/README.md` |
| 2026-12-07 | Base image uses loose kernel + initrd until the UKI path lands | `docs/phase-2.md` |
