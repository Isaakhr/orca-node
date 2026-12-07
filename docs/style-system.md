# ORCA NODE Style System — Monolith × ONI, synthesized

Our own house style, distilled from frame-by-frame studies of Dan
Neuenhaus's `MONOLITH` (`DfZ_P5soFaR`) and `ONI` (`DghncYHRDaJ`) reels —
see [`art-style.md`](art-style.md) for the ONI beat sheet. Everything below
is original recreation guidance: no frames, logos, or audio from the
references are used.

**One-line definition:** *Mechanical mission-control brutalism —
Monolith structure, ONI atmosphere, ORCA semantics.*

---

## 1. What we take from each parent

| Source | Keep (ours) | Leave behind |
|---|---|---|
| **MONOLITH** | Signal-orange accent; split black/orange login; stacked menu bars with orange selection; manifest-table density; yard counters + gated maps; slab progress; white chip buttons; wordmark-with-tracking-converge reveals | Full-bleed orange flood screens (reserved for breach sting); Blender 3D pans |
| **ONI** | Pixel emblems (drift + color flip, bottom-up assembly); dot-matrix resolves; barcode-stripe wipes; module slots that draw→fill→lock; horizon glow; hold-and-refresh microtext; fingerprint resolve; CTA slab + end glitch | Pure-red boot (becomes our alert variant); surveillance-horror tone in default UI |

The mix is not “half orange, half red.” **Monolith owns layout and primary
action. ONI owns boot atmosphere, alerts, and micro-detail.**

## 2. Palette & state semantics

| Token | Hex | Meaning |
|---|---|---|
| `--void` | `#07090a` | Ground everywhere |
| `--signal` | `#ff6a00` | Primary: selection, SEND, active focus |
| `--alert` | `#ff2f2f` | Boot variant, errors, SYS BREACH |
| `--aligned` | `#b8ff00` | Radar alignment, ONLINE/live, locked |
| `--hot` | `#fff6f2` | Flash state only (first frames, leading edges) |
| `--hairline` | `#232b30` | Panel rules, outlines |
| `--ink` | `#e8ece7` | Neutral data text |
| `--dim` | `#8a938e` | Micro-labels, secondary data |

State rules:

- **Orange** = “you can act here / this is selected.”
- **Red** = “system is starting, broken, or breached.” Never decorative in the dashboard.
- **Lime** = “aligned, live, locked, connected.”
- **White** = neutral readings. If everything is white, nothing is urgent.

Atmosphere: a faint horizon glow (deep orange `#2a1206` or deep red
`#2a0a0c`, bottom edge) behind boot screens only. Dashboard stays flat void.

## 3. Typography

| Voice | Face class | Use | Never |
|---|---|---|---|
| Display | Condensed bold sans (Rajdhani 700) | `ORCA-NODE_06`, `ONLINE`, big counters | Body copy |
| Dot-matrix | Pixel/dot grid (canvas or radial-gradient clip) | Hero emblem letters, fingerprint, short words only | Sentences, numbers that matter |
| Micro mono | Monospace, uppercase, letterspaced (Share Tech Mono class) | Labels, tables, logs, ticks | Headlines |

Scale anchors: hero title 32–58 px desktop / 24 px watch; counters 34–44 px;
micro-labels 9–11 px (never below 9 px — watch legibility floor).

## 4. Geometry

- **Hairline panels** (1 px) with **stepped/notched corners** — the notch is
  our signature; no plain rounded rectangles anywhere.
- **Pixel blocks reserved for glyphs/segments**: emblems, progress
  segments, radar cells. Panels themselves are smooth vector lines.
- **Slab bars**: progress/selection fills are solid rectangles with a hot
  leading edge — no pill shapes, no soft gradients on fills.
- **Grid discipline**: 8 px base spacing; dashboard zones = counters-left /
  map-right (yard), full-width menu bars, hairline-separated sections.

## 5. Motion grammar (merged)

Timing tokens:

```css
--t-tick: 90ms;        /* per-letter/per-segment step */
--t-stagger: 85ms;     /* row/element cascade step */
--t-pop: 180ms;        /* pixel elements settle */
--t-slide: 450–650ms;  /* panels, wordmark — cubic-bezier(.65,0,.25,1) */
--t-arrive: 550ms;     /* dashboard entrances — cubic-bezier(.16,1,.3,1) */
--t-hold: ≥600ms;      /* confident holds; never rush a lock */
```

Rules, in priority order:

1. **Draw → fill → lock.** Outlines first, interiors second, detail last.
2. **Sequential assembly.** Things build one unit at a time (bars, letters,
   rows, segments) — cascades read as machinery, fades read as websites.
3. **Mechanical easings for panels, steps for pixels.** Smooth curves move
   rectangles; `steps()` only touches elements made of blocks/dots.
4. **Color-flip is a state change.** White→accent on drift/lock moments;
   never animate hue continuously.
