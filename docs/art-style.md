# Art Style — Frame-by-Frame: ONI "SYS_INITIALISING"

Source: Dan Neuenhaus, `ONI ONYX NEURAL INTELLIGENCE — :// SYS_INITIALISING
BUILD 1.0.0` (Part 1 of 2), Instagram reel `DghncYHRDaJ`, analyzed from the
creator-posted local file: 1276×718, 24 fps, 430 frames, 17.9 s.
Method: scene detection (no hard cuts above threshold — the piece is one
continuous take) + contact sheets at 2 fps (full) and 4 fps (0–6 s, 6–12 s,
12–18 s), read frame by frame. Timestamps below are source seconds.

> This document describes an art style for original recreation. No frames,
> logos, or audio from the source are redistributed here. All implementation
> notes refer to CSS/SVG/JS techniques in ORCA NODE.

---

## Beat sheet (source timestamps)

| t (s) | Beat | What happens on screen |
|---|---|---|
| 0.00 | Emblem appears | Small white pixel glyph (symmetrical diamond emblem built from square blocks) sits upper-left-of-center on near-black with a deep-red horizon glow along the bottom edge. |
| 0.25–0.50 | Color flip | Glyph turns signal red. Stillness otherwise — the frame is mostly empty. |
| 0.50–1.50 | Diagonal drift | The emblem *travels* down-right across the frame in small stepped increments (no scale change, no rotation). White↔red flips punctuate the path. |
| 1.75–2.25 | Exit + dot-matrix type | Emblem crosses the bottom edge; a dot-grid field resolves into the letters **ONI** (large, right of center) dot by dot. |
| 2.50–3.25 | Barcode wipe | Vertical red stripes sweep across the frame — the scene's transition material. Everything after this is built from bars of this kind. |
| 3.25–4.25 | Empty slots | Three tall module slots fade in (hairline outlines, notched top corners, diagonal ghost lines inside). Center slot carries faint microtext: *NO DATA MODULES INSTALLED*. Vertical `NO MODULE` labels on slot edges. |
| 4.25–5.00 | Module draws | Center slot's outline draws itself (top edge, then sides). A solid red base bar ignites at its foot. |
| 5.00–5.75 | Circuitry rises | Dense vertical circuit traces grow upward inside the slot from the base bar, filling it like a rising card. |
| 5.75–6.00 | INSERT card complete | Full card: circuitry field + vertical `INSERT` label on its right edge + connector base. |
| 6.00–6.50 | Consumed | Card holds ~0.5 s, then collapses into thin vertical stripes (the barcode wipe in reverse). |
| 6.75–8.50 | Progress slab | A lone horizontal bar grows left→right in the center void (dark track, red fill with a hot leading edge). Top hairline rules draw in above it near the end. |
| 8.50–9.00 | Frame draws | Full-width top rule completes; left and right panel outlines draw (edges first, empty interiors). |
| 9.00–10.00 | Text types in | Tiny mono lines type into the left panel (multi-line log block) and the right column; bottom edge of the left panel lights red. |
| 9.25–11.75 | Emblem assembles | Scattered pixel fragments drift together at center and **fill bottom-up**: lower half solidifies first (bright red), upper half stays outline longest, then completes. A 2×2→3×3 indicator grid in the right column fills in sync. |
| 12.00–13.25 | Hold (alive) | Completed dashboard holds. Microtext lines *swap* every ~0.5 s; indicator squares cycle patterns; emblem solid. Stable, not static. |
| 13.50 | Stripe wipe | Vertical red bars sweep in from the left — scene transition. |
| 13.75–15.75 | Panel draws | A large dark panel builds: left red spine bar ignites, rectangle outline expands rightward (top edge, right edge with stepped notches). |
| 15.75–17.00 | Fingerprint resolves | A fingerprint glyph forms from dot grid at center, solidifying pixel-row by pixel-row **bottom-up** until complete. |
| 17.00–17.50 | CTA slab | A solid red bar materializes center-panel, then the label types in: `> INITIATE NEURAL LINK`. |
| 17.75 | End glitch | Final frame: the CTA bar pixel-glitches at its right edge (Part 1 cliffhanger into Part 2). |

## Visual system

### Palette

| Token | Value (observed) | Role |
|---|---|---|
| Void | `#0a0506` | Ground everywhere |
| Horizon glow | deep red radial, peaks ~`#471016` at bottom edge | Atmosphere; the only “background art” |
| Signal red | `#ff2f2f` | Primary fills, progress, glyphs |
| Deep red | `#8f1d1d`–`#b8232a` | Secondary fills, text on red |
| Hairline red | `rgba(255,70,60,.45)` | Panel outlines, rules |
| Hot white | `#fff6f2` | Glyph flash state, brightest pixels only |
| Microtext | pale red-white, low alpha | Labels, log lines (never above ~60% opacity) |

