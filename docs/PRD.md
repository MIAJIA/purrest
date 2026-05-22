# Purrest — Product Requirements Document

*Draft v0.1 | 2026-05-21 | Owner: Mia*

> Working name: **Purrest** (final name TBD — see §16 Q1)
> Companion doc: prior art research at `docs/research/cute-cat-break-reminder-2026-05-21.md`

---

## 1. Overview

Purrest is an open-source macOS app that interrupts your work every 60 min (configurable) with a fullscreen cute orange cat, forcing a 2-3 minute eye-rest break. The cat doesn't ask — it covers your screen including other apps' fullscreen mode. Ships with a rotating library of hand-picked cat assets; users can add their own. One-time install, set-and-forget.

**Tagline candidates** (pick later): *"A cat ate your screen. Look out the window."* / *"橘猫值班，请休息 2 分钟。"*

---

## 2. Why this exists

| Existing tool | What it does | What it doesn't do |
|---|---|---|
| Stretchly / Workrave / Time Out | Forced breaks, mature, configurable | Utilitarian UI (clock + button); no mascot; Electron tax; doesn't reliably overlay fullscreen apps |
| BongoCat / oneko / VPet | Cute desktop pet, beloved aesthetic | No enforcement — just sits there |
| 潮汐 / 小番茄 | Pretty, mobile-first | Desktop story weak, no force, closed source |

**The gap**: cute × enforced × macOS-native × open-source. Nobody has crossed these. (Verified across 30+ sources in 3 independent research streams; see prior art doc.)

---

## 3. Target user

- macOS user on laptop/desktop, 8+ hours/day at screen (developers, designers, students, writers)
- Self-identifies as "willpower-based reminders haven't worked" — wants force, not nag
- Appreciates cute aesthetic over clinical/utilitarian UI
- Comfortable with: right-click-Open for unsigned apps; optionally Homebrew
- Primary geographies: bilingual (English + Chinese) launch; 桌宠 / 番茄钟 communities are warm soil

---

## 4. Goals (v0.1)

- **G1** — Every 60 min (default; configurable 20-240), a fullscreen cat overlay appears on **all monitors** and cannot be dismissed for 2 min
- **G2** — Overlay actually covers other apps' fullscreen mode (YouTube, Zoom, games) via NSPanel `.screenSaver` level + `[.canJoinAllSpaces, .fullScreenAuxiliary]`
- **G3** — Ships with ≥10 hand-picked rotating cat assets; user can drop their own into a known folder
- **G4** — Auto-pauses during meetings (camera/mic active via CoreMediaIO — pattern lifted from `repose`)
- **G5** — Auto-pauses when user idle > 5 min (no point reminding someone already away)
- **G6** — Exactly **one** snooze per cycle, max 1 min delay — threads the needle between "强制不可跳过" (Zhihu user demand) and "别打断我的思路" (V2EX complaint)
- **G7** — One-time install, set-and-forget. Survives reboots. No external dependency at runtime.
- **G8** — MIT licensed, public GitHub repo, bilingual README (en + zh)

---

## 5. Non-goals (v0.1 — defer or never)

- Windows / Linux — Mac-only first; if v0.3 hits traction, evaluate Tauri rewrite for cross-platform
- Apple notarization — accept right-click-Open on first launch; distribute via Homebrew unsigned-tap pattern
- Cloud sync, accounts, telemetry — fully local & offline (except opt-in Sparkle update check)
- Live2D / 3D models — static PNG + 2-3 frame blink animation is enough; complexity ≠ cuteness
- Posture / RSI / movement reminders — eye breaks only; scope creep risk
- Multiple mascot themes (dogs, hamsters, capybaras) — orange cat is the v0.1 brand. Maybe v1.0.
- Mac App Store distribution — sandboxing fights NSPanel level

---

## 6. Design principles (derived from prior art, not vibes)

