# Requirements Traceability Matrix

This matrix maps the GAP OS brief to the architecture and the phase where each capability becomes real.

**Status values**

- **Phase 1** — decision, design, or asset delivered; implementation still pending.
- **Planned** — assigned to a phase, not implemented.
- **Gate** — requires a technical or hardware test before it can be claimed.

No item is marked “done” unless it has been built and tested.

---

## 1. Brand and identity

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| OS name GAP OS | Product name fixed | 1 | Phase 1 |
| Developer/brand GAP | Brand system | 1 | Phase 1 |
| System name Gap Core | User-space platform name | 1 | Phase 1 |
| Modern, premium, futuristic, clean | Brand attributes and design system | 1 | Phase 1 |
| Beautiful, smooth, customizable UI | GAP Shell + Qt/QML + tokens | 2–3 | Planned |
| Customizable accent colors | Six accent presets with dark/light variants | 1 tokens; 2 UI | Phase 1 / Planned |
| Default dark and light themes | Token themes defined | 1 tokens; 2 UI | Phase 1 / Planned |
| Original logo | “Threshold” mark and icon | 1 | Phase 1 |
| Custom boot animation | “First Light” Plymouth + shell splash | 2 | Planned; concept only |

---

## 2. Desktop environment

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| Desktop icons | GAP Shell desktop layer | 2 | Planned |
| Custom wallpapers | “Threshold” wallpaper family | 1 sample; 2 UI | Phase 1 / Planned |
| Interactive taskbar | GAP top panel + window list | 2 | Planned |
| macOS-style dock | Original GAP dock | 2 | Planned |
| Windows-style Start Menu | Searchable GAP launcher | 2 | Planned |
| Application launcher | Start menu + universal search | 2–3 | Planned |
| Desktop widgets | QML widgets with real data | 3 | Planned |
| Multiple virtual desktops | KWin workspaces + overview | 2 | Planned |
| Drag-and-drop | Shell, file manager, apps | 2–4 | Planned |
| Right-click context menus | Shell and app framework | 2 | Planned |
| Resizable windows | KWin | 2 | Gate |
| Minimize/maximize/close | KWin + KDecoration | 2 | Planned |
| Window snapping | KWin snap + GAP presets | 2 | Planned |
| Split-screen multitasking | KWin tiling/snap layouts | 2 | Planned |
| Smooth animations | KWin effects + QML motion tokens | 2 | Planned |
| Notification center | `gap-notifyd` + shell | 3 | Planned |
| Quick settings panel | Shell + real backends | 2–3 | Planned |
| System clock and calendar | Shell clock + GAP Calendar | 2–5 | Planned |

---

## 3. File management

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| Create folders | GAP File Manager + KIO | 4 | Planned |
| Delete files | Trash / permanent delete | 4 | Planned |
| Rename files | GAP File Manager | 4 | Planned |
| Copy and paste | KIO jobs | 4 | Planned |
| Move files | KIO jobs | 4 | Planned |
| Drag and drop | File manager + desktop | 4 | Planned |
| Search files | `gap-searchd` + file manager | 3–4 | Planned |
| File previews | Thumbnailers + real decoders | 4 | Planned |
| Multiple tabs | GAP File Manager | 4 | Planned |
| File properties | Metadata, permissions, size | 4 | Planned |
| Storage management | UDisks2, Btrfs, SMART | 4 | Planned |
| Downloads folder | XDG user dirs | 4 | Planned |
| Documents folder | XDG user dirs | 4 | Planned |
| Pictures folder | XDG user dirs | 4 | Planned |
| Videos folder | XDG user dirs | 4 | Planned |
| Music folder | XDG user dirs | 4 | Planned |
| Recycle Bin / Trash | freedesktop trash spec | 4 | Planned |
| Common file formats | Real libraries/decoders, not extensions | 4–5 | Planned |

---

## 4. Applications

All applications are GAP-native unless explicitly noted. Engine disclosures apply to Browser and Terminal.

