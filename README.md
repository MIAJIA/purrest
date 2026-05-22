# Purrest 🐈

> A cat ate your screen. Look out the window.
> 橘猫值班，请休息 2 分钟。

Purrest is an open-source macOS app that interrupts your work every 60 minutes with a fullscreen cute orange cat, forcing a 2-minute eye-rest break. The cat doesn't ask — it covers your screen, including other apps' fullscreen mode. Ships with a rotating library of hand-picked cat illustrations; bring your own too.

[**Why this exists**](docs/PRD.md#2-why-this-exists) · [**Prior art research**](docs/PRIOR_ART.md) · [**Roadmap**](docs/PRD.md#14-milestones)

---

## English

### What it does

- **Forced break every 60 min** (configurable 20–240). One NSPanel per monitor at `.screenSaver` level — covers fullscreen YouTube, Zoom, games.
- **Cat as enforcer, not focal target.** The cat sits center-screen with text *"Look at the sky for 2 minutes."* Eye strain is relieved by looking *far*, not by looking at something cute on the same screen. The cat is the carrot.
- **Rotating asset library.** Single-image break popups habituate within weeks (HabitLab CSCW'18). Purrest rotates through 10+ bundled illustrations.
- **Context-aware pause.** Detects active meetings (camera/mic via CoreMediaIO) and idle states — won't pop during your Zoom call or when you've already stepped away.
- **One snooze per cycle, max 1 min.** Threads the needle between *"forced is good"* and *"don't break my thought."*
- **Set-and-forget.** LaunchAgent runs at login. Survives reboots.

### Install (once shipped)

```bash
# Recommended (TBD)
brew install --cask purrest

# Or download the latest .zip from Releases, right-click → Open
```

### Build from source

```bash
brew install xcodegen
git clone https://github.com/<your-handle>/purrest && cd purrest
xcodegen generate
xcodebuild -project Purrest.xcodeproj -configuration Release -derivedDataPath build
cp -R build/Build/Products/Release/Purrest.app /Applications/
./scripts/install.sh  # registers LaunchAgent
```

### Add your own cats

Drop PNG/JPG/GIF files into `~/Library/Application Support/Purrest/cats/`. Restart Purrest. They'll join the rotation.

### Status

**v0.1 / pre-alpha.** Local scaffold only. Not yet released. See [PRD §14](docs/PRD.md#14-milestones) for the roadmap.

---

## 中文

### 这是什么

Purrest 是一个 macOS 上的开源 app，每 60 分钟（可配置 20–240）把全屏交给一只可爱的橘猫，强制你休息 2 分钟。窗口在系统最高 level (`.screenSaver`) + 跨 Space + 跨全屏，所以**你正在全屏看 YouTube / 打游戏 / 开 Zoom 时也能盖住**——这是现有开源工具（Stretchly 等）一直没解决的痛点。

### 三个设计原则

1. **猫是执法者，不是焦点。** 屏幕弹猫 + 文字「看 2 分钟窗外」。眼疲劳的真正缓解来自看**远处**（远距离放松调节），盯着屏幕上的猫没用 —— 猫只是让你心甘情愿离开屏幕的诱饵。
2. **轮换素材**。单张图几周就脱敏（Stanford HabitLab 研究：轮换比固定 effective +34%）。Day 1 ship 10+ 张轮换。
3. **不可跳过 + 一次 snooze**。"强制不可跳过" 是用户明确要求的 feature（知乎反复出现），但允许每周期一次 1 min snooze，避免打断深度思考。

### 自带哪些猫

v0.1 计划委托一个插画师画 10-15 张橘猫（睡觉、伸懒腰、看窗外、卷成 loaf 等萌姿势）。详见 [commission brief](docs/commission-brief.md)。

### 把自己的猫加进来

把 PNG/JPG/GIF 丢到 `~/Library/Application Support/Purrest/cats/`，重启 Purrest，就进入轮换池。

### 当前进度

**v0.1 / pre-alpha**。本地 scaffold 完成，未发布。路线图见 [PRD §14](docs/PRD.md#14-milestones)。

---

## License

[MIT](LICENSE) for code. Bundled cat illustrations have their own licenses; see [`Assets/CREDITS.md`](Assets/CREDITS.md).

## Acknowledgments

- [`repose`](https://github.com/fikrikarim/repose) — reference Swift macOS break reminder; the CoreMediaIO meeting-pause trick is borrowed from here. MIT.
- [BongoCat](https://github.com/ayangweb/BongoCat) — aesthetic and bilingual-README inspiration.
- Stanford HCI's [HabitLab](https://hci.stanford.edu/publications/2018/habitlab/habitlab-cscw18.pdf) — habituation research that drove the rotating-asset decision.
