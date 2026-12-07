# ORCA NODE

> A Monolith / ONI-inspired second-screen command deck for your
> [Orca](https://github.com/stablyai/orca) agents — on your iPhone, your
> Apple Watch, and your desk, without walking back to the keyboard.

**Status:** early personal project, in active development. This repo is the
public home for the project; the working build is developed privately and
cleaned ports land here incrementally. **Goal: free for anyone running Orca
to use for personal projects, long term.**

Visual reference (inspiration only, nothing copied into this repo):
Dan Neuenhaus — [`ONI`](https://www.instagram.com/reel/DghncYHRDaJ/) ·
[`MONOLITH`](https://www.instagram.com/reel/DfZ_P5soFaR/) ·
[`O.R.C.A`](https://www.instagram.com/reel/DcyYSeOgmGs/).

![status](https://img.shields.io/badge/status-WIP-orange) ![platform](https://img.shields.io/badge/platform-iPhone%20%7C%20Watch%20%7C%20PC-lightgrey) ![license](https://img.shields.io/badge/license-MIT-green)

---

## What it is

ORCA NODE turns your phone/watch into a small mission-control for the
agents running in Orca on your PC:

- **Glance** — which bots/agents are working, done, or blocked (grouped by
  bot: Combate de Missiles, horamuerta, OrbitLab, Roblox VID, …).
- **Delegate** — send instructions, pause/resume, retry, approve/deny —
  from the couch, from your wrist, by dictation.
- **Catch up** — inbox feed of what finished, failed, or needs your input.

It does *not* replace watchOS or the Orca app. It's a companion panel:
a tiny bridge on your PC talks to the Orca CLI, and your devices talk to
the bridge over your private Tailscale network.

```
┌─────────────┐   Tailscale HTTPS    ┌──────────────────┐   Orca CLI   ┌─────────────────┐
│ iPhone /    │ ───────────────────▶ │  Bridge (Node)   │ ───────────▶ │ Orca on your PC │
│ Watch       │ ◀─────────────────── │  :8443 + token   │ ◀─────────── │ agents/worktrees│
│ (browser /  │                      └──────────────────┘              └─────────────────┘
│  wrist/off) │
└─────────────┘
```

## Features (in the current dev build)

- 🎬 **Frame-tracked boot sequence** — logo build, dotted trail, harmony
  card, split login, radar alignment, retrieving bar. Timed beat-by-beat
  from the reference videos (see `docs/art-style.md`).
- 🔊 **Beat-synced sound FX** — hits/ticks placed on the exact animation
  beats (bring your own legally-obtained SFX; none are bundled).
- 📊 **Dashboard** — big status counters, yard/radar grid, signal lock,
  grouped bot bars with per-agent rows (tap a row to target that agent).
- ⌨️ **Delegate from anywhere** — SEND / PAUSE / RESUME / RETRY, dictation
  via Shortcuts, approve/deny from the inbox feed.
- ⌚ **Watch access** — watch-browser view (compact 44mm layout) plus
  wrist/off one-tap buttons and complications; native watch app is on the roadmap.
- 🔒 **Private by default** — HTTPS (Tailscale cert or local CA), bound to
  your Tailscale IP only, token + HttpOnly cookie sessions, rate limiting,
  allowlisted actions only.

## Art direction

One house style — **ORCA NODE style** — mixing the two references:
Monolith contributes structure (orange signal color, split login,
menu bars, manifest density, yard counters); ONI contributes atmosphere
(red alert mode, pixel emblems, dot-matrix resolves, barcode wipes,
draw-then-fill assemblies). Full spec: [`docs/style-system.md`](docs/style-system.md) ·
frame study: [`docs/art-style.md`](docs/art-style.md).

- **Orange** = primary/selected/action · **Red** = boot/alert/error ·
  **Lime** = aligned/live · **White** = neutral data
- Hairline notched panels, pixel blocks only for glyphs/segments,
  letterspaced micro-mono labels, sequential mechanical builds
  (draw → fill → lock), confident holds. No rounded-corner SaaS look, ever.

## Architecture

| Piece | Tech | Role |
|---|---|---|
| Bridge | Node ≥20, zero runtime deps | HTTPS server; wraps Orca CLI (`status`, `agent list/send`, `orchestration …`); allowlisted actions |
| Panel | Static HTML/CSS/JS | Boot animation + dashboard; cookie-session auth |
| Watch access | watch-browser / wrist-off / Shortcuts | Viewing + one-tap HTTP commands |
| Transport | Tailscale (WireGuard) | Devices reach the bridge only inside your tailnet |

## Quick start (planned public build)

> The cleaned public code drop is in progress — until it lands, treat this
> as the contract the build follows.

Prerequisites: [Orca](https://github.com/stablyai/orca) running on your PC,
Node ≥ 20, a Tailscale account with the phone/watch/PC signed in.

```powershell
git clone https://github.com/Isaakhr/orca-node.git
cd orca-node
copy bridge\.env.example bridge\.env   # set token, Tailscale IP, TLS paths
powershell -File scripts/setup-tls.ps1 # HTTPS cert (Tailscale or local CA)
node bridge/server.mjs                 # reads bridge/.env
# iPhone: trust the CA once via https://<tailscale-name>:8443/ca.mobileconfig
# Panel:  https://<tailscale-name>:8443/?token=<your-token>
```

## Native app build (no local Mac required)

Every push builds an **unsigned IPA** (iPhone app + embedded watch app) on
GitHub Actions' macOS runners — XcodeGen project, Xcode 16.2 pinned
(current Xcode dropped the legacy watch product types; see
`project.yml`). Download the `OrcaNode-unsigned-ipa` artifact from the run,
then:

- **AltStore / SideStore (free):** enable Developer Mode on the iPhone,
  sideload the IPA (AltServer on your PC re-signs locally, 7-day refresh).
  The watch app installs alongside from the paired phone.
- **TestFlight (paid):** with an Apple Developer account, sign in CI and
  ship via TestFlight instead.

The iOS app is a WebView wrapper for the panel (bridge URL + token are
editable in-app); the watch app shows live agent status from `/api/agents`.

## Roadmap

- [ ] Public v0.1: cleaned bridge + panel (no secrets, no bundled media)
- [ ] Watch-browser layout polish (44mm) + wrist/off setup guide
- [ ] Ship the ORCA NODE style system in-panel (tokens, ONI inserts,
      theme switch MONOLITH ⇄ ONI)
- [ ] Native watch app exploration (SwiftUI + WidgetKit complications) — needs a Mac
- [ ] SFX guidelines: map your own pack to beats (see art-style doc)

## Ground rules

- **Free for personal use.** Code/docs here are MIT (see `LICENSE`).
  Reference frames, logos, music and SFX packs are *not* included and
  remain their owners' property — bring your own SFX legally.
- Unofficial fan-made tool. Not affiliated with Orca/stablyai, Apple,
  Bungie/Marathon, or Dan Neuenhaus. Inspiration ≠ endorsement.
- Personal project: expect rough edges, breaking changes, and honest
  "not yet" answers. Issues/suggestions welcome.

## Credits

- Art direction studied frame-by-frame from Dan Neuenhaus's ONI /
  MONOLITH / O.R.C.A motion studies (links above) — all visual invention
  in this repo is original CSS/SVG/JS recreation.
- Built for people who run agents in Orca and want a second screen
  that feels like it was issued by mission control.
