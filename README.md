> [!NOTE]
> **GPL-3.0 衍生版声明**
>
> **VeyraMod** 是基于开源项目 [Likely7/Veyra-NRVideo](https://github.com/Likely7/Veyra-NRVideo)（`v2.2.5`）与 [liusihang/Veyra-LocalizationPlus](https://github.com/liusihang/Veyra-LocalizationPlus)（GameSub 四库声纹与 GTA 6 本地化增强 HUD）修改整合的独立衍生版本（更新日期：**2026-12-11**），与上游作者无官方隶属关系。
> 本项目继续遵循 **GNU General Public License v3.0** 协议开源发布（详见 [LICENSE](LICENSE)、[NOTICE.md](NOTICE.md) 与 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)），**不提供任何担保**。
>
> **相对原版的核心定制：**
> - **品牌与配置完全隔离**：更名为 **VeyraMod**（`2.2.5.1-mod`），数据、缓存、截图、录制与开机自启键均与原版 Veyra 隔离（`%LOCALAPPDATA%\VeyraMod`、`runtime_local/user-data-veyramod`、`Pictures/VeyraMod`、`Videos/VeyraMod`），可与原版共存。
> - **自动更新指向本仓库**：通过 `CMakeLists.txt` 的 `VEYRA_REPO_SLUG="NanChen042/VeyraMod"` 自动检查本仓库新版本，不会被覆盖回原版。
> - **界面与交互深度打磨**：Liquid Glass 顶栏、无边框专业工作台、灰度抗锯齿字体、6 组主题强调色、窗口位置记忆、去除重复帧主区外置、底部平滑遥测抽屉与 `设置 → 关于`「存储占用统计 / 清理缓存 / 恢复出厂设置」。
> - **完整整合 2.2.5 底座**：保留本地视频、采集卡、屏幕捕获、游戏字幕增强（D3D12 交换链内字幕与全 HUD）、补帧丝滑（`fgSmooth`）与极度丝滑送显管线，精简无关串流/赞助/社群入口。

# VeyraMod

