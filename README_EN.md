> [!NOTE]
> **GPL-3.0 Derivative Notice / 衍生版声明**
>
> **VeyraMod** is an independent, modified derivative work based on [Likely7/Veyra-NRVideo](https://github.com/Likely7/Veyra-NRVideo) (`v2.2.5`) and [liusihang/Veyra-LocalizationPlus](https://github.com/liusihang/Veyra-LocalizationPlus) (GameSub 4-database offline fingerprint engine & GTA 6 Localization HUD), updated on **2026-12-11**.
> It is **not** affiliated with or endorsed by the upstream Veyra author.
> This project is distributed under the **GNU General Public License v3.0** (see [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)) with **NO WARRANTY**.
>
> **Key customizations in VeyraMod:**
> - Rebranded to **VeyraMod** (`2.2.6-mod`) with isolated data/cache/startup directories (`%LOCALAPPDATA%\VeyraMod`, `runtime_local/user-data-veyramod`, `Pictures/VeyraMod`, `Videos/VeyraMod`).
> - Redirected automatic & manual update checks and project links to `NanChen042/VeyraMod` via `VEYRA_REPO_SLUG` in `CMakeLists.txt` (removed upstream update trust key/links).
> - Removed upstream creator/sponsor/community links from UI and documentation.
> - Integrated **Veyra-LocalizationPlus** GameSub upgrades (C++ native fingerprint matching, 4-database Radio/Music/NPC/Police support, GTA 6 HUD overlays, and in-app GameSub database online updater) while trimming unused streaming (PS5/Xbox/PC), Beauty, and Node-mode UI entries and setting default window size to `1100x700`.
- Fixed QML `ReferenceError: panel is not defined` in `CaptureAutoAdaptPanel.qml` and improved Windows microphone permission hint when capture-card audio fails with `E_FAIL (0x80004005)`.

<div align="center">

# VeyraMod

**VeyraMod 2.2.6-mod** · Based on upstream Veyra `2.2.5` · [GitHub Repository](https://github.com/NanChen042/VeyraMod)

### Real-time GPU Video Enhancement & GTA 6 Localization HUD for Windows (Custom Fork)

**Super Resolution · Denoising · HDR · Frame Generation · Capture · GameSub Offline HUD**

Turn local video, capture cards and screen capture into one real-time GPU enhancement pipeline with offline radio/lyrics/NPC/police HUD localization.

---

[**🇨🇳 简体中文**](README.md)
&nbsp;&nbsp;·&nbsp;&nbsp;
[**⬇ Releases**](https://github.com/NanChen042/VeyraMod/releases)
&nbsp;&nbsp;·&nbsp;&nbsp;
[**🐛 Issues**](https://github.com/NanChen042/VeyraMod/issues)
&nbsp;&nbsp;·&nbsp;&nbsp;
[**📜 License (GPL-3.0)**](LICENSE)
&nbsp;&nbsp;·&nbsp;&nbsp;
[**📦 Third-Party Notices**](THIRD_PARTY_NOTICES.md)

</div>

<br>

<p align="center">
  <img src="docs/images/veyramod/home-light.png" alt="VeyraMod Home (Light Studio)" width="49%">
  &nbsp;
  <img src="docs/images/veyramod/home-dusk.png" alt="VeyraMod Home (Dusk Twilight)" width="49%">
</p>

<p align="center">
  <img src="docs/images/veyramod/pro-fg-light.png" alt="VeyraMod Professional Mode" width="100%">
</p>

<p align="center">
  <a href="assets/veyra-2.0.0-promo.mp4">
    <img src="assets/veyra-2.0.0-promo.webp" alt="Veyra real-time enhancement demo — click to play MP4" width="100%">
  </a>
</p>

<p align="center"><i>One engine. Any source. Real-time enhancement.</i></p>

<br>

<h2 align="center">⭐ Star History</h2>

<p align="center">
  <a href="https://gittrend.io/repo/Likely7/Veyra-NRVideo">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://gittrend.io/api/badge/chart/Likely7/Veyra-NRVideo.svg?theme=dark" />
      <source media="(prefers-color-scheme: light)" srcset="https://gittrend.io/api/badge/chart/Likely7/Veyra-NRVideo.svg" />
      <img src="https://gittrend.io/api/badge/chart/Likely7/Veyra-NRVideo.svg" alt="Veyra Star History" width="900" />
    </picture>
  </a>
</p>

<p align="center">
  <sub>Open source · GPL-3.0 · Windows 11 · C++ · DirectX 12 · NVIDIA & AMD</sub>
</p>

---


**New-effect cost examples:** RTX5070 standard4K anti-aliasing fixtures: FXAA~0.15ms, SMAA/MLAA~0.30ms. Final single-face mesh beauty:1080p~0.93ms,4K~1.42ms. Costs vary with content/hardware; no local AMD speedup percentage was measured. [Conditions and limits](docs/history/releases/RELEASE_NOTES_2.1.0.md).

**📖 [English User Guide / GitHub Wiki](https://github.com/Likely7/Veyra-NRVideo/wiki)** — installation, software setup, capture card compatibility, troubleshooting, and community-tested solutions. [中文知识库（飞书）](https://qcnv4i7tnd7l.feishu.cn/wiki/space/7688258025282358221?ccm_open_type=lark_wiki_spaceLink&open_tab_from=wiki_home).

## Install, Optional Packs & Upgrade

### 1. Download ([Releases](https://github.com/NanChen042/VeyraMod/releases))

| Package | Approx. Size | Best For |
| --- | --- | --- |
| **`VeyraMod-<ver>-win64-Setup.exe`** (Recommended) | ~85 MB | **First-time install & one-click upgrades**: defaults to `D:\Game\VeyraMod` when `D:` exists, creates Start Menu / Desktop shortcuts and **preserves existing `runtime/`, `GameSub/`, and all user settings** when upgrading in place. |
| **`VeyraMod-<ver>-win64-update-patch.zip`** | ~40 MB | **Fast delta update** for existing VeyraMod folders (extract & overwrite). |
| **`VeyraMod-<ver>-win64-portable.zip`** | ~110 MB | **Portable archive**: extract anywhere writable and run `veyra_qml_ui.exe`. |

### 2. First-Time Optional Packs (Pick One Scenario — Import Once, Reused Forever)

Open-source CI builds exclude proprietary vendor GPU runtimes (`runtime/`) and the ~3 GB 4-channel offline audio-fingerprint subtitle databases (`GameSub/`):

- **Option 1 · Basics only** (local playback, capture card, FSR, color grading, normal subtitles): **nothing extra needed** — `Setup.exe` works out of the box.
- **Option 2 · Full AI GPU Enhancement** (NVIDIA DLSS / VFG Smooth / NR / XeSS, no GTA 6 RadioSub databases): download **1 Standard pack**, extract, and import via **Settings → Components & Licenses → Import from Official Folder…**:
  - **NVIDIA (764 MiB)**: [Veyra-2.2.5-NVIDIA-win64-portable.zip](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-NVIDIA-win64-portable.zip)
  - **AMD (942 MiB)**: [Veyra-2.2.5-AMD-win64-portable.zip](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-AMD-win64-portable.zip)
- **Option 3 · Everything** (Full GPU runtimes + 4-channel Radio/Lyrics/NPC/Police offline subtitles — no need to download the Standard pack above): download both parts of the RadioSub archive, extract `.zip.001` with 7-Zip/Bandizip, and import via **Settings → Components & Licenses → Import from Official Folder…**:
  - **NVIDIA Full Pack (2.94 GiB)**: [Part 1 (.zip.001)](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-NVIDIA-win64-portable-RadioSub.zip.001) · [Part 2 (.zip.002)](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-NVIDIA-win64-portable-RadioSub.zip.002)
  - **AMD Full Pack (3.12 GiB)**: [Part 1 (.zip.001)](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-AMD-win64-portable-RadioSub.zip.001) · [Part 2 (.zip.002)](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-AMD-win64-portable-RadioSub.zip.002)
  - *(Standalone 4-channel databases: [`liusihang/Veyra-LocalizationPlus`](https://github.com/liusihang/Veyra-LocalizationPlus/releases/tag/localizationplus-db-2026.12.7))*
- **Clean up & future upgrades**: After restarting and verifying components are loaded, you can safely delete the temporary downloaded archive/extracted folder. Future upgrades only require running the newer **`VeyraMod-Setup.exe`** — `runtime/`, `GameSub/`, and all preferences stay intact.

---

## Latest update · 2.2.6-mod

- **UX & Bugfix Polish (2.2.6-mod)**: One-click in-app auto-updater (downloads `Setup.exe` with live progress, mirror fallback & SHA-256 check, runs silent in-place upgrade preserving `runtime/` & `GameSub/`, and auto-relaunches), live GPU runtime & GameSub readiness badges in `Settings → Components`, direct one-click Screen Capture (removed blocking notice), sanitized monitor labels (`显示器 N · W×H · Hz`) everywhere, one-click Stop / Re-crop / Reset Crop actions across Pro/Minimal/Playback menus, draggable top crop toolbar, fixed silent-fail 90° rotation in `CineBar`, immediate window resize in Settings, smooth theme-adaptive Onboarding Guide with pixel-snapped seam-free scrims, anti-flicker telemetry latching in Pro Mode (`headroom` / `processing ms` / `load budget`), and fixed Dusk `VSeg` active thumb contrast & URL dialog spacing.
- **Veyra 2.2.5 Core**: Frame-generation smoothness (`fgSmooth` dynamic 2×→3× drop fill), rebuilt fixed-refresh & G-SYNC pacing, unified in-swapchain D3D12 subtitles & full HUD, VFG border/ghosting fixes, rewritten pre-FG `HudLock` & `SubtitleHold`, and LocalizationPlus `dev-26.12.7`.

[Upstream 2.2.5 release notes](https://github.com/Likely7/Veyra-NRVideo/releases/tag/v2.2.5) · [Veyra-LocalizationPlus](https://github.com/liusihang/Veyra-LocalizationPlus)

## Highlights

**NR controls:** each NR layer's **Enhancement delta → Total strength** now reaches 5. **Picture control** defaults off; enable it and select Automatic or Manual. Automatic values now adapt separately to styles 0/1/2, with an amount slider (0 retains raw strength, 1 applies full correction). The nine manual controls cover hue, chroma, neutral tint, source color retention, lightness retention, shadows, highlights, local compression and temporal stability. **Use this style’s automatic values** provides a manual starting point. Switching modes keeps manual values; turning control off preserves the original residual algorithm. Five extrapolates one inference's residual, and protection reduces the corresponding changes; it cannot promise full gain five with no artifacts on every video. Presets, List/Node sessions, PNGs and video exports share the settings. [Local validation and known limits](docs/history/reports/NR_STRENGTH_PROTECTION_EXECUTION_2026-10-05.md).

- **Rebuilt interface:** Home, Cinema, Professional List, Nodes, Colour, Export and Settings; Simplified/Traditional Chinese, English, Japanese and Korean.
- **Node editing and layered NR:** executable connections, independent NR/colour parameters, separate List/Node configurations, sessions and presets.
- **PC / Xbox streaming:** Moonlight/Sunshine-compatible PC streaming and unofficial experimental Xbox support, alongside PS5, capture cards and screen capture.
- **New export workflow:** editable ordered queue, trimming, MP4/MKV, multiple audio/embedded subtitle tracks, cancellation/retry and completion sound.
- **Enhancement and compatibility:** SF310.9.16 performance/legacy models, NVIDIA original for RTX50 and AMD lmxxf, DLSS/XeSS/FSR options, capture improvements and a persistent OBS Game Capture switch with restart confirmation. Full details are in the Release.

## Install and upgrade

Download the [Veyra 2.2.4 Setup EXE or portable ZIP](https://github.com/Likely7/Veyra-NRVideo/releases/tag/v2.2.4) for Veyra's active GPU. Run Setup, or extract the portable ZIP with Windows or 7-Zip into a new writable folder and launch **Veyra.exe**. You need one GPU package to run the application; source assets are only for rebuilding. Windows 11 x64 and DirectX 12 are required; Qt and approved runtimes are included, while GPU/capture drivers are installed separately. Backend hardware requirements vary; most local tests used an RTX 5070.

Start with effects off, check picture/sound, then enable effects individually. High resolution, layered NR and frame generation increase GPU/VRAM requirements.

**The 1.4.4 UI guide is obsolete.** Version 2.0 uses separate settings. Retain the old version for rollback; do not overwrite the new package with old `veyra.ini`, an entire `runtime_local` folder or mixed DLLs.

**Keep your settings when upgrading.** Close Veyra and run the matching Setup to update an existing installation in place. For a new installation or portable folder, copy `runtime_local/user-data-2.0.0` and custom `runtime_local/luts` from the old copy. Settings → About shows the data location for custom paths.

## Using Veyra

For recorded radio shows and podcasts, Veyra can match [prepared subtitles against local audio fingerprints](docs/RADIO_PODCAST_SUBTITLES.md).

### Sources and pages

Home offers files, capture card, PS5, PC, Xbox and screen capture. Files/images can also be dropped into the window. Move to the bottom edge to reveal navigation between Home, Cinema, Professional, Colour, Export and Settings.

**Screen capture** is for viewing video from a window or display. Choose **Continue to capture** in the notice to select a source. Mouse click-through has been removed. For PC games, older titles and emulators, see [Magpie Experimental](https://github.com/SAOG0721/Magpie).

- Cinema prioritises the picture with a floating source/transport/audio/fullscreen bar, optionally hidden in settings.
- Professional List has Picture, Frame generation, Colour, Sound and Display tabs. The order strip locates effects; bottom panels report source/output, GPU stage time and load.
- Click a file's picture to pause/resume; left/right arrows seek five seconds. Double-click or use the fullscreen button. The fullscreen top-edge bar switches Cinema/Professional; **Home** opens quick controls in fullscreen List mode, **Ctrl+L** locks controls. Shortcuts are configurable.
- Enhancement hotkeys: **Ctrl+Alt+PgDown / PgUp** next / previous preset, **Ctrl+Alt+G** cycle the frame generation multiplier (only values the current backend offers), **Ctrl+Alt+F** frame generation, **Ctrl+Alt+S** SR, **Ctrl+Alt+N** all NR layers, **Ctrl+Alt+C** compare on/off. Each change is confirmed on screen (not in recordings, replay or the virtual camera). They can be rebound in Settings → Shortcuts but not cleared; if an older custom binding already uses one of these keys, that action keeps it and the new one starts unbound until you set it. They do nothing while a text field has focus. While the keyboard and mouse are handed to a PS5 / Xbox stream only bindings on F7–F10 still reach Veyra, and none do during a PC stream (release the keyboard and mouse first). On keyboard layouts that type letters with AltGr, or with other apps that own Ctrl+Alt hotkeys, rebind them.
- Use Screenshot and the preset menu to save pictures and personal settings. No imposed built-in quality presets.

### List mode

The NR version selector offers RTX20–50 · SF310.9.16, RTX50 · NVIDIA original and RX 7000 / 9000 · AMD NR (experimental; routed to RedDuke/lmxxf by GPU) in both List and Node mode. SF defaults to performance modelB; disable Use performance model for legacyA. The control is disabled for NVIDIA original; AMD0.44 selects Small when enabled(default) and Original when disabled. Model selection is saved per layer. Lecram/oldSF-v2 settings migrate to SF. Unsupported versions remain visible but gray; switching supported versions updates the entire NR chain. AMD NR requires driver HIP 7. Video export uses at most internal 1080p inference and composites to the original output size; this is not native 4K NR and image exports retain the native model pixel budget. Version2.1.1 processes AMD native-HDR NR through an SDR-linear proxy and reconstructs the result over the HDR base ([2.1.1 details](docs/RELEASE_NOTES_2.1.1.md)). See [current runtime identities](docs/history/releases/BUILD_2.1.0.md).

Select List at the top of Professional. Enable SR, NR or RTX Video HDR as needed. Up to four NR layers have independent internal resolution, strength and parameters. The master switch disables all layers and restores their previous enabled states.

List mode's global NR protection region excludes every NR layer inside it while retaining non-NR effects, useful for HUDs/subtitles. Colour controls include basic adjustments, curves, mixer, wheels, LUTs and colour presets.

Choose a supported FG backend/multiplier and check cadence, display sync, low-queue mode and output cap. Original/enhanced comparison temporarily pauses FG; leaving it resumes FG. Submitted FPS is not physical display FPS or end-to-end latency.

### Node mode — build a processing chain

Select Nodes at the top of Professional. This is an executable chain editor:

1. Keep a valid connected path from input to output. Right-click blank canvas or choose Add node.
2. Drag an output port to an input port, or click the two ports in order. Drop a node on a wire to insert; drag it away or release with **Alt** held to disconnect.
3. Edit parameters inside nodes. NR/colour nodes have independent settings and supported positions before/after SR. Right-click to delete, duplicate or reset. A duplicate is an independent **disconnected copy** until connected.
4. **Middle-drag to pan, wheel to zoom.** Fit/auto-layout organise the graph. “Draft not running” means invalid/disconnected edits, not that every visible node executes.
5. Optical flow is shared after input; SR is a single instance. RTX Video HDR stays before final FG; select one DLSS/XeSS/FSR backend. This is not an arbitrary branching/mixing graph.
6. List and Node settings, presets and sessions are separate. Returning to List restores its settings and retains the node graph. Switching rebuilds processing and may briefly pause the picture.

**Node mode does not support offline export or List mode's global NR protection region.** Switch to List and verify its effects before exporting; graphs are not silently converted.

### Capture and streaming

PS5 / PS4 Remote Play also supports **PSN remote streaming** (browser sign-in and first connection without LAN pairing); see [docs/PSN_REMOTE_STREAMING.md](docs/PSN_REMOTE_STREAMING.md).

| Source | Setup |
|---|---|
| Capture card | Select device, resolution, rate, then a supported pixel format and audio input. Close competing apps. Match PQ/HLG/709 and Limited/Full to the signal. Magewell Pro Capture has a dedicated low-latency option. |
| PS5 | Enable Remote Play and discover/enter the console IP. Click **Get Account ID** to open the [Account ID guide](docs/PSN_ACCOUNT_ID.md) (Sony's own sign-in via [chiaki-ng](https://github.com/chiaki-ng/chiaki-ng); never paste your NPSSO cookie into a third-party site), copy the numeric or Base64 Account ID into Veyra, then enter the console’s eight-digit pairing code. Saved consoles reconnect directly. |
| PC | Install/configure Sunshine yourself; discover/add the host, PIN-pair, select app/desktop and connect. Sunshine is not bundled. |
| Xbox | Follow device-code sign-in and select a console with remote features enabled. Unofficial/experimental; account, service and console restrictions apply. |
| Screen | Select a window/display; avoid recursively capturing Veyra itself. |

For **Capture card → PS5 controller control**, pair the console first. Third-party streaming software can relay this PC's enhanced picture and forward remote input. Enable background controller forwarding and audio monitoring as needed. See the 2.0.8 update for setup and hardware limits.

Pausing capture/streaming freezes the preview while keeping the session, not the host game. Physical hardware, networks, HDR and controllers need individual validation.

### Export

Use **List mode**, confirm effects, then open Export. Add/reorder files, edit individual jobs, trim, select MP4/MKV and encoding quality, and keep all or selected audio/subtitle tracks.

Keep all skips unsupported tracks with a notice; explicitly choosing an incompatible track is an error. Pause/cancel/retry and completion sound are available. Defaults are VBR 8 Mbps and closing playback on export to free GPU resources, both adjustable. Live FG does not imply every backend supports offline FG; follow accepted export settings.

### OBS and settings

For OBS Game Capture, enable **Settings → General & appearance → OBS Game Capture compatibility**. Saved immediately: Yes restarts now; No applies next launch. Finish exports before restarting. Software UI rendering simplifies some shadows/blur; video enhancement stays on GPU. Game Capture targets **video**; use Windows 10 (1903+) Window Capture for the whole UI.

**Settings → General & appearance → Resume last source at startup** is opt-in. It restores the movie position or saved capture device, format, rate and audio selection. Startup page is configurable. Use the playback-speed button in Cinema or Professional for 1× / 1.5× / 2× / 3×; this does not speed up live capture/streams or offline exports.

**Monitoring compatibility** defaults to Auto: when RTSS (MSI Afterburner OSD) is running at launch, the interface uses software rendering and its OSD appears on the video only. If RTSS starts later, restart Veyra when prompted. Using RTSS with OBS Game Capture requires RTSS’s “Use Microsoft Detours API hooking” option for Veyra, or use OBS Window Capture.

**Settings:** select a compute GPU, optionally enable RTX50 DLSS performance mode or variable refresh, and check update status. Startup checks show a temporary banner only for a newer release. Douyin Live Companion detection uses a software interface at launch and temporarily caps requested realtime GPU priority at High while it is running, restoring the requested value afterwards.

Settings include language/scale, shortcuts, monitoring GPU, audio devices and component info. Report GPU/driver, media, effects, time and `logs/veyra-qml.log`; include a crash `.dmp` if available. Review private data before sharing.

## Limitations

RTSS compatibility was verified locally with RTSS 7.3.7 on an RTX 5070; GamePP and other overlay/hardware combinations remain unverified. Real-console Xbox long runs and console/VRR capture still need field retesting. RTX 30/40 community NR/FG, FSR 4 ML hardware, some NR TDR/VRAM-growth reports and cross-device streaming retain unresolved/unverified cases. See the Release. Community runtimes are not vendor certification or a complete official DLSS 5 integration.

## Architecture

```mermaid
flowchart TD
    UI[Qt Quick / QML pages] --> Bridge[Shared Bridge / settings / sessions / presets]
    Sources[Files / capture / PS5 / PC / Xbox / screen] --> Source[FrameSource: frames, timestamps, colour]
    Bridge --> Graph[Shared EnhanceGraph: valid chain]
    Source --> Graph
    Graph --> Effects[Multiple NR / single SR / colour / Video HDR]
    Effects --> Live[Live preview: optional final FG]
    Live --> Present[Native D3D12 video window]
    Effects --> Export[List offline export / screenshots]
    Export --> Sink[Encoding and muxing / image files]
    Bridge --> Queue[Export queue: per-job settings snapshot]
    Queue --> Export
```

QML renders UI; native D3D12 renders video. List/Nodes share the engine, disconnected drafts do not execute, and export does not record the preview window.

## Source and build

ANR host source is traceable; beta runtime files are excluded under upstream restrictions.

Developer entry: [current documentation](docs/README.md), [build and validation](docs/DEVELOPMENT.md), [UI code responsibilities](docs/ARCHITECTURE.md). Historical task notes are indexed separately.

Original code: [GPL-3.0](LICENSE) with GPL-3.0 Section 7 additional SDK linking permissions ([NOTICE.md](NOTICE.md)). The combined Chiaki streaming application is also subject to AGPL-3.0 and its OpenSSL exception (licenses/remoteplay). [Third-party notices](THIRD_PARTY_NOTICES.md), [2.2.4 corresponding source](https://github.com/Likely7/Veyra-NRVideo/releases/tag/v2.2.4-sources). Source Git excludes proprietary runtimes/models. Release manifests audit publisher files, not hash-lock user DLL replacements.

## Custom Fork Configuration

To connect VeyraMod to your own GitHub repository:

1. Add/verify your fork as `origin`:
   ```bash
   git remote add origin https://github.com/NanChen042/VeyraMod.git
   ```
2. `VEYRA_REPO_SLUG` in `CMakeLists.txt` is already set to `"NanChen042/VeyraMod"` (override with `-DVEYRA_REPO_SLUG=...` if needed).
3. Keep `VEYRA_AUTO_UPDATE=OFF` unless you publish your own signed manifests with your own Ed25519 key (`VEYRA_UPDATE_PUBLIC_KEY`).
4. When distributing binaries publicly, comply with **GPL-3.0** (and AGPL-3.0 for Chiaki Remote Play) by providing corresponding source code and preserving `LICENSE`, `THIRD_PARTY_NOTICES.md`, and `licenses/`. Do **not** bundle proprietary runtimes whose licenses forbid redistribution (such as ANR beta binaries).
