# Prior Art: Cute Cat Forced-Break macOS App (Open Source)
*2026-05-21 | Domain: Desktop productivity / digital wellbeing / 桌宠 / macOS native dev*

## Problem Context

Mia wants to build an open-source macOS app that every ~2 hours pops a fullscreen "cute orange cat" image/GIF for 2-3 min, forcing the user away from the screen for an eye-strain break. Goals: useful, convenient, cute, bundled image options out of the box (user can also replace). My initial recommendation was Python tkinter + launchd; this report tests that against academic, OSS-practice, and Chinese-community prior art.

## Headline: My Initial Tech Stack Recommendation Was Wrong

Three converging signals from independent sources say **Python tkinter cannot do the core job**:

1. **macOS fullscreen-overlay requires NSPanel + `.screenSaver` level + `.canJoinAllSpaces` + `.fullScreenAuxiliary`** (Chinese tech finding #8 + Practice finding #9). Without this exact combo, your "fullscreen cat" gets *hidden* when the user is the one most needing the break — watching YouTube fullscreen, in a Zoom call, playing a game. tkinter on macOS gives you a normal window. It will not overlay over another app's fullscreen.
2. **Stretchly (6.2k stars, Electron) has 5+ open issues** about exactly this failure on multi-monitor and over fullscreen apps. The Electron tax buys you 200MB RAM and *still* doesn't solve overlay.
3. **`repose` (Swift, MIT, ~500 LOC)** solves it in ~30 native lines and adds a bonus: pauses during meetings via CoreMediaIO (camera/mic active detection).

Revised recommendation: **Swift + AppKit + LaunchAgent**, learn from `repose`.

## Findings

### Academic (HCI / digital wellbeing)

| # | Title | Source | Key Insight | Relevance |
|---|-------|--------|-------------|-----------|
| 1 | Cornell Hedge break-reminder study (1999) | [Cornell News](https://news.cornell.edu/stories/1999/09/onscreen-break-reminder-boosts-productivity) | Software-prompted breaks → 13% more accuracy; top typist 40% fewer errors | Justifies "force" over "ask" |
| 2 | Monsey et al. (2003, WORK journal) | [PubMed](https://pubmed.ncbi.nlm.nih.gov/14501089/) | Reminder software meaningfully increases stretching compliance vs willpower | Foundational evidence the category works |
| 3 | HabitLab (Kovacs/Bernstein, CSCW 2018) | [Stanford HCI](https://hci.stanford.edu/publications/2018/habitlab/habitlab-cscw18.pdf) | **Rotating interventions reduce target behavior 34% more than static** — but doubles attrition | **A single orange-cat GIF will habituate fast. Rotate the asset library.** |
| 4 | Bravo-Lillo et al. (SOUPS 2014) | [USENIX](https://www.usenix.org/system/files/soups14-paper-bravo-lillo.pdf) | Repeated identical alerts: response drops ~30% per repetition | Same habituation mechanism transfers from security warnings to break popups |
| 5 | Talens-Estarelles et al. (2023, RCT) | [ScienceDirect](https://www.sciencedirect.com/science/article/pii/S1367048422001990) | 20-20-20 with reminders reduces eye-strain symptoms; effect disappears 1 week after stopping | No "training" — has to be always-on |
| 6 | Hoffman et al. — vergence/accommodation | [JOV](https://jov.arvojournals.org/article.aspx?articleid=2122611) | **Computer eye-strain mechanism = sustained near accommodation. Relief = looking at FAR distance.** | **A cat *on the monitor* doesn't relax accommodation.** Either tell user to look out a window with the cat as enforcer, OR reframe as "stand up & step back." |
| 7 | Microbreak compliance studies | [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC7300182/) | Hourly software-prompted micro-breaks → high adherence | 2 h may be too sparse for eye strain specifically (literature: 20-60 min) — consider tiered |
| 8 | Mark et al. + Epstein "Taking 5" (CHI'16) | [Mark CHI'08](https://ics.uci.edu/~gmark/chi08-mark.pdf) | Mid-task interruption breeds resentment; breaks at natural boundaries are perceived very differently | Allow one ~1 min snooze per cycle |
| 9 | Albulescu et al. (PLOS ONE 2022, meta-analysis) | [PLOS](https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0272460) | Micro-breaks ≤10 min boost vigor + reduce fatigue, no clear perf benefit | 2-3 min duration is fine |
| 10 | Singh et al. (Ophthalmology meta) | [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC11901492/) | 20-20-20 is heuristic, limited high-certainty evidence | Don't claim "scientifically proven eye protection" in marketing |

### Practice (OSS implementations)

| # | Title | Source | Key Insight | Relevance |
|---|-------|--------|-------------|-----------|
| 1 | Stretchly | [GitHub](https://github.com/hovancik/stretchly) | Electron, BSD-2, 6.2k★, the dominant OSS break reminder. **5+ open issues about fullscreen-overlay failures** | Best UX reference, worst stack for overlay quality |
| 2 | repose | [GitHub](https://github.com/fikrikarim/repose) | Swift, MIT, ~500 LOC, **CoreMediaIO meeting-pause**, idle detection, dim-not-block | **Gold reference. Read end-to-end before writing anything.** |
| 3 | eyecare | [GitHub](https://github.com/edwudw/eyecare) | Swift, even smaller — minimum-viable 20/20/20 macOS skeleton | Backup reference if repose feels too big |
| 4 | Blink Eye | [GitHub](https://github.com/nomandhoni-cs/blink-eye) | Tauri, **GPL-v3**, 247★, cross-platform | GPL forces your fork to also be GPL — license trap |
| 5 | Pomatez | [GitHub](https://github.com/zidoro/pomatez) | Electron, 4.8k★, "Strict mode" prevents skip — UX pattern reference | Read strict-mode source for unkillable-window patterns |
| 6 | LookAway maintainer post | [Blog](https://lookaway.com/blog/2025/04/07/how-i-made-break-reminders-less-annoying/) | Post-mortem: first version was "annoying, even I didn't use it." Fix = context-awareness (no popup during typing/meeting/video) | Matches repose's CoreMediaIO trick |
| 7 | NSWindow level + collectionBehavior | [Apple docs](https://developer.apple.com/documentation/appkit/nswindow/level-swift.struct) + [Medium](https://gaitatzis.medium.com/create-a-translucent-overlay-window-on-macos-in-swift-67d5e000ce90) | `.screenSaver` level + `[.canJoinAllSpaces, .fullScreenAuxiliary]` + one NSWindow per NSScreen | ~30 LOC solves what Stretchly can't |
| 8 | Tauri vs Electron memory data | [gethopp](https://www.gethopp.app/blog/tauri-vs-electron) | Electron idle 150-300MB, Tauri 30-50MB; installer 100MB+ vs <10MB | Always-running app — Electron tax is painful |
| 9 | Desktop-pet ecosystem | Vixie / openpets / clawd-on-desk / Oneko | **No existing break reminder bundles a pet/mascot.** Real product gap. | The cuteness × enforcement crossing has no direct OSS competitor |
| 10 | Homebrew unsigned tap | [SoftwareRat/homebrew-unsigned-tap](https://github.com/SoftwareRat/homebrew-unsigned-tap) | Pattern for distributing unsigned macOS OSS apps via brew | Avoids notarization pain for OSS |

### Chinese Tech (国内 community)

| # | Title | Source | Key Insight | Relevance |
|---|-------|--------|-------------|-----------|
| 1 | BongoCat | [GitHub](https://github.com/ayangweb/BongoCat) | Tauri, MIT, **21k★**, Chinese README, custom 3D models, macOS supported | Closest cute prior art; *not* a break tool. Our wedge = BongoCat × Eye Monitor |
| 2 | Eye Monitor (macOS) | [Zhihu](https://zhuanlan.zhihu.com/p/666149174) | Commercial Swift app; uses keyboard/mouse to estimate fatigue (not just timer); fullscreen reminder | Validates forced fullscreen on macOS — users pay for it. Aesthetic = bland |
| 3 | OpenCareEyes | [GitHub](https://github.com/Odyphus/OpenCareEyes) | PyQt6, **"可选强制休息模式"**, 20-20-20, Windows-only | Confirms OSS niche exists in 中文 community |
| 4 | "强制休息，不可跳过" user demand | [Zhihu Q](https://www.zhihu.com/question/9455627136) | Recurring template: users explicitly seek **uninterruptible** breaks ("除非注销或重启") | Force is a feature, not a friction |
| 5 | V2EX flow-state conflict | [V2EX](https://www.v2ex.com/t/643796) | Top 番茄钟 complaint: hard 25-min cutoffs break thought | Allow 1× ~1min snooze per cycle to dodge this |
| 6 | DyberPet | [GitHub](https://github.com/ChaozhongLiu/DyberPet) | PySide6 cross-platform pet framework | If Python route: closer reference than tkinter |
| 7 | 潮汐 / 小番茄 评测 | [少数派](https://sspai.com/post/34802) | Aesthetic bar reference; desktop story weak across 国内 productivity apps | Our wedge: desktop-first + open-source + cute |
| 8 | macOS NSPanel overlay-over-fullscreen | [CSDN](https://blog.csdn.net/quanhaoH/article/details/90638704) | **NSPanel + `.modalPanel`/`.screenSaver` + `[.canJoinAllSpaces, .fullScreenAuxiliary]`** — Chinese devs confirm same recipe | Locks in the technical recommendation |
| 9 | Tauri fullscreen transparent on macOS | [Tauri issue #3326](https://github.com/tauri-apps/tauri/issues/3326) | Requires `macOSPrivateApi` flag + native NSWindow tweaks via Rust plugin | Tauri's "no native code" pitch breaks here — reduces its advantage |
| 10 | Juejin OSS Pomodoro roundup | [Juejin](https://juejin.cn/post/7085510669616807966) | None of popular OSS Pomodoros are mascot-driven — all clock-centric | Confirms the cute-cat angle has no direct OSS competitor |

## Synthesis (cross-source patterns)

1. **tkinter is out.** Three independent sources (Apple docs, Chinese CSDN, macOS Swift refs) all converge: only `NSPanel`/`NSWindow` at `.screenSaver` level with `.canJoinAllSpaces`+`.fullScreenAuxiliary` reliably overlays other apps' fullscreen mode. Python tkinter on macOS does not expose this. If overlay-during-YouTube-fullscreen matters (and for the "force away from screen" promise, it does), the implementation must be native Swift or use a Rust/native plugin via Tauri.

2. **The cute-mascot × forced-break crossing is a real product gap.** Every existing break reminder is utilitarian (clock + button + text). Every existing desktop pet is idle-companion (no enforcement). Nobody has crossed them. Multiple sources independently flag this gap (Practice #9, Chinese #1+#10).

3. **Habituation is the long-term enemy, not tech stack.** HabitLab (+34% effectiveness from rotation) + security-warning habituation literature (~30% drop per repeat) both say: **one GIF will lose its magic in weeks.** Plan a rotating asset library on day 1, not as a future feature.

4. **Cat-on-monitor ≠ eye-strain relief.** This is the most underappreciated finding. Computer eye-strain comes from sustained *near accommodation*. Looking at a cat 60cm away doesn't relax that — looking at the sky 6m away does. The cute cat should be the **enforcer + reward**, not the focal target. Show the cat, but the cat should *point* to "看远处 2 分钟" or animate looking out a window. The mascot is the gentle bouncer.

5. **"Forced" is a feature on macOS users want.** Chinese Zhihu thread #4 explicitly asks for unkillable break apps. Cornell + Henning studies show programmed > voluntary breaks for compliance. But — Epstein/Mark + V2EX flow-state thread say allow exactly one snooze per cycle to avoid the "ruined my thought" backlash.

6. **2 hours may be too sparse for *eye* strain.** Literature converges on 20-60 min for eye-strain mitigation. 2 hours is fine for posture/movement breaks. Consider tiered: lightweight 20-min "20-20-20" eye glance + heavyweight 2 h cat takeover. Or just go with 60 min as the default cat interval.

## Action Items

- [ ] **Pivot tech stack to Swift + AppKit + LaunchAgent.** Fork or heavily reference [`repose`](https://github.com/fikrikarim/repose). MIT license, ~500 LOC, has the meeting-pause trick we want anyway. tkinter cannot deliver the core promise.
- [ ] **Plan a rotating asset library on day 1.** Ship with 8-15 hand-picked orange cat illustrations/photos (verify licenses) + idle/blink frames. Rotate per break, not per session. Allow user to drop their own into `~/Library/Application Support/<app>/cats/`.
- [ ] **Reframe the break UX**: cat appears with text like 「看看远处的天空 / 2 min 后回来」+ a soft chime. The cat is not the focal target — it's the enforcer pointing out the window. This is what the eye-strain literature actually supports.
- [ ] **Add context-awareness** (steal from `repose`): pause during camera/mic active (CoreMediaIO), pause when idle > N min. Read `repose`'s implementation directly.
- [ ] **One snooze per cycle** (≤1 min, can't chain). Threads the needle between Chinese "强制不可跳过" demand and V2EX flow-state complaint.
- [ ] **Default interval = 60 min** (closer to eye-strain literature), configurable to 2 h for those who prefer sparser interruptions. Don't promise medical claims in marketing.
- [ ] **Distribution**: Homebrew cask (unsigned-tap pattern) + GitHub releases. Skip Apple notarization for v0.1 — document the right-click-Open workaround in README.
- [ ] **Repo skeleton** (revised):
  ```
  catbreak/
  ├── CatBreak.xcodeproj/
  ├── CatBreak/
  │   ├── AppDelegate.swift
  │   ├── BreakWindowController.swift   # NSPanel + .screenSaver + canJoinAllSpaces
  │   ├── Scheduler.swift                # interval timer + idle/meeting pause
  │   ├── AssetRotator.swift             # rotating cat library
  │   └── Assets.xcassets/               # bundled cats
  ├── Installer/
  │   └── com.catbreak.plist             # LaunchAgent template
  ├── scripts/install.sh
  ├── README.md (zh + en)
  └── LICENSE (MIT)
  ```

## Gaps (what wasn't found)

- No academic RCT of Stretchly / Time Out / EyeLeo specifically — these popular tools have escaped peer review. A small user study of your app would be a genuine contribution.
- No literature on cute-mascot break reminders specifically — no evidence cute > neutral for compliance. Could be your novel A/B test.
- B站 / 小红书 individual dev devlogs not surfaced — if devlog-driven distribution matters, a Bilibili-specific follow-up search is warranted.
- Stage Manager × overlay-window interaction edge cases not deeply tested in any source.

## Raw Sources

(See findings tables above for full URL list — 50+ sources across 3 streams.)
