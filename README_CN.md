> [!NOTE]
> **GPL-3.0 衍生版声明**
>
> **VeyraMod** 是基于开源项目 [Likely7/Veyra-NRVideo](https://github.com/Likely7/Veyra-NRVideo)（`v2.2.4`）与 [liusihang/Veyra-LocalizationPlus](https://github.com/liusihang/Veyra-LocalizationPlus)（GameSub 四库声纹与 GTA 6 本地化增强 HUD）修改整合的独立衍生版本（修改日期：**2026-12-07**），与上游作者无官方隶属关系。
> 本项目继续遵循 **GNU General Public License v3.0** 协议开源发布（详见 [LICENSE](LICENSE) 与 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)），**不提供任何担保**。
>
> **相对原版的核心调整：**
> - 品牌与配置隔离：更名为 **VeyraMod**（`2.2.4-mod`），数据、缓存、截图、录制与开机自启键均与原版 Veyra 隔离（`%LOCALAPPDATA%\VeyraMod`、`runtime_local/user-data-veyramod`、`Pictures/VeyraMod`、`Videos/VeyraMod`）。
> - 关闭官方自动更新：默认关闭启动自动检查更新并移除官方更新源与公钥，避免更新后被覆盖回原版；已在 `CMakeLists.txt` 中将 `VEYRA_REPO_SLUG` 指向 `NanChen042/VeyraMod`。
> - 清理上游外链：移除界面与文档中的原作者赞助、社交媒体、交流群等入口。
> - 整合 **Veyra-LocalizationPlus**（C++ 声纹检索引擎、电台/歌曲/路人/警用四库支持、GTA 6 原生风 HUD 与在线字幕库更新），并精简了 PS5/Xbox/PC 串流、美颜和节点模式入口，默认启动窗口调整为 `1100 × 700`。
- 问题修复：修复 `CaptureAutoAdaptPanel.qml` 切换多采集卡时 `ReferenceError: panel is not defined` 报错；在采集卡音频因权限失败（`0x80004005`）时补充 Windows 麦克风隐私权限提示（v2.2.4 上游已修复无限重连死循环）。

# VeyraMod

