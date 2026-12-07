# GAP OS — Product Vision

## 1. The idea

Every operating system makes a promise about how computing should feel.

- Windows promises familiarity and reach.
- macOS promises coherence and craft.
- Linux promises ownership and freedom.

GAP OS is built in the space between those promises: a system that is immediately learnable, beautifully consistent, genuinely open, and pleasant to use every day.

**Tagline:** *Space to become.*

## 2. What “real operating system” means here

For GAP OS, “real” is a testable definition:

1. It boots on real hardware from its own image.
2. It runs a Linux kernel, init system, userspace, and device drivers.
3. It has persistent user accounts, a file system, networking, audio, and power management.
4. It installs to a disk, creates users, and boots into its own desktop.
5. It can update itself, verify packages, and recover from a failed update.
6. Its applications perform real work against real system services.
7. It can be used without a browser tab pretending to be a computer.

A web page that imitates a desktop is not GAP OS. A themed Linux desktop with fake buttons is not GAP OS either. GAP OS is the distribution, the system services, and the desktop experience together.

## 3. Product principles

### Calm by default
The system should be quiet. No unnecessary background daemons, no attention-seeking notifications, no visual noise. Performance and battery life are design features.

### Coherent, not copied
GAP OS learns from Windows, macOS, and Linux, but does not reproduce their branding or exact layouts. Every surface should feel like it belongs to the same system.

### Capable without being complicated
Common tasks are one or two actions away. Advanced controls exist, but they are revealed progressively rather than crowding the default experience.

### Open by construction
The system is built on open standards and open-source foundations. Users can inspect, replace, and extend the system. Developer tools are first-class.

### Honest interfaces
A control either works or explains exactly why it does not. There are no decorative toggles, no fake progress bars, and no security theater.

### Safe by default
Reasonable protections are enabled out of the box, but the system never overstates them. Security boundaries are documented, testable, and visible.

### Room to become
The desktop is customizable at a structural level: accent colors, themes, layouts, widgets, keyboard-driven workflows, and virtual desktops. Customization should not require forking the shell.

## 4. Target users

### The everyday user
Wants a fast, attractive computer for browsing, files, media, notes, and communication. Should never need a terminal.

### The creative professional
Wants a distraction-free workspace, reliable color and display handling, good window management, and predictable performance.

### The developer
Wants a real terminal, package management, containers, multiple runtimes, and the ability to modify the system without fighting it.

### The privacy-conscious user
Wants clear permissions, a real firewall, encrypted storage, and no hidden telemetry.

### The organization
Wants multiple accounts, administrator/standard roles, update control, device management hooks, and a documented security model.

## 5. Experience pillars

### 5.1 The desktop

- A top panel with system status, clock, and workspace controls.
- A macOS-inspired dock that is original in form and behavior.
- A Windows-inspired Start menu that is fast, searchable, and keyboard-first.
- A Spotlight-style universal search for apps, files, settings, and actions.
- Multiple virtual desktops with smooth, direct manipulation.
- Window snapping, split-screen, and tiling layouts.
- Desktop widgets that are real applications, not decorative mock-ups.
- A notification center and quick settings panel backed by real hardware services.

### 5.2 The file system

- A file manager with tabs, previews, search, drag-and-drop, and real file operations.
- Standard folders: Downloads, Documents, Pictures, Videos, Music.
- A trash can that follows the freedesktop.org trash specification.
- Storage management for internal disks, removable media, and snapshots.
- File search powered by an opt-in indexer.
- Common formats handled by real decoders and libraries, not filename checks.

### 5.3 The applications

GAP apps share a component library, keyboard model, accessibility behavior, and visual language. Each app performs real work. The suite includes:

Browser, File Manager, Settings, Terminal, Text Editor, Calculator, Calendar, Clock, Photos, Music, Video Player, Store, Task Manager, System Monitor, Notes, Screen Recorder, Screenshot, Archive Manager, Network Manager, and Control Center.

### 5.4 The system

- A complete Settings application that controls real backends.
- A package/store experience for discovering, installing, updating, and removing software.
- A terminal with a real PTY, Linux commands, package management, and scripting.
- Multiple users: administrator, standard, and guest.
- Login, lock screen, user switching, and permissions.
- Updates with history, staging, rollback, and recovery.
- Hardware support through Linux drivers and GAP integration services.

## 6. Non-goals for v1.0

These are deliberately out of scope for the first release:

- Writing a new kernel from scratch.
- Binary compatibility with Windows `.exe` applications.
- A complete clone of macOS or Windows.
- A mobile phone operating system.
- A cloud-only desktop.
- Running on every possible device at launch.
- A proprietary app store with mandatory lock-in.
- Claiming “military-grade security” or similar marketing language.

Some of these may become research projects later. They are not allowed to block a working v1.0.

## 7. Success criteria for v1.0

GAP OS v1.0 is successful when:

1. A clean install completes on supported UEFI hardware.
2. The system boots to the GAP desktop without manual repair.
3. A user can create an encrypted installation, log in, and use the file manager, browser, terminal, settings, and media apps.
4. Updates can be checked, downloaded, installed, and rolled back.
5. A second user account can be created and switched to.
6. The firewall, permissions, and sandbox boundaries are documented and testable.
7. The desktop remains responsive under normal multitasking.
8. An application can be installed and removed from GAP Store.
9. The system recovers from a failed update or an unbootable snapshot.
10. The release has a known-issues list, hardware matrix, checksums, and upgrade notes.

## 8. Brand promise

GAP OS should feel like a premium tool that gets out of the way. The brand is dark, precise, and quietly optimistic: a threshold rather than a wall.

**Brand line:** *Space to become.*
