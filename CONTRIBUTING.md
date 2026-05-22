# Contributing to Purrest

Thanks for showing up. There are three lanes for contribution — pick whichever fits.

## 🐈 Lane 1: Contribute a cat

The most welcome contribution. We always want more cute cats in the rotation.

### Requirements

- **Subject**: orange / tabby / mandarin cats only (v0.1 brand). Restful poses: sleeping, stretching, looking out a window, cat-loaf, blinking slowly. No action shots — the vibe is calm.
- **Format**: PNG with transparent background, at least 1024×1024, 4:3 or square ratio. Vector source (SVG / AI / Procreate file) appreciated but not required.
- **License**: You must own the work OR have explicit license to redistribute it under one of:
  - CC0 (public domain dedication)
  - CC-BY 4.0 (with your name added to `Assets/CREDITS.md`)
  - MIT
  - A custom license **compatible with redistribution in an MIT-licensed open-source app**
- **No AI-generated art** unless you confirm the model's output license permits redistribution AND no copyrighted training-data resemblance is identifiable.

### PR checklist

- [ ] PNG placed in `Purrest/Cats/`
- [ ] Entry added to `Assets/CREDITS.md` with artist name, source URL (if applicable), and license
- [ ] No identifiable real-world brand / mascot / copyrighted character

## 💻 Lane 2: Contribute code

### Setup

```bash
brew install xcodegen
git clone https://github.com/<owner>/purrest && cd purrest
xcodegen generate
open Purrest.xcodeproj
```

Build & run from Xcode. The first run will request Accessibility / Screen Recording permission only if you touch those APIs in your patch — by default, Purrest needs neither.

### What we accept

- Bug fixes ✅
- Performance improvements ✅
- New asset rotator strategies ✅
- Meeting / idle detection improvements (the CoreMediaIO path is well-trodden — see `repose` for reference)
- Translations (zh, ja, ko, es, fr — README and break-screen text)

### What we'll likely decline in v0.1

- Cross-platform ports (Windows / Linux) — see PRD §5
- Apple Watch / iOS companion apps
- Cloud sync / accounts
- New mascot themes (dogs, hamsters) — orange cat is the brand
- Sound packs beyond a single soft chime
- Configurable break content (e.g. quotes, exercises) — break screen is intentionally about looking far away

If you're not sure, **open an issue first** before writing code. We'd rather close 0 PRs than waste your time.

### Style

- Swift 5.9 idioms; avoid SwiftUI for the panel (we need fine NSPanel control)
- 2-space indent
- No emoji in source comments unless it's user-facing copy
- 1 blank line between top-level declarations
- Run `swiftformat .` before committing (config in `.swiftformat`)

## 🌐 Lane 3: Translate

The break-screen text and README are the two surfaces that benefit most. Open an issue first ("Translate to <language>") so we can coordinate; we may already have a draft.

## Code of Conduct

Be kind. Don't be a jerk. We reserve the right to remove anyone who makes contributors uncomfortable.

## Maintainer's promise

I'll respond to issues / PRs within 7 days. If you don't hear from me, ping me on the issue — I probably missed the email. Long-vacation absences will be flagged with a pinned issue.