**VeyraMod 2.2.4-mod** · 基于上游 Veyra `2.2.4` 修改 · [项目主页](https://github.com/NanChen042/VeyraMod) · [Releases](https://github.com/NanChen042/VeyraMod/releases) · [Issues](https://github.com/NanChen042/VeyraMod/issues)

[English](README.md) | 简体中文

Windows 视频、图片、采集卡与串流增强工具（个人定制衍生版）。在同一处理链组合超分辨率、NR 画面增强、调色、RTX Video HDR 与补帧。

---

## 个人仓库与发布配置

1. 本地已将你的 GitHub 仓库绑定为 `origin`（上游仓库保留为 `upstream`）：
   ```powershell
   git remote -v
   # origin   https://github.com/NanChen042/VeyraMod.git
   # upstream https://github.com/Likely7/Veyra-NRVideo.git
   ```
2. [CMakeLists.txt](CMakeLists.txt) 中已默认配置 `VEYRA_REPO_SLUG="NanChen042/VeyraMod"`（如需修改可编辑该项或通过 `-DVEYRA_REPO_SLUG=...` 覆盖）。
3. 如需对外发布二进制安装包，请遵守 **GPL-3.0**（含 Chiaki 串流时同时适用 **AGPL-3.0**）提供对应版本完整源码，保留 `LICENSE`、`THIRD_PARTY_NOTICES.md` 与 `licenses/`，并遵守显卡厂商 SDK 的再分发限制（勿打包禁止再分发的 ANR Beta 运行库）。

## 最新更新 · 2.2.4

- 重构 60/120/144/180 Hz 固定刷新补帧节奏（`DisplayLockedPacing`），界面同屏展示提交帧、真实 DXGI 上屏帧与跨屏 200 ms 真实上屏 1% Low，并修复性能充足时的假性调度降档。
- 统一 NVIDIA 与 AMD 性能优先 VFG（DirectML + HLSL 默认开启），含 Flash-LDS 融合 `FGX_Medium` 着色器。
- 新增与修复 PS5/Xbox 串流及手柄（PS5 自适应扳机自动上下车、Xbox WebView2 V2 与采集卡纯控制修复）、GameSub 音频指纹字幕、Dolby Vision/HDR、Intel Arc FSR4、AMD NR、OBS 虚拟摄像头、CLI/IPC 与 10 语完整词表。

[查看完整更新](https://github.com/Likely7/Veyra-NRVideo/releases/tag/v2.2.4) · [2.2.3 历史发行](https://github.com/Likely7/Veyra-NRVideo/releases/tag/v2.2.3)

## 功能重点

**NR 调控：** 每层 NR 的“增强变化量 → 总变化强度”最高为 5。“画面调控”默认关闭，开启可选自动／手动。自动分别适配风格 0／1／2，新增力度滑块（0 保留原始强度，1 完整纠偏）。手动共九项：色相、色度、中性色、原图色彩保留、亮度保持、暗部、高光、局部压缩和时域稳定；“采用当前风格的自动参数”可作为手动起点。切换方式保留手动数值，关闭调控保留原始残差算法。5 是一次推理结果的残差外推，保护会降低对应变化量，不能保证所有素材在完整局部增益 5 下无失真。预设、列表／节点会话、PNG 与视频导出共用这些设置。验收与已知限制见[本轮记录](docs/history/reports/NR_STRENGTH_PROTECTION_EXECUTION_2026-10-05.md)。

- **全新界面**：首页、极简、专业列表、节点、调色、导出和设置重新组织；支持简中、繁中、English、日本語、한국어。
- **节点编辑与多层 NR**：连线编排处理顺序，NR/调色独立参数；列表与节点各自保存配置、会话和预设。
- **PC / Xbox 串流**：Moonlight/Sunshine 协议 PC 串流、非官方实验 Xbox 接入，与 PS5、采集卡、屏幕捕获共用增强。
- **导出页重做**：可编辑顺序队列、剪辑、MP4/MKV、多音轨/内嵌字幕、取消重试和完成提示音。
- **增强与兼容**：新版SF310.9.16双模型、50系NVIDIA原版与AMD lmxxf、DLSS/XeSS/FSR 补帧入口、采集优化及带重启确认的 OBS 游戏采集开关。详细新功能与修复见 Release。

## 下载、启动与升级

1. 按 Veyra 实际使用的显卡下载 [2.2.4 安装器或便携 ZIP](https://github.com/Likely7/Veyra-NRVideo/releases/tag/v2.2.4)。安装版直接运行安装器，便携版用 Windows 或 7-Zip 完整解压到可写的新目录，运行根目录的 **Veyra.exe**。运行只需一个显卡包，源码包仅供重编译。
2. Windows 11 x64、DirectX 12；无需安装 Qt、Python 或开发 SDK。显卡/采集卡驱动仍需安装。后端各有硬件要求，主要实测显卡为 RTX 5070。
3. 先关闭效果确认基础画面和声音，再逐项开启。8K、多层 NR 和补帧会增加显存与处理时间，不保证所有组合实时运行。
4. **1.4.4 教程不再适用。** 2.0 使用独立配置目录，保留旧版用于回退；不要直接复制旧 `veyra.ini`、整个 `runtime_local` 或混装 DLL 覆盖新版。

**升级并保留设置。** 退出 Veyra 后，同分版安装器可以在原目录覆盖。更换目录或从旧便携版迁移时，复制旧版的 `runtime_local/user-data-2.0.0` 和自定义 `runtime_local/luts` 到新的 `runtime_local`。自定义数据路径以「设置 → 关于」显示为准。

## 新版操作

### 片源与页面

首页选择 **打开视频、采集卡、PS5 串流、PC 串流、Xbox 串流、屏幕捕获**；本地视频/图片也可拖入。底部导航切换首页、极简、专业、调色、导出和设置；隐藏时移到下沿唤出。

- **极简**以画面为主，悬浮条控制片源、进度、音量和全屏，可在设置中隐藏。
- **专业列表**右侧为画质、补帧、色彩、声音、显示；顶部处理顺序可定位设置，底部显示输入/输出、GPU 耗时和负载。
- 文件画面点击暂停/继续，左右键跳转 5 秒；双击或点按钮切全屏。全屏移到顶沿可切换极简/专业，列表全屏按 **Home** 打开快速调节，**Ctrl+L** 锁定控制条。快捷键可在设置修改。
- 增强快捷键：**Ctrl+Alt+PgDown / PgUp** 下一个 / 上一个预设，**Ctrl+Alt+G** 切换补帧倍率（只在当前后端支持的倍率间切换），**Ctrl+Alt+F** 补帧开关，**Ctrl+Alt+S** 超分开关，**Ctrl+Alt+N** 全部 NR 层开关，**Ctrl+Alt+C** 画面对比开关。每次切换都有画面提示（不进入录制、即时回放和虚拟摄像机）。可在「设置 → 快捷键」重新绑定，但不能清空；如果旧的自定义绑定已占用其中某个按键，原操作保留该键，新操作暂不绑定，需在设置中指定。文本框输入时不生效。键鼠交给 PS5 / Xbox 串流时只有绑定到 F7–F10 的才生效，交给 PC 串流时不生效（请先释放键鼠）；使用 AltGr 输入字母的键盘布局或其他占用 Ctrl+Alt 热键的软件时，请改绑。
- 顶部 **截图** 保存处理画面；预设菜单保存、管理、导入自己的配置，不强加内置画质预设。

### 列表模式

列表与节点的 **NR 版本** 可选RTX20–50 · SF310.9.16、RTX50 · NVIDIA原版、RX 7000 / 9000 · AMD NR（实验，按显卡路由RedDuke／lmxxf）。SF默认性能模型B，关闭“启用性能优化版”使用旧模型A；原版开关置灰，AMD默认开启时用Small、关闭用原模型，各层选择可保存。旧Lecram/SF-v2设置迁移至新版SF。不支持的版本保留置灰，支持的版本切换时全 NR 链同步。AMD NR需要驱动HIP 7；视频最高内部1080p推理并合成原尺寸输出，不等于原生4K NR；图片保持原尺寸模型预算。2.1.1通过SDR线性代理进行AMD原生HDR NR，再将结果还原至HDR基底（[本版说明](docs/RELEASE_NOTES_2.1.1.md)）。[本版运行组件身份](docs/history/releases/BUILD_2.1.0.md)。

顶部选 **列表**，按需开启超分、NR、RTX Video HDR。NR 最多四层，独立调整内部尺寸、强度等参数；总开关关闭全部 NR，重开恢复各层原状态。

列表的 **NR 全局保护区域**排除区域内全部 NR 层效果，保留非 NR 处理结果，可用于 HUD/字幕。调色页提供基础调整、曲线、混色器、色轮、LUT 与颜色预设。

补帧页选可用后端/倍率，并核对内容节奏、显示同步、低延迟队列、输出上限。原画/增强对比期间补帧暂停，退出恢复。提交 FPS 不等于物理屏幕显示帧数或端到端延迟。

### 节点模式：编排自己的处理链

专业页顶部选 **节点**。这是实际执行的处理链，不只是示意图。

1. 从输入到输出保持有效连接。空白处右键或点 **添加节点**。
2. 拖动输出端口到输入端口，或依次点击两端。节点拖到线上可插入；拖离主链或按住 **Alt** 松手可断开。
3. 在节点内直接调参数，NR/调色可独立设置、按允许顺序放在超分前后。右键可删除、复制、重置；复制产生独立的**未连接副本**，接入前不运行。
4. **中键平移、滚轮缩放**；适配视图/自动排列整理布局。“草稿未运行”表示编辑链未连通或不合法，不代表所有可见节点都生效。
5. 光流在输入后计算并共享，超分为单实例；RTX Video HDR 在补帧前，补帧固定末端，DLSS/XeSS/FSR 选一个后端。不是任意分支混合图。
6. 列表和节点分别保存参数、预设、会话。切回列表恢复原列表配置，节点链保留；切换重建处理链，可能短暂停顿。

**节点模式不支持离线导出，也没有列表的 NR 全局保护区域。** 导出前切回列表并确认效果，不会自动转换节点链。

### 采集与串流

| 来源 | 操作要点 |
|---|---|
| 采集卡 | 选设备、分辨率、帧率，再选支持的像素格式和音频输入；关闭其他程序占用。PQ/HLG/709、Limited/Full 匹配实际信号。美乐威 Pro Capture 有专用低延迟选项。 |
| PS5 | 主机启用远程游玩，搜索或手填 IP；点击“获取 Account ID”打开 [Account ID 指南](docs/PSN_ACCOUNT_ID.md)（通过 [chiaki-ng](https://github.com/chiaki-ng/chiaki-ng) 使用索尼官方登录；切勿在第三方网站粘贴 NPSSO cookie），将数字 ID 或 Base64 ID 填入软件，再输入主机八位配对码。已保存主机可直接重连。 |
| PC | 主机自行安装配置 Sunshine；Veyra 发现/添加主机、PIN 配对、选应用或桌面连接。Sunshine 不随包安装。 |
| Xbox | 按设备码流程登录，选开启远程功能的主机。非官方实验功能，服务、账号与主机限制可能影响连接。 |
| 屏幕 | 选窗口/显示器，避免捕获 Veyra 自身形成递归。 |

**屏幕捕获**现在用于观看视频。点击入口后选择「继续普通采集」，即可选用窗口或显示器。屏幕捕获的鼠标穿透已移除。PC 游戏、老游戏和模拟器推荐使用 [Magpie Experimental](https://github.com/SAOG0721/Magpie)。

**采集卡 → PS5手柄控制**：先配对主机；搭配第三方远程软件可将本机增强画面再串流、接收远端手柄输入，按需开启后台转发和音频监听。详细步骤与设备边界见2.0.8更新说明。

暂停采集/串流冻结预览并保留会话，不会暂停主机游戏。实卡、网络、HDR、手柄需按设备验证。

### 导出

切到**列表**确认效果，再打开导出页。添加文件后可排序、逐项修改、设置剪辑、MP4/MKV 与编码质量；音轨/内嵌字幕可保留全部或指定。

“保留全部”遇到封装不支持的轨道会跳过并提示；明确指定不支持轨道则报错。可暂停、取消重试，完成可响铃。默认 VBR 8 Mbps、导出时关闭当前播放以释放 GPU，可修改。实时补帧不代表所有后端支持离线补帧，以导出页接受的配置为准。

### OBS 与设置

OBS 游戏采集前，开启 **设置 → 通用与外观 → OBS 游戏采集兼容**。立即保存，选“是”重启生效，“否”下次生效；导出时需等任务结束。兼容模式 UI 软件绘制，部分阴影/模糊简化，视频增强仍用 GPU。游戏采集抓**视频**；录完整界面用 Windows 10 (1903+) 窗口采集。

**设置 → 通用与外观 → 启动后自动继续上次内容** 可选开启，恢复视频及进度，或采集卡设备、格式、帧率与音频配置；启动页面可选择极简或专业。双页面播放栏的倍速按钮可选 1× / 1.5× / 2× / 3×，不改变采集/串流和离线导出的速度。

**监控软件兼容** 默认“自动”：启动时检测到小飞机 RTSS，界面软件绘制，OSD 只显示在视频上。RTSS 后启动时按提示重启 Veyra。与 OBS 游戏采集同开，在 RTSS 给 Veyra 开启 “Use Microsoft Detours API hooking”，或改用 OBS 窗口采集。

**设置**支持选择运算 GPU、RTX50可选DLSS性能模式及可变刷新。每次启动后台检查更新，仅有新版时短暂顶部提示。检测到抖音直播伴侣时启动采用软件界面，运行期间把请求的实时GPU优先级暂限为高，伴侣退出后恢复请求值。

设置还包含语言/缩放、快捷键、GPU 监控显卡、音频设备、组件信息。反馈附显卡/驱动、素材、效果组合、发生时间及 `logs/veyra-qml.log`，崩溃附 `.dmp`；分享前检查私人信息。

## 已知边界

RTSS 7.3.7 在本机 RTX 5070 已验证兼容，游戏加加及其他叠加层/显卡组合尚未验证。真实 Xbox 长时间串流、主机经 VRR 采集卡输入仍待现场复测。RTX 30/40 社区 NR/补帧、FSR 4 ML 实卡、部分 NR TDR/显存增长与跨设备串流仍有未验证或未解决项，详见 Release。社区运行库不代表厂商认证或完整官方 DLSS 5 集成。

## 架构

```mermaid
flowchart TD
    UI[Qt Quick / QML 页面] --> Bridge[共享 Bridge / 配置 / 会话 / 预设]
    Sources[文件 / 采集卡 / PS5 / PC / Xbox / 屏幕] --> Source[FrameSource：帧、时间戳、色彩]
    Bridge --> Graph[共享 EnhanceGraph：有效处理链]
    Source --> Graph
    Graph --> Effects[多 NR / 单 SR / 调色 / Video HDR]
    Effects --> Live[实时预览：可选末端补帧]
    Live --> Present[原生 D3D12 视频窗口]
    Effects --> Export[列表离线导出 / 截图]
    Export --> Sink[编码封装 / 图片保存]
    Bridge --> Queue[导出队列：每任务配置快照]
    Queue --> Export
```

QML 管界面，视频由原生 D3D12 呈现。列表/节点共用引擎，未连接草稿不运行；导出不是录制预览窗口。

## 开源与构建

ANR 自写适配源码可追溯，公开包继续遵守上游 Beta 运行组件的再分发限制。

开发从[当前文档入口](docs/README.md)开始：[构建与验证](docs/DEVELOPMENT.md)、[界面代码职责](docs/ARCHITECTURE.md)。历史任务记录已单独归档。

[RX 7000 实验 NR 接入](docs/AMD_RDNA3_NR_PLAN_2026-10-29.md)支持 Small / Original 与内部百分比，保留 RX 9000 和 NVIDIA 路径。本地协议和界面回归已完成，RX 7000 实卡推理尚待验收。

Veyra 原有代码采用 [GPL-3.0](LICENSE) 并附 GPL-3.0 第 7 条 SDK 链接附加许可（见 [NOTICE.md](NOTICE.md)）；含 Chiaki 串流的组合程序同时适用 AGPL-3.0 与上游 OpenSSL 例外（见 licenses/remoteplay）。[第三方来源与许可](THIRD_PARTY_NOTICES.md)、[2.2.4 对应源码](https://github.com/Likely7/Veyra-NRVideo/releases/tag/v2.2.4-sources)。源码与运行库/模型分离；Release manifest 用于发行审计，不用哈希锁阻止用户替换 DLL。

## 许可与致谢

- 上游原项目：[Likely7/Veyra-NRVideo](https://github.com/Likely7/Veyra-NRVideo) · [liusihang/Veyra-LocalizationPlus](https://github.com/liusihang/Veyra-LocalizationPlus)
- 开源协议：[GNU GPL v3.0](LICENSE)（完整第三方组件许可见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) 与 [licenses/](licenses/)）
