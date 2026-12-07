# GAP OS Logo Assets

## Primary files

| File | Background | Use |
| --- | --- | --- |
| `gap-os-mark.svg` | Transparent | Primary mark for dark surfaces |
| `gap-os-icon.svg` | Deep navy tile | Launcher, app icon, store tile |
| `gap-os-logo.svg` | Dark | Horizontal lockup on dark backgrounds |
| `gap-os-logo-light.svg` | Light | Horizontal lockup on light backgrounds |
| `gap-os-mark-mono-light.svg` | Any | One-color white mark |
| `gap-os-mark-mono-dark.svg` | Any | One-color dark mark |

## Concept

The mark is **The Threshold**: an open gradient ring that also reads as a stylized **G**, with a horizontal bar and a four-point spark in the opening.

- Ring = continuity and the operating system.
- Gap = openness and room to become.
- Bar = the GAP “G” and a threshold into the system.
- Spark = the user’s next idea.

## Construction

- 512 × 512 grid.
- Ring center: `(256, 256)`.
- Ring radius: `132`.
- Stroke: `48`.
- Opening: 75° at the upper right.
- Spark centered in the opening.
- Gradient: Aurora (`#5EE7FF` → `#7C6CFF` → `#C084FC`).

## Usage

- Minimum screen size for the bare mark: 24 px.
- Clear space: 25% of the mark width on all sides.
- Use the icon tile for app icons and favicons, not the bare mark.
- Do not close the gap, rotate the mark, or recolor the gradient arbitrarily.
- The wordmark uses Manrope ExtraBold. Production packaging will embed or outline it.

## Preview

The SVG files can be opened directly in a browser or vector editor. Raster exports will be generated during Phase 2 packaging.