5. **Barcode wipes change scenes.** Vertical stripe sweeps (expand or
   consume) are our cut; hard cuts only for the breach sting.
6. **Bottom-up solidification** for pixel glyphs and fingerprints.
7. **Hold-and-refresh.** Completed screens stay alive via microtext swaps,
   indicator cycles, and slow counters — not entrances on loop.
8. **Confident emptiness.** Most of the frame is void most of the time.
9. **Hits land on locks.** Sound and motion peaks coincide with lock/slam
   frames only (see §7). Nothing decorative flashes faster than 3×/s.

## 6. Signature boot sequence (v1 spec)

| # | Beat | Source DNA | Notes |
|---|---|---|---|
| 1 | Tap gate | ours (autoplay law) | `[ TAP TO INITIALIZE ]`, SFX toggle pulses until unlocked |
| 2 | M-bars pop + glitch settle | MONOLITH | 3 chamfered bars, middle one low |
| 3 | Letters settle in | MONOLITH + ONI | staggered rise; dot-matrix resolve reserved for the big wordmark |
| 4 | Tick spinner under wordmark | MONOLITH | single dash rotating in 8 steps |
| 5 | Dotted pixel trail to corner | ONI | dots march toward the corner brackets |
| 6 | Orange “!” card slam | MONOLITH | shockwave ring on land |
| 7 | Split login assembles | MONOLITH | hazard-stripe wipe frame, fields stagger + type in |
| 8 | Panel slides out (skew) | MONOLITH + ours | slight skewX mid-slide |
| 9 | Radar alignment insert | O.R.C.A | lime card pops, rows lock top→bottom, collapses card→bar→point |
| 10 | Wordmark converge + shrink | MONOLITH | tracking .32em→.14em, blur-trail shrink to header |
| 11 | RETRIEVING segmented bar | MONOLITH | segments pop as they fill; ghost wordmark rises behind |
| 12 | Dashboard cascade | both | panels clip-reveal staggered; counters count up; yard cells build in |

ONI inserts still to land in-panel: emblem diagonal drift behind the M-bars
(beat 2 pre-roll), dot-matrix resolve for the big wordmark (beat 10),
fingerprint-style resolve for the agent avatar slot (dashboard detail).

## 7. Sound map (roles, not files)

Boot audio is **tap-gated** (browsers require a gesture) and fires only on
locks/landings, mapped from the references' envelope peaks:

| Moment | Sound role |
|---|---|
| Bars pop / letters land | short glitch tick |
| Letter cascade | soft ticks (≤ 0.2 vol) |
| Dotted trail | riser swell into the slam |
| “!” card land | sub impact |
| Panel expand / exit | wipe whoosh |
| Typing fields | tiny select ticks |
| Link established | enter blip |
| Alignment rows | tick per lock |
| Wordmark reveal | impact (biggest hit) |
| Retrieving segments | counting ticks, crescendo |
| App reveal | power-up |
| Offline breach | one glitch sting, then silence |

No continuous bed in-app (the references' loud beds stay in the references).
Bring your own legally-obtained SFX and map them to these roles;
`bridge/assets` are intentionally not bundled.

## 8. Component recipes

- **Menu bar (bot)** — dark slab, name + member count left, state + `▸`
  right; selected = full orange flood with dark text; expands to agent rows.
- **Manifest rows** — hairline-separated mono grid:
  `name · kind · state · last message · id`. Selected row gets lime edge.
- **Yard map** — bordered frame, gate labels breaking the border line
  (`NORTH GATE` / `SOUTH GATE`), cells with internal block subdivision,
  hot cell = lime flood + expanding ring (≤2.6 s cycle).
- **Counters** — tiny label over huge tabular number, hairline top rule,
  count-up on load only.
- **Chips** — white slabs with black mono text (`LIVE FEED ▸`); hover = orange.
- **Breach band** — full-width dark-red strip, glowing red marquee
  `⚠ SYS BREACH`, triggered only by real link loss.

## 9. Guardrails

- **Reduced motion:** honor `prefers-reduced-motion` (entrances collapse to
  instant, loops stop).
- **Flash safety:** no element strobes above 3 flashes/second; flicker
  beats are single-step settles, not loops.
- **Watch legibility:** ≥9 px microtext, ≥24 px hero type at 44 mm;
  primary actions reachable in ≤2 taps.
- **Performance:** animate transforms/opacity only; pixel effects via
  gradients/segments, not per-frame canvas when idle.

## 10. Do / Don’t

- ✅ Monolith layout, ONI atmosphere, ORCA labels — always in that order.
- ✅ Let completed screens *hold*. Confidence is the flex.
- ❌ No SaaS gradients, rounded cards, or glassmorphism.
- ❌ No red in the dashboard except boot/error/breach states.
- ❌ No copied frames, logos, fonts, or audio from the references.

---

*Independent, unofficial study. ONI/MONOLITH/O.R.C.A are Dan Neuenhaus's
works; this document is commentary/analysis for an original implementation.*