| # | Application | Approach | Phase | Status |
| --- | --- | --- | --- | --- |
| 1 | GAP Browser | QtWebEngine + GAP UI | 5 | Planned |
| 2 | GAP File Manager | Qt/QML + KIO | 4–5 | Planned |
| 3 | GAP Settings | QML + D-Bus backends | 4–5 | Planned |
| 4 | GAP Terminal | PTY + maintained terminal engine + `gap` CLI | 5 | Planned |
| 5 | GAP Text Editor | Qt/QML, syntax highlighting | 5 | Planned |
| 6 | GAP Calculator | Native expression engine | 5 | Planned |
| 7 | GAP Calendar | CalDAV/local calendar | 5 | Planned |
| 8 | GAP Clock | Alarms, timers, world clock | 5 | Planned |
| 9 | GAP Photos | Image decoder + library | 5 | Planned |
| 10 | GAP Music | PipeWire/GStreamer playback | 5 | Planned |
| 11 | GAP Video Player | GStreamer + hardware decode | 5 | Planned |
| 12 | GAP Store | APT + Flatpak catalog | 6 | Planned |
| 13 | GAP Task Manager | `/proc`, cgroups, systemd | 3–5 | Planned |
| 14 | GAP System Monitor | CPU/GPU/memory/disk/network | 3–5 | Planned |
| 15 | GAP Notes | Local Markdown/SQLite | 5 | Planned |
| 16 | GAP Screen Recorder | PipeWire + GStreamer | 5 | Planned |
| 17 | GAP Screenshot | Portal/KWin screenshot API | 5 | Planned |
| 18 | GAP Archive Manager | libarchive | 5 | Planned |
| 19 | GAP Network Manager | NetworkManager D-Bus | 4–5 | Planned |
| 20 | GAP Control Center | Shell + settings backend | 3–5 | Planned |

---

## 5. Settings

| Category | Real backend | Phase | Status |
| --- | --- | --- | --- |
| Personalization | `gap-settingsd`, theme assets | 3–5 | Planned |
| Display | KWin output configuration | 4 | Planned |
| Sound | PipeWire / WirePlumber | 4 | Planned |
| Bluetooth | BlueZ | 4 | Planned |
| Wi-Fi | NetworkManager | 4 | Planned |
| Network | NetworkManager | 4 | Planned |
| Storage | UDisks2, Btrfs, SMART | 4 | Planned |
| Power and Battery | UPower, logind | 4 | Planned |
| Accounts | PAM, logind, `gap-accountsd` | 7 | Planned |
| Privacy | Portal permission store | 7 | Planned |
| Security | nftables, AppArmor, LUKS2, Secure Boot | 7 | Planned |
| Accessibility | Qt accessibility, Orca, settings | 5–7 | Planned |
| Keyboard | libinput, XKB, KWin | 4 | Planned |
| Mouse and Touchpad | libinput, KWin | 4 | Planned |
| Applications | Desktop entries, Flatpak, APT | 4–6 | Planned |
| Default Applications | XDG MIME associations | 4 | Planned |
| Updates | `gap-updated` | 6–8 | Planned |
| Developer Options | Real toggles only | 3–7 | Planned |
| System Information | `/proc`, `/sys`, DMI, systemd | 3–4 | Planned |

---

## 6. GAP Store and developer platform

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| Discover applications | Curated catalog | 6 | Planned |
| Search applications | Local + remote catalog | 6 | Planned |
| Install applications | Flatpak + APT | 6 | Planned |
| Uninstall applications | Flatpak + APT | 6 | Planned |
| Update applications | Flatpak + APT | 6 | Planned |
| Descriptions | AppStream metadata | 6 | Planned |
| Screenshots | AppStream media | 6 | Planned |
| Manage installed apps | Installed view + permissions | 6 | Planned |
| Third-party publishing | Flatpak manifest + signing + review | 6 | Planned |
| Developer CLI | `gap dev` commands | 6 | Planned |
| Ratings/reviews | Deferred; no fake data | 6+ | Planned |

---