1. **The cat is the enforcer, not the focal target.** Eye strain comes from sustained near-distance accommodation; relief comes from looking *far* (Hoffman et al., JOV). The cat sits center-screen with text like 「Look at the sky for 2 minutes」/「看 2 分钟窗外」. Cute is the carrot, not the cure.
2. **Rotate assets relentlessly.** Single-stimulus repeats lose ~30% response per iteration (Bravo-Lillo, SOUPS'14); rotating interventions are +34% more effective (HabitLab, CSCW'18). Plan rotation on day 1, not as a future feature.
3. **Force is a feature, not friction.** Cornell '99 found programmed > voluntary breaks by 13% accuracy. Zhihu users explicitly seek uninterruptible apps. But: allow exactly one 1-min snooze per cycle to dodge the V2EX flow-state complaint.
4. **Context-awareness is the difference between loved and uninstalled.** LookAway's maintainer post-mortem: first version was "annoying, even I didn't use it" — fixed by pausing during typing, meetings, video. We start with meeting + idle pause on day 1.
5. **Don't claim medical benefits.** Singh et al. (45-RCT meta-analysis) found limited high-certainty evidence for any single CVS intervention. Position as cute habit anchor, not eye-care medical device.
6. **Aesthetic bar = 潮汐.** Engineers tolerate ugly utilities; the moment we promise "cute" we're competing with the most polished consumer productivity apps. Don't DIY pixel art if we can't draw.

---

## 7. User stories

1. *As a developer*, I `brew install purrest` once and it Just Runs forever — survives reboots, no daily babysitting.
2. *As a Zoom-heavy user*, I want the cat to NOT pop during my meeting. Trust is earned the first time it doesn't interrupt a call.
3. *As someone mid-thought*, I want exactly one chance to delay the cat by 1 min and finish my line — but not infinite snooze that I'd abuse.
4. *As an aesthetic person*, I want 10+ cute cats out of the box, AND a way to drop in a photo of my actual cat.
5. *As an open-source contributor*, I want to read the codebase in one evening, understand it, and submit a PR adding a feature or a new cat.
6. *As a returning user*, the menu bar should tell me when the next break is — I want a calm anchor, not anxiety.

---

## 8. UX flow

### 8.1 First run
1. User installs via Homebrew or downloads .zip → right-click-Open
2. App shows a one-screen tutorial: "Every 60 min, an orange cat will take over your screen for 2 min. Use the time to look out a window — that's what actually relaxes your eyes. The cat is just the enforcer."
3. Menu bar icon appears showing next break in `0:59:54`
4. App installs LaunchAgent so it auto-starts at login

### 8.2 Steady state — break trigger
1. T-10 sec: soft chime + menu-bar icon animation; toast "Cat incoming in 10s"
2. T-0: fullscreen NSPanel per monitor; cat fades in center; text "Look at the sky for 2 minutes 🌤" with countdown `1:59`
3. Snooze button visible **only for first 5 sec**, says "Finish my thought (1 min)"
4. If snoozed: panels fade out; new break at T+60 sec
5. If not: keyboard/mouse mostly inert (ESC, cmd-Q, cmd-Tab swallowed); countdown runs to 0
6. T+120 sec: panels fade out; menu bar shows next break time

### 8.3 Auto-suppression cases
- Camera or mic active (Zoom / Meet / FaceTime / QuickTime recording): defer 5 min, recheck
- No input > 5 min: skip this cycle entirely (user already away)
- User opted "skip next" via menu bar: defer one cycle

### 8.4 Preferences (menu bar → Preferences…)
- Interval (20-240 min slider)
- Duration (1-5 min slider)
- Snooze allowed (toggle)
- Pre-warn chime (toggle + sound picker from 3 options)
- Custom asset folder (path picker, defaults to `~/Library/Application Support/Purrest/cats/`)
- Start at login (toggle, default on)

---

## 9. Functional requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| FR1 | LaunchAgent fires Scheduler on login; Scheduler maintains next-break timestamp | P0 |
| FR2 | Pre-warn 10s before break: chime + menu-bar animation | P1 |
| FR3 | Break window: one borderless NSPanel **per NSScreen**; `.screenSaver` level; `[.canJoinAllSpaces, .fullScreenAuxiliary]`; blocks ESC, cmd-Q, cmd-Tab dismissal | P0 |
| FR4 | AssetRotator: random pick without repeats until library exhausted, then reshuffle; reads bundled + user folder | P0 |
| FR5 | Idle detection: `CGEventSourceSecondsSinceLastEventType` — skip cycle if idle > 5 min | P0 |
| FR6 | Meeting detection: CoreMediaIO (camera) + Core Audio (mic) — if active, defer 5 min and retry up to 3× | P0 |
| FR7 | Snooze: visible only first 5 sec, max 1× per cycle, defer 60 sec | P0 |
| FR8 | Menu bar: next-break time, "Skip next" with confirmation, Preferences, Quit | P0 |
| FR9 | Preferences window with persisted UserDefaults | P1 |
| FR10 | First-run tutorial overlay (one-time) | P2 |
| FR11 | "Look at far object" text + countdown rendered above the cat | P0 |
| FR12 | Multi-monitor: every screen gets its own NSPanel; main screen has cat + text, secondaries are dimmed solid color | P1 |
| FR13 | Sparkle auto-update from GitHub Releases appcast | P1 |