Rule: **red is the only hue.** White is a flash state, not a colorway.

### Typography

- **Dot-matrix display** for hero glyphs/letters (ONI wordmark, fingerprint):
  characters built from a square dot grid, resolving dot-by-dot.
- **Micro mono** for everything else: uppercase, letterspaced, 8–12 px
  equivalent, often rotated 90° on panel edges (`INSERT`, `NO MODULE`).
- Data text is tabular and dim; hierarchy comes from size + opacity, never weight games.

### Geometry

- 1 px hairline rectangles with **stepped/notched corners** (module slots have a tabbed top-right corner).
- Pixel glyphs assembled from square blocks on a strict grid (4-fold symmetric emblem).
- Solid slab bars for progress (no rounded caps, no gradients except the leading hot edge).
- Vertical barcode stripes as the universal transition material.
- Diagonal ghost lines inside empty slots (“nothing here yet”).

### Motion grammar (the transferable part)

1. **Drift, don’t pop** — hero elements travel on stepped diagonal paths.
2. **Dot-resolve** — big letterforms/glyphs materialize dot-by-dot, then solidify.
3. **Draw → fill → lock** — outlines draw first, interiors fill second, detail last. Never fade a whole finished thing in.
4. **Barcode wipes** — scene changes are vertical stripe sweeps, both directions (expand and consume).
5. **Bottom-up solidification** — pixel glyphs/fingerprints fill from the baseline upward.
6. **Hold-and-refresh** — completed screens stay alive via microtext swaps and indicator cycles, not via flashing entrances.
7. **Single-take continuity** — no hard cuts; every transition is a wipe, draw, or collapse. (Scene detection found zero hard cuts in 430 frames.)
8. **Confident emptiness** — most of the frame is black void most of the time. Restraint reads as expensive.

### Sound design notes (visual sync points)

The master track is a loud, continuous bed with hits — ORCA NODE's pack
maps to the visual beats: soft ticks per assembly step, a riser into the
stripe wipe, a sub impact on the CTA slab, glitchy bit on the end frame.
(Per-beat loudness was measured on the companion MONOLITH/O.R.C.A
references; ONI-specific envelope analysis is a TODO in the roadmap.)

## Component recipes (for implementers)

- **Pixel emblem** — SVG `<rect>` grid; animate by toggling block opacity in
  assembly order (fragments → outline → bottom-up fill).
- **Dot-matrix wordmark** — CSS `radial-gradient` dot grid clipped to text,
  or tiny canvas; fade the dot layer in, then crossfade to solid type.
- **Module slot** — hairline rect with clipped notch corner
  (`clip-path: polygon(...)`), ghost diagonal via `linear-gradient` overlay.
- **INSERT card** — circuit traces via repeating-linear-gradients; base bar
  ignites first, traces rise (`background-position` animation).
- **Progress slab** — solid fill width animation with bright leading edge
  (`box-shadow` on the fill’s right end).
- **Dashboard frame** — 1 px outlines drawn with `stroke-dashoffset` (SVG)
  or scaleX/scaleY edge bars; content types in *after* edges complete.
- **Fingerprint** — dot-grid SVG paths revealed by mask/opacity rows,
  bottom-up via staggered opacity delays per row.
- **CTA slab** — blank bar first, label types second, glitch displacement
  on the final frames only.

## Do / Don’t

- ✅ Empty black space is a feature. Let beats breathe.
- ✅ One accent hue per state (red = boot/alert in ONI mode).
- ✅ Sequential, mechanical builds; everything locks into place.
- ❌ No drop shadows beyond a tight red glow on glyphs.
- ❌ No rounded corners, no gradients on fills (except horizon glow).
- ❌ No camera zooms that imply physical 3D space.
- ❌ Don’t copy frames/assets — recreate the *grammar*, ship original art.

## ORCA NODE themes

| Mode | Accent | Bern | Use |
|---|---|---|---|
| MONOLITH | `#ff6a00` orange | login, selection, primary actions | Default |
| ONI | `#ff2f2f` red | boot variant, errors, SYS BREACH | Alerts |
| Alignment | `#b8ff00` lime | radar alignment, LIVE states | Ok/connected |

> Synthesis into our own house style: [`style-system.md`](style-system.md).

*Independent, unofficial study. ONI/MONOLITH/O.R.C.A are Dan Neuenhaus's
works; this document is commentary/analysis for an original implementation.*