## 7. Terminal

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| Command execution | Real PTY + shell | 5 | Planned |
| Directory navigation | Shell built-ins + `gap` helpers | 5 | Planned |
| File operations | Coreutils + GAP CLI | 5 | Planned |
| System information | `gap sysinfo` + real sources | 5 | Planned |
| Process management | `gap ps`, systemd integration | 5 | Planned |
| Package management | APT/Flatpak wrappers with auth | 5–6 | Planned |
| Developer tools | Git, compilers, containers later | 5+ | Planned |
| Shell scripting | bash/zsh compatible | 5 | Planned |
| Command history | Real shell history + search | 5 | Planned |
| Linux command compatibility | Native Linux userland | 5 | Planned |
| Linux environment | Flatpak/Linux app compatibility | 5–6 | Planned |

---

## 8. Multi-user system

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| Multiple user accounts | Linux accounts + `gap-accountsd` | 7 | Planned |
| Administrator accounts | Polkit admin + sudo group | 7 | Planned |
| Standard accounts | Normal Unix accounts | 7 | Planned |
| Guest accounts | Ephemeral account with temp home | 7 | Planned |
| User profiles | Avatar, name, settings | 7 | Planned |
| Password protection | PAM + quality policy | 7 | Planned |
| Login screen | greetd + GAP greeter | 7 | Planned |
| Lock screen | Session-lock client | 7 | Planned |
| User switching | systemd-logind | 7 | Planned |
| Permissions | Unix + Polkit + portals | 7 | Planned |

---

## 9. Security

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| User permissions | DAC, Polkit, groups | 7 | Planned |
| Application sandboxing | Flatpak/bubblewrap; AppArmor for native | 7 | Planned |
| Firewall integration | nftables/firewalld + UI | 7 | Planned |
| Secure Boot support | Signed shim/UKI, MOK | 8 | Gate |
| Disk encryption support | LUKS2, optional TPM2 | 8 | Gate |
| System updates | Signed APT/Flatpak | 6–8 | Planned |
| App permission management | Portal permission store + UI | 7 | Planned |
| Secure login | PAM, rate limiting, lockout | 7 | Planned |
| Security notifications | Real events only | 7 | Planned |
| Honest security claims | ADR-0006 and release checklist | 1+ | Enforced |

---

## 10. Hardware support

| Hardware | Foundation | Phase | Status |
| --- | --- | --- | --- |
| Desktop computers | Linux + firmware | 2–9 | Planned |
| Laptops | Linux + power/thermal | 2–9 | Planned |
| Keyboards | libinput/KWin | 4 | Planned |
| Mice | libinput/KWin | 4 | Planned |
| Touchscreens | libinput/KWin | 4 | Planned |
| USB devices | kernel/udev/UDisks2 | 4 | Planned |
| Wi-Fi | kernel/NetworkManager | 4 | Planned |
| Bluetooth | BlueZ | 4 | Planned |
| Speakers | ALSA/PipeWire | 4 | Planned |
| Microphones | ALSA/PipeWire + permissions | 4–7 | Planned |
| Cameras | V4L2/PipeWire portal | 4–7 | Planned |
| Printers | CUPS | 4 | Planned |
| Graphics cards | Mesa/Vulkan/vendor drivers | 2–9 | Planned |
| Storage devices | block/UDisks2/Btrfs | 4 | Planned |
| HAL/driver architecture | Linux + udev + GAP Device Service | 1 architecture; 3–4 code | Phase 1 / Planned |

---

## 11. OS architecture

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| Modular architecture | Layered architecture + D-Bus services | 1 | Phase 1 |
| GAP Kernel | Downstream Linux LTS package | 2 | Planned |
| GAP Core | System services platform | 3 | Planned |
| Hardware abstraction | Linux + udev + `gap-deviced` | 3–4 | Planned |
| Process manager | systemd/cgroups + Task Manager | 3–5 | Planned |
| Memory manager | Linux MM + zram + monitor | 3–5 | Planned |
| File system | Btrfs/ext4 + file manager | 4 | Planned |
| Driver manager | kernel modules, firmware, udev | 2–4 | Planned |
| Networking stack | Linux + NetworkManager | 4 | Planned |
| Security manager | Polkit/AppArmor/Flatpak/nftables | 7 | Planned |
| Window manager | KWin + `gap-wm-bridge` | 2 | Gate |
| Desktop environment | GAP Shell | 2–3 | Planned |
| App framework | Qt/QML + GAP UI | 2–5 | Planned |
| Package manager | APT/Flatpak + Store | 6 | Planned |
| Kernel decision explained | ADR-0001 and architecture | 1 | Phase 1 |

