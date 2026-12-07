# GAP OS — Brand System

**Brand:** GAP
**Product:** GAP OS
**System:** GAP Core
**Tagline:** Space to become.
**Default theme:** Dark
**Default accent:** Aurora

---

## 1. Brand idea

A gap is not an absence. It is the space where the next thing can enter.

GAP OS is designed around that idea: a premium system that feels open, calm, and full of possibility. The identity avoids the usual “tech blue” clichés and the literal window/gear/rocket imagery. It uses a **threshold**—an open ring with a spark in the opening—to represent a system that is complete enough to trust, open enough to change.

### Brand attributes
- Precise, not cold.
- Premium, not luxury-bloat.
- Futuristic, not sci-fi.
- Calm, not boring.
- Open, not unfinished.

---

## 2. Logo

### 2.1 The mark: “The Threshold”

The GAP OS mark is a thick gradient ring opened at the upper right, with a horizontal bar turning the ring into a stylized **G**. A four-point spark sits in the opening.

- **Ring:** continuity, the operating system.
- **Gap:** openness, extensibility, room to become.
- **Horizontal bar:** the GAP “G” and a threshold into the system.
- **Spark:** the user’s next idea.

The mark is original geometry. It is not a recolored Apple, Windows, Linux, or KDE logo.

### 2.2 Files

| Asset | Use |
| --- | --- |
| `brand/logo/gap-os-mark.svg` | Transparent primary mark |
| `brand/logo/gap-os-icon.svg` | App icon / launcher tile |
| `brand/logo/gap-os-logo.svg` | Dark-background horizontal lockup |
| `brand/logo/gap-os-logo-light.svg` | Light-background horizontal lockup |
| `brand/logo/gap-os-mark-mono-light.svg` | Single-color mark for dark surfaces |
| `brand/logo/gap-os-mark-mono-dark.svg` | Single-color mark for light surfaces |

### 2.3 Construction

- The mark is drawn on a 512 × 512 grid.
- Ring center: `(256, 256)`.
- Ring radius: `132`.
- Stroke width: `48`.
- Opening: approximately 75°, upper right.
- The horizontal bar aligns to the ring’s horizontal center line.
- The spark is centered in the opening.
- Do not stretch, rotate, outline, add bevels, or place the mark on a busy image without a scrim.

### 2.4 Clear space

Minimum clear space around the mark: **25% of the mark’s width** on all sides.

### 2.5 Minimum sizes

| Medium | Minimum size |
| --- | --- |
| Screen | 24 px |
| Print | 8 mm |
| Favicon/app badge | Use the icon tile, not the bare mark |

At very small sizes, the spark may disappear visually. That is acceptable; the G remains readable.

### 2.6 Don’ts

- Do not recolor the gradient arbitrarily.
- Do not remove the gap to make a closed ring.
- Do not place the mark inside another circle or rounded square without the official icon treatment.
- Do not use the wordmark as a substitute for the mark in app icons.
- Do not use the mark to imply endorsement by another company.

---

## 3. Color system

GAP OS uses a dark-first palette with a light theme that is designed separately, not inverted mechanically.

### 3.1 Core dark palette

| Token | Hex | Use |
| --- | --- | --- |
| `canvas` | `#05070D` | Deep background |
| `base` | `#090E18` | Window background |
| `surface` | `#101827` | Panels, cards |
| `surfaceRaised` | `#162033` | Hover, elevated cards |
| `border` | `rgba(255,255,255,0.10)` | Subtle separation |
| `textPrimary` | `#F4F7FB` | Primary text |
| `textSecondary` | `#A7B4C8` | Secondary text |
| `textMuted` | `#6F7F97` | Disabled/metadata |
| `danger` | `#FF6B81` | Destructive actions |
| `warning` | `#FFB454` | Warnings |
| `success` | `#4ADE80` | Success |
| `info` | `#5EE7FF` | Informational highlights |

### 3.2 Core light palette

| Token | Hex | Use |
| --- | --- | --- |
| `canvas` | `#F4F7FB` | Background |
| `base` | `#FFFFFF` | Window background |
| `surface` | `#FFFFFF` | Panels, cards |
| `surfaceRaised` | `#EEF3FA` | Hover, elevated cards |
| `border` | `rgba(11,18,32,0.10)` | Subtle separation |
| `textPrimary` | `#0B1220` | Primary text |
| `textSecondary` | `#4B5B73` | Secondary text |
| `textMuted` | `#7A899F` | Disabled/metadata |

### 3.3 Accent presets

The accent is user-selectable. Each preset has dark and light variants so contrast remains accessible.

| Preset | Dark | Light | Character |
| --- | --- | --- | --- |
| **Aurora** (default) | `#5EE7FF` | `#007AFF` | Clear, electric cyan |
| **Nebula** | `#A78BFA` | `#6D28D9` | Violet, creative |
| **Ember** | `#FF9F5A` | `#C2410C` | Warm, energetic |
| **Nova** | `#FF7AB6` | `#BE185D` | Expressive pink |
| **Orchard** | `#7BE495` | `#15803D` | Natural green |
| **Graphite** | `#B8C4D9` | `#334155` | Neutral, focused |

Accent contrast rule: text on an accent fill uses the preset’s `on-accent` color, not pure white by default.

### 3.4 Accent usage

- Use the accent for focus rings, active navigation, primary actions, progress, and selection.
- Do not paint every surface with the accent.
- Destructive actions use `danger`, never the accent.
- The accent must not be the only way to communicate state; pair with icon/text/shape.

---

## 4. Typography

### 4.1 Families

| Role | Family | Fallback |
| --- | --- | --- |
| Display / UI | **Manrope** | Inter, Segoe UI Variable, system-ui |
| Code / Terminal | **JetBrains Mono** | Cascadia Code, Consolas, monospace |

