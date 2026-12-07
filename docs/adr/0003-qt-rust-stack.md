# ADR-0003 — Qt/QML for Apps, Rust for System Services

- **Status:** Accepted
- **Date:** 2026-12-06
- **Phase:** 1
- **Deciders:** GAP OS architecture team

## Context

GAP OS needs a UI stack that supports:

- GPU-accelerated, animated interfaces.
- A consistent component library across 20 applications.
- Wayland and HiDPI.
- Accessibility and keyboard navigation.
- Media, web, and terminal integration.
- A large enough ecosystem to avoid building every primitive from scratch.

System services need memory safety, predictable performance, and safe concurrency.

## Decision

### Native applications and shell
- **Qt 6**
- **Qt Quick / QML**
- **C++** for performance-critical models and platform integration
- Shared **GAP UI** QML module
- LayerShellQt for shell panels
- KDecoration3 for window decorations

### GAP-owned system services
- **Rust**
- D-Bus interfaces
- systemd user/system units
- SQLite for local state where appropriate

### Third-party apps
- **Flatpak**
- xdg-desktop-portal
- bubblewrap sandbox

## Rationale

Qt/QML is mature, GPU-accelerated, Wayland-native, and well suited to a polished desktop shell. It has strong media, web, and accessibility foundations. C++ integration is straightforward and performance is predictable.

Rust is a good fit for daemons that parse untrusted data, manage permissions, or coordinate privileged operations. It avoids garbage-collection pauses and reduces memory-safety classes of bugs.

Using one UI toolkit for the shell and apps creates visual and behavioral coherence. Using Flatpak for third-party software provides a real sandbox and a sustainable packaging path.

## Consequences

### Positive
- One coherent UI stack.
- Strong Wayland/HiDPI support.
- Reuse across shell and apps.
- Memory-safe services.
- Real third-party app ecosystem through Flatpak.

### Negative
- Qt is a large dependency.
- QML performance requires discipline.
- Rust and C++ interop needs clear boundaries; D-Bus is the default boundary.
- Two toolchains must be maintained.

## Rules

- Do not put business logic in QML.
- Do not duplicate settings or permissions in app-local state.
- Do not use Rust for UI unless there is a demonstrated need.
- Do not claim an app is sandboxed unless a sandbox profile is enforced.
- Third-party apps must not require root.

## Rejected alternatives

- **Electron for every app:** unacceptable memory and startup overhead for a lightweight OS.
- **GTK-only:** viable, but less flexible for the desired shell and media integration; GNOME identity is hard to escape.
- **Flutter:** promising, but desktop Linux integration, accessibility, and native shell protocols are less mature for this use case.
- **All-C++:** workable, but weaker memory safety for daemons.
- **All-Rust UI:** ecosystem and accessibility risk for a full desktop suite.