---

## 12. Windows/macOS/Linux feature synthesis

| Influence | GAP expression | Phase | Status |
| --- | --- | --- | --- |
| Windows Start Menu | Searchable GAP launcher | 2 | Planned |
| Windows taskbar | GAP top panel/dock hybrid | 2 | Planned |
| Windows Explorer-style files | GAP File Manager | 4 | Planned |
| Windows snapping | GAP snap layouts | 2 | Planned |
| Broad compatibility | Linux + Flatpak + browser | 4–9 | Planned |
| macOS animations | KWin effects + motion system | 2 | Planned |
| macOS Dock | Original GAP dock | 2 | Planned |
| Spotlight search | GAP universal search | 2–3 | Planned |
| macOS consistency | GAP UI library | 2–5 | Planned |
| macOS virtual desktops | KWin workspaces | 2 | Planned |
| Linux philosophy | Open standards, source availability | 1+ | Enforced |
| Linux terminal | GAP Terminal + `gap` CLI | 5 | Planned |
| Linux package management | APT/Flatpak | 6 | Planned |
| Linux customization | Themes, accents, layouts | 2–5 | Planned |
| Linux dev tools | Native toolchain/containers | 5+ | Planned |
| Linux app compatibility | Flatpak/Linux binaries | 5–6 | Planned |
| Original GAP experience | Brand + shell + apps | 1–5 | In progress |

---

## 13. Updates

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| Check for updates | `gap-updated` + signed metadata | 6 | Planned |
| Download updates | APT/Flatpak | 6 | Planned |
| Install updates | Privileged helper + snapshots | 6–8 | Planned |
| Update history | SQLite history | 6 | Planned |
| Restart scheduling | systemd timers + UI | 6 | Planned |
| Rollback | Btrfs snapshots + previous boot entry | 6–8 | Planned |
| Recovery planning | Live recovery + snapshot boot | 8 | Planned |
| Update channels | Stable / Insider / Security | 6 | Planned |
| Signed updates | APT/Flatpak signatures | 7–8 | Gate |

---

## 14. Performance

| Goal | Approach | Phase | Status |
| --- | --- | --- | --- |
| Lightweight | Minimal default services, Flatpak runtimes | 2–9 | Planned |
| Fast | Native Qt apps, GPU compositing | 2–9 | Planned |
| Responsive | Frame budgets, async I/O | 2–9 | Planned |
| Stable | Staged updates, snapshots, testing | 6–9 | Planned |
| Memory efficient | zram, no Electron default, audit idle services | 3–9 | Planned |
| Battery efficient | Power profiles, idle budgets, suspend | 4–9 | Planned |
| Easy to use | Coherent UX, onboarding, search | 2–9 | Planned |
| No unnecessary background processes | Service lifecycle + idle review | 3+ | Enforced |

---

## 15. Final installable OS

| Requirement | GAP approach | Phase | Status |
| --- | --- | --- | --- |
| Own identity | Brand, shell, apps, release identity | 1–5 | Phase 1 started |
| Own desktop environment | GAP Shell | 2–3 | Planned |
| Own applications | GAP Apps | 5 | Planned |
| Own settings | GAP Settings | 4–5 | Planned |
| Kernel foundation | Linux LTS (disclosed) | 2 | Planned |
| Drivers | Linux + firmware + upstream | 2–9 | Planned |
| Installer | Calamares, then optional GAP installer | 8 | Planned |
| Update system | APT/Flatpak + snapshots | 6–8 | Planned |
| Bootable ISO | live-build + Calamares | 8 | Planned |
| Real hardware install | UEFI test matrix | 8–9 | Gate |
| Release | Signed artifacts, docs, known issues | 9 | Planned |