Both are open-source (SIL Open Font License). They will be bundled with the shell and apps in Phase 2. The SVGs currently use a font stack; production packaging will outline the wordmark or embed the licensed font.

### 4.2 Type scale

| Token | Size / line height | Use |
| --- | --- | --- |
| `display` | 48 / 56 | Product moments |
| `h1` | 32 / 40 | Page titles |
| `h2` | 24 / 32 | Section titles |
| `h3` | 20 / 28 | Card titles |
| `body` | 15 / 22 | Default UI |
| `bodyStrong` | 15 / 22, 650 | Emphasis |
| `small` | 13 / 18 | Metadata |
| `caption` | 11 / 16 | Labels, timestamps |
| `mono` | 13 / 20 | Terminal, code |

### 4.3 Rules

- Sentence case for labels and buttons.
- Avoid all-caps except short system labels (for example, `GAP CORE` in the lockup).
- Maximum line length for reading: 72 characters.
- Use tabular numerals for clocks, tables, and system monitors.
- Do not use more than three weights on one surface.

---

## 5. Layout and shape

### 5.1 Spacing

Base unit: **4 px**.

`4, 8, 12, 16, 20, 24, 32, 40, 48, 64, 80, 96`

### 5.2 Radii

| Token | Value | Use |
| --- | --- | --- |
| `xs` | 6 | Small controls |
| `sm` | 10 | Inputs, buttons |
| `md` | 14 | Cards |
| `lg` | 20 | Panels |
| `xl` | 28 | Windows, dialogs |
| `full` | 999 | Pills, avatars |

### 5.3 Elevation

GAP OS uses **light and blur**, not heavy drop shadows.

| Level | Treatment |
| --- | --- |
| 0 | Flat surface |
| 1 | 1 px border + soft shadow |
| 2 | 24 px blur + 8% black shadow |
| 3 | 40 px blur + 16% black shadow |
| Overlay | Backdrop blur + translucent surface |

### 5.4 Blur

- Panel: 24 px.
- Overlay/quick settings: 40 px.
- Avoid blur on low-power devices; use opaque fallback.
- Never put body text directly over a moving video without a scrim.

---

## 6. Motion

Motion communicates hierarchy and causality.

| Token | Duration | Use |
| --- | --- | --- |
| `instant` | 80 ms | Press, toggle |
| `fast` | 120 ms | Hover, focus |
| `base` | 200 ms | Menus, tooltips |
| `slow` | 320 ms | Windows, panels |
| `expressive` | 500 ms | Boot, workspace overview |

Easing:

- **Standard:** `cubic-bezier(0.2, 0.8, 0.2, 1)`
- **Enter:** `cubic-bezier(0.16, 1, 0.3, 1)`
- **Exit:** `cubic-bezier(0.4, 0, 1, 1)`
- **Spring (direct manipulation):** critically damped, no visible overshoot for window bounds.

Rules:

- Respect reduced motion.
- Do not animate focus or text in a way that delays input.
- Window resizing must follow the pointer without lag.
- No infinite decorative animations in the shell.

---

## 7. Iconography

- 1.75 px stroke at 24 px.
- Rounded caps and joins.
- Geometric, with a small optical correction for circles.
- Filled variants only for active/selected states.
- Icons are never the only label for destructive or ambiguous actions.
- GAP app icons use the icon tile with a custom glyph, not the GAP mark repeated.

---

## 8. Wallpapers

The launch wallpaper family is called **Threshold**.

- Deep gradient fields with a single soft light source.
- Subtle concentric arcs derived from the logo.
- Fine grain/noise at low opacity.
- No stock photography, no brand logos, no text.
- Light and dark variants.
- Provide 16:9, 16:10, 21:9, and portrait crops later.

`brand/wallpapers/gap-threshold-dark.svg` is the first sample.

---

## 9. Boot animation — “First Light”

Status: **concept only; not implemented.**

Sequence:

1. Black screen.
2. A single point of light appears at the center.
3. The ring draws clockwise, leaving the GAP opening.
4. The spark appears in the opening.
5. The wordmark resolves.
6. The desktop fades in.

Technical plan:

- Plymouth theme for early boot.
- Shell-side splash for session startup.
- GPU-friendly SVG/vector or pre-rendered frames.
- Total duration target: 2.5–3.5 seconds on supported hardware.
- Reduced-motion and recovery modes skip the animation.

Do not claim this animation exists until it is implemented and tested.

---

## 10. Voice and copy

### Voice
- Clear, direct, calm.
- Human, not robotic.
- Confident, never boastful.
- Explains limitations without apologizing excessively.

### Examples

| Context | Copy |
| --- | --- |
| Empty trash | “Trash is empty.” |
| No updates | “You’re up to date.” |
| Unsupported control | “This device does not support brightness control.” |
| Permission prompt | “GAP Photos wants to access your Pictures folder.” |
| Update failure | “The update could not be installed. Your previous system snapshot is still available.” |
| Security limitation | “Native apps are not sandboxed by default. Third-party apps from GAP Store run in a Flatpak sandbox.” |

Avoid: “Oops!”, “Awesome!”, “Military-grade”, “100% secure”, “Just works” unless tested.

---

## 11. Accessibility

- Minimum contrast: WCAG 2.2 AA.
- Focus is always visible.
- Full keyboard navigation.
- Screen-reader labels for all controls.
- Reduced motion and reduced transparency settings.
- Text scaling up to 200% without layout breakage.
- Color is never the sole state indicator.
- Touch targets at least 44 × 44 px on touch devices.

---

## 12. Asset verification

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verify-phase1.ps1
```

The script validates that the logo SVGs are well-formed, the design tokens parse, and the required brand files exist.