**VeyraMod 2.2.5.1-mod** · 基于上游 Veyra `2.2.5` 与 `Veyra-LocalizationPlus` 整合 · [项目主页](https://github.com/NanChen042/VeyraMod) · [Releases](https://github.com/NanChen042/VeyraMod/releases) · [Issues](https://github.com/NanChen042/VeyraMod/issues)

[English](README_EN.md) | 简体中文

Windows 实时视频 / 采集卡 GPU 画质增强与离线游戏字幕 HUD 工具（个人定制衍生版）。

---

## 界面预览与实机演示

<p align="center">
  <img src="docs/images/veyramod/home-light.png" alt="VeyraMod 首页（浅色纸白主题）" width="49%">
  &nbsp;
  <img src="docs/images/veyramod/home-dusk.png" alt="VeyraMod 首页（日落深靛紫主题）" width="49%">
</p>

<p align="center"><sub>浅色纸白与日落双主题首页 · Liquid Glass 悬浮顶栏 · 6 组全局强调色实时切换</sub></p>

<p align="center">
  <img src="docs/images/veyramod/pro-fg-light.png" alt="VeyraMod 专业模式（实时播放、补帧与去除重复帧）" width="100%">
</p>

<p align="center"><sub>专业模式工作台 · 实时帧率与上屏遥测 · 外置「识别 30 帧主机游戏（去除重复帧）」与 2.2.5 补帧丝滑控制</sub></p>

<p align="center">
  <img src="docs/images/veyramod/settings-look-light.png" alt="VeyraMod 设置与外观定制" width="100%">
</p>

<p align="center"><sub>无边框设置面板 · 界面配色与主题强调色 · 内置「一键导入官方运行库/四库字幕」与「存储统计/清理缓存/恢复出厂」</sub></p>

### 实机增强效果演示与 2.2.5 核心实测对比

<p align="center">
  <a href="assets/veyra-2.0.0-promo.mp4">
    <img src="assets/veyra-2.0.0-promo.webp" alt="Veyra 实时超分与补帧效果演示（点击查看高清 MP4 视频）" width="100%">
  </a>
</p>

<p align="center"><sub>实时超分与补帧动态演示（点击画面打开仓库内置高清视频 <code>assets/veyra-2.0.0-promo.mp4</code>）</sub></p>

<p align="center">
  <img src="docs/images/2.2.5/vfg-221-fgsmooth-benchmark.png" alt="Veyra 2.2.5 补帧丝滑 50ms 掉帧补位与切效停顿实测" width="49%">
  &nbsp;
  <img src="docs/images/2.2.5/hud-and-subtitle-hold-225.png" alt="Veyra 2.2.5 实时 HUD 锁定与游戏字幕防拖影重构对比" width="49%">
</p>

<p align="center"><sub>2.2.5 核心升级实测：补帧丝滑（fgSmooth）与 9–22× 切效提速（左） · 重构 HUD 锁定与字幕防拖影对比（右）</sub></p>

---

## 安装、语音包/运行库补充与升级指南

### 第一步：下载并安装（新老用户均直接用 `Setup.exe`）

| 文件 | 约大小 | 适用人群与用法 |
| --- | --- | --- |
| **`VeyraMod-<版本>-win64-Setup.exe`**（**主推**） | ~85 MB | **新用户首次安装 & 老用户升级首选**：全中文安装向导，有 D 盘默认装到 `D:\Game\VeyraMod`，自动创建桌面与开始菜单快捷方式；**老用户升级也直接双击覆盖安装，自动保留 `runtime/`、`GameSub/` 与所有个人配置**，不用折腾 `.zip` |
| **`VeyraMod-<版本>-win64-update-patch.zip`** | ~40 MB | **绿色便携版覆盖补丁**（可选）：只含主程序、QML 与着色器，供习惯手动解压覆盖的便携版用户使用 |
| **`VeyraMod-<版本>-win64-portable.zip`** | ~110 MB | **免安装绿色便携包**（可选）：解压到任意可写目录运行 `veyra_qml_ui.exe` |

---

### 第二步：首次使用按需补充运行库 / 四库字幕（三选一，只需一次）

因开源 CI 构建遵循许可与体积控制，~85 MB 安装器**不包含**闭源显卡 AI 运行库（`runtime/`）与 3 GB 完整电台语音字幕库（`GameSub/`）。**新用户按自己需要的程度三选一即可：**

- **情况 1 · 只用基础功能**（本地视频 / 采集卡基础播放 / FSR 超分 / 调色 / 普通字幕）：
  - **除了 `Setup.exe` 什么都不用多下**，装完直接用。
- **情况 2 · 要开满血 AI 补帧与画质**（NVIDIA DLSS / VFG 补帧丝滑 / NR / XeSS），**不需要** GTA 6 四库语音字幕：
  - 只需按显卡多下 **1 个标准包**，解压后用软件一键导入即可：
    - **N 卡（764 MiB）**：[Veyra-2.2.5-NVIDIA-win64-portable.zip](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-NVIDIA-win64-portable.zip)
    - **A 卡（942 MiB）**：[Veyra-2.2.5-AMD-win64-portable.zip](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-AMD-win64-portable.zip)
- **情况 3 · 全都要**（满血 AI 补帧画质 + GTA 6 电台/歌词/路人 NPC/警频完整四库中英字幕）：
  - **不用下上面的标准包**，直接按显卡下齐 **1 套双分卷（共 2 个文件）** 到同一文件夹，用 7-Zip / Bandizip 右键解压 `.zip.001` 后一键导入，一次全齐：
    - **N 卡完整四库版（2.94 GiB）**：[分卷 1 (.zip.001)](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-NVIDIA-win64-portable-RadioSub.zip.001) · [分卷 2 (.zip.002)](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-NVIDIA-win64-portable-RadioSub.zip.002)
    - **A 卡完整四库版（3.12 GiB）**：[分卷 1 (.zip.001)](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-AMD-win64-portable-RadioSub.zip.001) · [分卷 2 (.zip.002)](https://github.com/Likely7/Veyra-NRVideo/releases/download/v2.2.5/Veyra-2.2.5-AMD-win64-portable-RadioSub.zip.002)
    - *(若只需单独获取四库离线字幕包，也可前往 [`liusihang/Veyra-LocalizationPlus`](https://github.com/liusihang/Veyra-LocalizationPlus/releases/tag/localizationplus-db-2026.12.7))*

#### 导入步骤（强烈推荐一键导入，不用手动翻 `app\runtime`）
1. **软件内一键导入（最省事）**：打开 VeyraMod → **设置 → 组件与许可 → 点「选择官方目录导入…」**，直接选中刚才解压出来的官方文件夹。软件会自动识别官方 2.2.5 内部的 **`app\runtime\`**、`app\runtime_local\`（仅厂商组件）以及外层的 **`GameSub\`**，自动复制到当前安装目录并弹出重启确认框。
2. **导入完成可删临时包**：重启确认组件已加载后，刚才下载解压的官方压缩包和临时文件夹可以**直接删掉释放硬盘空间**。
3. **手动复制对照结构**（如习惯手动拷贝，注意 2.2.5 的显卡运行库藏在官方包的 **`app\runtime\`** 下而非最外层）：

```text
D:\Game\VeyraMod\
├── veyra_qml_ui.exe        ← 主程序（每次升级仅更新程序、qml、shaders 与依赖 DLL）
├── qml/
├── shaders/
├── runtime/                ← [来自官方包 app\runtime\] 闭源显卡 AI 运行库，升级保留
└── GameSub/                ← [来自官方四库包 GameSub\] 四库离线语音字幕库，升级保留
```

---

### 第三步：后续升级与缓存维护

- 软件启动后会自动检查 `NanChen042/VeyraMod` 新版本，有更新时在顶栏正下方弹出提示。
- 升级时**直接双击新版 `VeyraMod-<版本>-win64-Setup.exe`** 覆盖原目录（便携用户也可解压 `update-patch.zip` 覆盖），已导入的 `runtime/`、`GameSub/` 和所有个人配置/画质预设均会完整保留，**一辈子只需导入一次，永远不用重复下载 3 GB 语音包**。
- 可在软件内 **设置 → 关于 → 存储与重置** 一键查看缓存/配置/模型空间占用、清理本地缓存或恢复出厂设置。

---

## 最新更新 · 2.2.5.1-mod

- **界面、交互与全套 Bug 修复（2.2.5.1-mod 新增）**：
  - **软件内一键自动更新**：支持 3/4 段版本号（`2.2.5.1-mod`、`2.2.5.2-mod`、`2.2.6-mod`），检测到新版本时顶部提示条与 `设置 → 关于` 支持直接点击「立即更新 / 立即下载并更新」，内置进度条、镜像自动回退、SHA-256 校验，下载完成自动静默覆盖升级当前目录（完整保留 `runtime/` 与 `GameSub/`）并自动重启新版；
  - **GameSub 四库自动解包初始化 + 组件状态徽章**：修复官方 2.2.5 完整四库包导入后未执行 `prepare_resources` 导致无法识别 `resources.json` 的问题（导入与启动自动还原 `.zst` 警频索引）；`设置 → 组件与许可` 顶部卡片精简为 2 行，实时显示「显卡库 · 已就绪」「四库字幕 · 已就绪」状态徽章；
  - **屏幕捕获体验全面升级**：去除拦路说明弹窗一步直达窗口/显示器选择；全局清洗 `\\.\DISPLAY15 2560 x 1600 180 Hz · 2560x1600 · 180Hz` 重复路径为 `显示器 15 · 2560×1600 · 180 Hz`；在专业模式顶栏、片源菜单、极简播放条与右键菜单补齐「停止屏幕捕获 / 断开片源」「重新裁剪区域…」「还原完整画面」一键入口；可视化裁剪工具条改为顶部悬浮且可自由拖拽避让画面；
  - **修复旋转与窗口尺寸还原**：修复极简/全屏菜单「旋转画面 90°」因写入只读属性导致的静默失效；`设置 → 启动窗口大小` 切换固定尺寸立即生效；
  - **新手引导重做与遥测防闪烁**：重做引导卡片三主题自适应配色、丝滑聚光框滑动动画与单层 `Canvas` 真圆角挖洞遮罩（彻底消除高 DPI 横向黑线拼缝），并补齐 MJPEG 采集第 6 步高亮；修复专业模式静止画面下「余量 / 展开查看」「处理耗时」「负载预算」来回闪烁，并修复日落模式分段按钮滑块撞色及「播放地址」弹窗间距；
- **2.2.5 核心底座**：保留上游 2.2.5 极度丝滑送显、补帧丝滑（`fgSmooth`）、D3D12 交换链内字幕与全 HUD、VFG 去白边与 HUD/字幕防拖影重构、纯中文 `Setup.exe` 安装器（默认 `D:\Game\VeyraMod`）、自动更新与「存储占用统计/清理缓存/恢复出厂」。

[上游 Veyra 2.2.5 完整更新说明](https://github.com/Likely7/Veyra-NRVideo/releases/tag/v2.2.5) · [本地化四库上游 Veyra-LocalizationPlus](https://github.com/liusihang/Veyra-LocalizationPlus)

## 功能重点

**NR 调控：** 每层 NR 的“增强变化量 → 总变化强度”最高为 5。“画面调控”默认关闭，开启可选自动／手动。自动分别适配风格 0／1／2，新增力度滑块（0 保留原始强度，1 完整纠偏）。手动共九项：色相、色度、中性色、原图色彩保留、亮度保持、暗部、高光、局部压缩和时域稳定；“采用当前风格的自动参数”可作为手动起点。切换方式保留手动数值，关闭调控保留原始残差算法。5 是一次推理结果的残差外推，保护会降低对应变化量，不能保证所有素材在完整局部增益 5 下无失真。预设、列表／节点会话、PNG 与视频导出共用这些设置。验收与已知限制见[本轮记录](docs/history/reports/NR_STRENGTH_PROTECTION_EXECUTION_2026-10-05.md)。

- **全新界面**：首页、极简、专业列表、节点、调色、导出和设置重新组织；支持简中、繁中、English、日本語、한국어。
- **节点编辑与多层 NR**：连线编排处理顺序，NR/调色独立参数；列表与节点各自保存配置、会话和预设。
- **PC / Xbox 串流**：Moonlight/Sunshine 协议 PC 串流、非官方实验 Xbox 接入，与 PS5、采集卡、屏幕捕获共用增强。
- **导出页重做**：可编辑顺序队列、剪辑、MP4/MKV、多音轨/内嵌字幕、取消重试和完成提示音。
- **增强与兼容**：新版SF310.9.16双模型、50系NVIDIA原版与AMD lmxxf、DLSS/XeSS/FSR 补帧入口、采集优化及带重启确认的 OBS 游戏采集开关。详细新功能与修复见 Release。

## 系统要求与使用提示

1. **系统要求**：Windows 11 x64、DirectX 12；无需安装 Qt、Python 或开发 SDK，显卡/采集卡驱动需正常安装。
2. **推荐起步配置**：先确认基础画面和声音正常，再按需开启超分、NR 与补帧。游玩标准版 PS5 30 帧主机游戏时，60 帧采集推荐开「60→30（智能兼容）」+「补帧丝滑」，30 帧采集推荐开「自动识别帧率」；默认 GPU 调度为「实时」，窗口化偶发上屏帧低时切全屏即可恢复满速独立翻转。
3. **合规与开源声明**：对外分发安装包时请保留 `LICENSE`、`NOTICE.md`、`THIRD_PARTY_NOTICES.md` 与 `licenses/`，并遵守显卡厂商闭源 SDK 的再分发限制。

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