---

## 10. Technical architecture

- **Language / framework**: Swift 5.9+, AppKit (not SwiftUI for the panel — need fine NSPanel control). macOS 13+ minimum.
- **Project setup**: XcodeGen (`project.yml` in git, `.xcodeproj` gitignored)
- **Reference codebase**: [`repose`](https://github.com/fikrikarim/repose) — MIT, ~500 LOC, has the CoreMediaIO meeting-pause we want. Read end-to-end before writing.
- **No backend**: zero network at runtime except opt-in Sparkle update check
- **Persistence**: UserDefaults for prefs; assets on disk
- **Background scheduling**: LaunchAgent plist at `~/Library/LaunchAgents/com.purrest.agent.plist`, `RunAtLoad=true`, app daemonizes itself (no separate launchd-spawned process)
- **Auto-update**: Sparkle 2 (no notarization required for OSS)
- **Build & sign**: ad-hoc signed (`codesign --sign -`), no Developer ID, no notarization — accept Gatekeeper friction documented in README

### Module sketch

```
Purrest/
├── AppDelegate.swift           # menu bar setup, scheduler kickoff
├── Scheduler.swift             # interval timer, defer/skip logic
├── BreakWindowController.swift # NSPanel-per-screen, lifecycle
├── BreakView.swift             # cat + text + countdown rendering
├── AssetRotator.swift          # bundled + user asset enumeration
├── MeetingDetector.swift       # CoreMediaIO + CoreAudio polling
├── IdleDetector.swift          # CGEventSource queries
├── PreferencesWindowController.swift
└── Assets.xcassets/cats/       # bundled cats
```

---

## 11. Asset strategy

| Decision | v0.1 plan |
|---|---|
| **Quantity** | 10-15 cats at launch |
| **Style** | Single illustrator's hand → cohesion. Hire one artist for ~$300-600 commission (15 illustrations × ~$30-40). Open question §16 Q2. |
| **License** | Commissioned with explicit "MIT / CC-BY for the project" rights; or CC0 from Unsplash/Pexels if commissioning falls through |
| **Format** | PNG (1024×1024, transparent BG) + optional 2-3 frame blink loop |
| **Crediting** | `Assets/CREDITS.md` lists each cat: filename, artist, license, source URL |
| **User-added** | Drop PNG/JPG/GIF into `~/Library/Application Support/Purrest/cats/`; menu bar has "Reveal cat folder in Finder" shortcut |
| **Selection** | Random without repeat until exhausted, then reshuffle |

---

## 12. Open-source & distribution strategy

- **License**: MIT
- **Repo**: GitHub public, org/personal account TBD. Name TBD (§16 Q1).
- **README**: bilingual (English first half, 中文 second half — single file). 中文 README is high ROI: BongoCat (21k★, MIT, Chinese README) is the proof point.
- **Branding**: simple landing page at `<name>.github.io`, hero = animated cat looking out a window
- **Repo hygiene**: CODE_OF_CONDUCT, CONTRIBUTING (with a "want to contribute a cat?" section), GitHub Discussions enabled, issue templates for bug / cat-submission / feature-request
- **Launch channels** (in order of expected ROI):
  1. Show HN (Sunday morning PT)
  2. 少数派 sspai.com (self-submit article)
  3. /r/macOS + /r/macapps
  4. V2EX 分享创造
  5. 小红书 (one polished post with the cat hero image)
  6. Awesome lists: awesome-mac, awesome-macos-apps, etc.

---

## 13. Success metrics (12 weeks post-launch)

- **Discovery**: 1k GitHub stars (signal that the gap was real)
- **Adoption**: 100 Homebrew installs / week steady state by week 8
- **Retention**: ≤10% of users disable within first week (rough qualitative proxy via GitHub issues + Reddit/sspai comments; we don't ship telemetry)
- **Community**: ≥5 community-submitted cat assets merged
- **Sustainability**: ≤2 hours/week of maintainer time after v0.3 (issue triage + PR review)

---

## 14. Milestones

| Phase | Scope | Effort |
|---|---|---|
| **v0.1** — Weekend 1-2 | NSPanel overlay + LaunchAgent + 5 bundled cats + snooze + menu bar. **Minimum viable forced break.** | ~16 hr |
| **v0.2** — Weekend 3-4 | CoreMediaIO meeting pause + idle pause + multi-monitor + Homebrew cask + Sparkle | ~12 hr |
| **v0.3** — Weekend 5-6 | Preferences UI + full asset rotator + first-run tutorial + bilingual README + landing page + **public launch** | ~16 hr |
| **v0.4+** — On traction signal only | Custom cat upload UX, optional sound packs, evaluate Tauri rewrite for cross-platform | TBD |

---

## 15. Risks & mitigations

| # | Risk | Mitigation |
|---|---|---|
| R1 | Apple changes NSPanel `.screenSaver` semantics in a future macOS, app breaks silently | Integration test on each macOS major version before its release; subscribe to Apple developer betas |
| R2 | Solo-dev burnout — open-source maintenance >> writing the app | Aggressive scope discipline; v0.1 hard-cap 2 weekends; default-decline feature requests in first 90 days |
| R3 | Asset license fuckup — ship a copyrighted cat photo by accident | Commission a clean set OR only CC0; CREDITS.md per asset; merge-block PRs without license attestation |
| R4 | Habituation despite rotation — users still disable in week 2 | Add small UX surprises (occasional rare cat? seasonal cat?) in v0.4 if data warrants |
| R5 | "Cute" aesthetic doesn't clear 潮汐 polish bar → tagline rings hollow | Hire/commission designer for the 10 launch cats; don't DIY pixel art |
| R6 | Notarization warnings scare off non-technical users | Document "right-click → Open" in README with screenshots; Homebrew cask abstracts it for technical users |
| R7 | Some Pro user expects fullscreen-game pass-through (gaming → don't interrupt) | v0.2 detects fullscreen game via `kCGWindowLayer` / Metal context heuristics and defers; ship as "Do Not Disturb during games" toggle |

---

## 16. Open questions

- **Q1 — Name.** Purrest / Catnap / Oranger / Mandarin (橘) / 橘休 / Pawse / Tabby / …? Need a decision before repo creation.
- **Q2 — Art sourcing.** Commission a single illustrator (cohesion, $300-600, ~2 weeks) vs. curate CC0 photos (free, less cohesive, instant)? Lean commission.
- **Q3 — README structure.** Bilingual single file vs. `README.md` (en) + `README.zh.md`? Lean single file with clear separator — easier to keep in sync.
- **Q4 — Sound on by default?** Risk: muted Mac users miss the pre-warn; risk: noisy chime annoys library/office users. Probably default-on with a very soft chime.
- **Q5 — Snooze cap policy.** 1 snooze per cycle is the design. Should "skipped next cycle via menu bar" also count against it (so user can't `skip → snooze → skip → snooze` indefinitely)? Lean yes — track in 24h rolling window.
- **Q6 — Asset folder visibility.** Hidden in `~/Library/Application Support/` (clean but undiscoverable) vs. visible in `~/Purrest/` (discoverable but messy). Lean hidden + menu bar shortcut "Reveal in Finder."
- **Q7 — Telemetry.** Zero (privacy-first, our stated value) vs. opt-in anonymous "cycles served / snooze rate" (would help measure habituation in §13 metrics). Lean zero v0.1, revisit at v0.4 based on whether we actually need the data.

---

## 17. Appendix — Direct references

- Prior art research: `docs/research/cute-cat-break-reminder-2026-05-21.md`
- Reference implementation: https://github.com/fikrikarim/repose
- Aesthetic benchmark: https://github.com/ayangweb/BongoCat
- UX postmortem: https://lookaway.com/blog/2025/04/07/how-i-made-break-reminders-less-annoying/
- Habituation literature: HabitLab CSCW'18, Bravo-Lillo SOUPS'14
- Eye strain mechanism: Hoffman et al., Journal of Vision 2008
- macOS overlay technique: Apple NSWindow.Level docs + CSDN article (linked in research doc §8)
