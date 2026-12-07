# ADR-0002 — Wayland, KWin, and a Custom GAP Shell

- **Status:** Accepted with a Phase 2 technical gate
- **Date:** 2026-12-06
- **Phase:** 1
- **Deciders:** GAP OS architecture team

## Context

GAP OS needs a modern display stack with:

- Smooth compositing and animations.
- Multiple displays, HiDPI, mixed refresh rates.
- Window snapping, workspaces, and tiling.
- XWayland for legacy apps.
- Screen capture and recording through portals.
- Secure input and per-app isolation.
- A custom desktop experience, not a reskinned existing desktop.

Building a compositor from scratch is possible but would consume the entire early roadmap. Using an existing compositor as a foundation is more realistic.

## Decision

- **Display protocol:** Wayland. X11 only through XWayland.
- **Compositor foundation:** **KWin** from the Plasma 6 generation.
- **Desktop shell:** **GAP Shell**, a custom Qt 6/QML shell using LayerShellQt.
- **Window decorations:** KDecoration3 plugins.
- **Compositor abstraction:** `gap-wm-bridge` exposes window, workspace, and snapping state over D-Bus so the shell is not hard-wired to one compositor.

GAP Shell is **not** a Plasma theme. It replaces `plasmashell` with a GAP-owned shell.

## Phase 2 gate

Before investing in the full shell, validate:

1. KWin runs as a Wayland compositor without Plasma Shell.
2. LayerShellQt panels and overlays work.
3. Window list, focus, workspace, and snapping state are available.
4. A Qt app and an XWayland app run correctly.
5. Screen capture and portals work.
6. Login/logout and session shutdown are clean.

If the gate fails, evaluate:

- A wlroots compositor such as **Wayfire**.
- A maintained **KWin fork** with a documented patch set.
- Another mature compositor with the required protocols.

The shell remains compositor-neutral where practical.

## Consequences

### Positive
- Mature Wayland compositor with years of hardware and input work.
- Effects, animations, decorations, and XWayland already exist.
- Qt/KDE ecosystem integration.
- Faster path to a real desktop.

### Negative
- KWin is a large dependency.
- Standalone-shell support must be proven.
- Some Plasma integration assumptions may need patching.
- KWin’s release cadence affects GAP.

## Rejected alternatives

- **Build a compositor from scratch (Smithay/wlroots):** too large for Phase 2; revisit for a future GAP Compositor.
- **Use Plasma Shell with a custom theme:** not original enough; limited control over the desktop model.
- **Use GNOME Shell extensions:** extension API constraints and GNOME identity.
- **Use X11:** weak security model and declining ecosystem.
