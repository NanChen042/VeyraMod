// capture dialog: source/settings logic is owned by this component.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

DialogLayer {
    required property var legacyPicker
    signal guideRequested()
    id: captureDialog
    property bool onboardingActive: false
    property bool advancedOpen: false
    instantTransition: onboardingActive
    objectName: "capture-dialog"
    key: "capture"
    glyph: "video"
    title: qsTr("采集卡")
    sub: qsTr("选择设备与信号格式后直接连接")
    dialogWidth: 640
    dialogHeight: 642
    foot: qsTr("请关闭其他占用同一采集卡的软件")
    actions: [
        { label: captureDialog.live ? qsTr("断开") : qsTr("取消") },
        { label: qsTr("连接并开始"), primary: true, icon: "playfill" }
    ]
    onActionTriggered: label => {
        if (onboardingActive) return
        if (label === qsTr("断开")) { veyra.stopPlayback(); return }
        if (label !== qsTr("连接并开始")) { dialogHost.close(); return }
        if (veyra.startCaptureSession()) dialogHost.close()
    }
    onOpened: {
        if (captureDialog.onboardingActive) return
        veyra.refreshCaptureDevices()
        // The PS5 手柄控制 host list is the PS5 dialog's saved pairings.
        if (veyra.ps5Control.available === true) veyra.ps5Load()
    }
    function onboardingTarget(key) {
        const rows = {
            "device": videoDeviceRow,
            "resolution": resolutionRow,
            "capture-rate": captureRateRow,
            "format": pixelFormatRow,
            "input-color": inputColorRow.visible ? inputColorRow : mjpegColorNote
        }
        return key === "connect" ? { item: primaryAction }
                                 : { item: rows[key], viewport: bodyViewport }
    }
    function labelOf(list, id, fallback) { const f = list.find(x => String(x.id) === String(id)); return f ? f.label : fallback }
    readonly property bool live: veyra.captureSignalLevel !== "idle"
    readonly property bool queryLoading: veyra.captureQueryBusy && !veyra.captureQueryTimedOut
    readonly property string idleSummaryText: {
        if (veyra.captureFormatLabel.length > 0)
            return (veyra.captureDeviceLabel ? veyra.captureDeviceLabel + " · " : "") + veyra.captureFormatLabel
        const parts = []
        if (veyra.captureDeviceLabel.length > 0) parts.push(veyra.captureDeviceLabel)
        const res = labelOf(veyra.captureResolutionOptions, veyra.captureResolutionId, "")
        if (res.length > 0) parts.push(res)
        const fps = labelOf(veyra.captureFrameRateOptions, veyra.captureFrameRateId, "")
        if (fps.length > 0) parts.push(fps)
        const pix = labelOf(veyra.capturePixelOptions, veyra.capturePixelId, "")
        if (pix.length > 0) parts.push(pix)
        else if (res.length > 0 && fps.length > 0) parts.push(qsTr("待选像素格式"))
        return parts.length > 0 ? parts.join(" · ") : qsTr("请选择采集设备与信号格式")
    }
    readonly property bool pcmOnlyInput: veyra.captureAudioInputs.some(input => input.id === veyra.captureAudioChoice && input.pcmOnly === true)
    readonly property var pc: veyra.ps5Control
    readonly property var xc: veyra.xboxControl ?? ({})
    readonly property bool xboxControllerSelected: xc.available === true && (
        xc.state === "connected" || pc.available !== true || (xc.enabled === true && pc.enabled !== true))
    readonly property var controller: xboxControllerSelected ? xc : pc
    readonly property string controllerStatus: {
        switch (controller.state) {
        case "connected": return qsTr("已连接")
        case "starting": return qsTr("连接中")
        case "recovering": case "retry": return qsTr("重连中")
        case "pin": return qsTr("需要 PIN")
        case "failed": return qsTr("连接失败")
        case "nopair": return qsTr("未配对")
        case "signin": return qsTr("请先登录 Xbox 账号。")
        case "host": return qsTr("请选择 Xbox 主机。")
        case "full": case "ps5": return qsTr("主机被占用")
        default: return controller.enabled ? qsTr("待连接") : qsTr("未开启")
        }
    }

    // Unified top status + quick action strip (keeps primary CTA exclusively on footer).
    Rectangle {
        id: capturePreviewCard
        objectName: "capture-preview"
        readonly property bool showPoster: captureDialog.live || capturePoster.status === Image.Ready
        Layout.fillWidth: true
        implicitHeight: showPoster ? (180 + 42) : 42
        radius: Theme.rCard
        color: showPoster ? Theme.videoBlack : (Theme.light ? "#F4F6F9" : Theme.card2)
        border.width: 0
        clip: true
        Image {
            id: capturePoster
            objectName: "capture-preview-image"
            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
            anchors.margins: 1
            height: 180
            fillMode: Image.PreserveAspectCrop
            source: captureDialog.live ? veyra.capturePreviewUrl : ""
            visible: status === Image.Ready
        }
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 90 - height / 2
            spacing: 8
            visible: capturePreviewCard.showPoster && !capturePoster.visible
            VIcon { anchors.horizontalCenter: parent.horizontalCenter; name: "video"; size: 22; color: Theme.t3 }
            Text { renderType: Theme.textRender;
                text: captureDialog.live ? qsTr("画面在主窗口播放") : qsTr("连接后在主窗口显示画面")
                color: Theme.t3
                font.family: Theme.fontUi
                font.pixelSize: 12
            }
        }
        RowLayout {
            anchors.left: parent.left; anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 42
            anchors.leftMargin: 12; anchors.rightMargin: 8
            spacing: 8
            VTag {
                objectName: "capture-signal"
                text: captureDialog.live ? veyra.captureSignalText
                      : captureDialog.queryLoading ? qsTr("读取中")
                      : veyra.captureQueryTimedOut ? qsTr("设备查询超时")
                      : veyra.captureDeviceId.length > 0 ? qsTr("待连接")
                      : veyra.captureSignalText
                kind: veyra.captureSignalLevel === "ok" ? "ok"
                      : veyra.captureSignalLevel === "warn" || veyra.captureQueryTimedOut ? "warn" : ""
            }
            Text { renderType: Theme.textRender;
                Layout.fillWidth: true
                text: captureDialog.live
                      ? veyra.sourceSummary.replace("x", "×") + " · " + veyra.captureFps.toFixed(2) + " fps"
                        + (veyra.sourceFormatText.split(" · ").length > 2 ? " · " + veyra.sourceFormatText.split(" · ")[1] : "")
                      : captureDialog.queryLoading ? qsTr("正在读取设备与支持格式…")
                      : captureDialog.idleSummaryText
                color: Theme.t2
                font.family: Theme.fontUi
                font.pixelSize: Theme.fsSmall
                elide: Text.ElideRight
            }
            VButton {
                objectName: "capture-auto-adapt-open"
                ghost: !autoAdapt.open
                iconName: "zap"
                text: qsTr("一键适配")
                enabled: !captureDialog.onboardingActive
                onClicked: autoAdapt.open = !autoAdapt.open
            }
            VButton {
                objectName: "capture-guide-open"
                ghost: true
                icon: true
                iconName: "info"
                tip: qsTr("如何选择采集格式")
                onClicked: captureDialog.guideRequested()
            }
        }
    }
    CaptureAutoAdaptPanel {
        id: autoAdapt
        Layout.topMargin: 6
        Layout.bottomMargin: 2
    }
    Connections {
        target: dialogHost
        function onDialogChanged() {
            if (dialogHost.dialog !== "capture") {
                autoAdapt.open = false
                captureDialog.advancedOpen = false
            }
        }
    }

    DialogGroup {
        objectName: "controller-panel-capture-summary"
        visible: false // Streaming controller bar hidden in VeyraMod
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            VIcon { name: "gamepad"; size: 18; color: Theme.accent }
            Text { renderType: Theme.textRender;
                text: qsTr("手柄控制")
                font.family: Theme.fontUi
                font.pixelSize: Theme.fsBody
                font.weight: Font.DemiBold
                color: Theme.t1
            }
            VTag {
                objectName: "controller-panel-capture-status"
                Layout.fillWidth: true
                elideText: true
                text: qsTr("%1 · %2 · %3")
                    .arg(captureDialog.xboxControllerSelected ? "Xbox" : "PS5")
                    .arg((captureDialog.xboxControllerSelected ? veyra.ps5Input?.xboxKeyboardEnabled : veyra.ps5Input?.ps5KeyboardEnabled)
                        ? qsTr("键鼠映射") : qsTr("实体手柄"))
                    .arg(captureDialog.controllerStatus)
                kind: captureDialog.controller.state === "connected" ? "ok"
                    : ["pin", "failed", "nopair", "signin", "host", "full", "ps5"].indexOf(captureDialog.controller.state) >= 0 ? "warn" : ""
            }
            ControllerPanelButton {
                objectName: "controller-panel-capture-entry"
                text: qsTr("手柄映射")
                trailingIcon: "right"
                onClicked: dialogHost.openPs5Mapping(captureDialog.xboxControllerSelected)
            }
        }
        DialogNote { text: qsTr("用键盘鼠标或电脑手柄玩主机，画面仍来自采集卡。") }
    }

    DialogSection { text: qsTr("视频输入") }
    DialogGroup {
        VRow {
            id: videoDeviceRow
            label: qsTr("采集设备")
            hint: veyra.captureQueryTimedOut ? veyra.captureStatus
                  : (!captureDialog.queryLoading && veyra.captureDevices.length === 0 ? qsTr("未检测到采集设备") : "")
            RowLayout {
                spacing: 6
                VSelect {
                    objectName: "capture-device"
                    implicitWidth: 222
                    value: veyra.captureDeviceLabel
                    options: veyra.captureDevices
                    onPicked: id => veyra.captureDeviceId = id
                }
                VButton {
                    objectName: "capture-refresh"
                    icon: true
                    ghost: true
                    iconName: "refresh"
                    loading: captureDialog.queryLoading
                    enabled: !veyra.captureQueryBusy
                    tip: qsTr("刷新设备")
                    onClicked: veyra.refreshCaptureDevices()
                }
            }
        }
        // Keep a rock-steady height while formats load: hide empty "—" rows and
        // show a centered VLoading in place so the modal never stretches or jumps.
        Item {
            Layout.fillWidth: true
            implicitHeight: formatRowsCol.implicitHeight
            ColumnLayout {
                id: formatRowsCol
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 2
                opacity: captureDialog.queryLoading ? 0 : 1
                enabled: !captureDialog.queryLoading
                Behavior on opacity { NumberAnimation { duration: Theme.d(140) } }
                VRow {
                    id: resolutionRow
                    label: qsTr("分辨率")
                    VSelect {
                        objectName: "capture-resolution"
                        enabled: !veyra.captureQueryBusy
                        opacity: enabled ? 1 : 0.5
                        implicitWidth: 260
                        value: captureDialog.labelOf(veyra.captureResolutionOptions, veyra.captureResolutionId, veyra.captureResolutionOptions.length ? qsTr("请选择分辨率") : "—")
                        options: veyra.captureResolutionOptions
                        onPicked: id => veyra.captureResolutionId = id
                    }
                }
                VRow {
                    id: captureRateRow
                    label: qsTr("帧率")
                    VSelect {
                        objectName: "capture-frame-rate"
                        enabled: !veyra.captureQueryBusy && veyra.captureResolutionId.length > 0
                        opacity: enabled ? 1 : 0.5
                        implicitWidth: 260
                        value: captureDialog.labelOf(veyra.captureFrameRateOptions, veyra.captureFrameRateId, veyra.captureFrameRateOptions.length ? qsTr("请选择帧率") : "—")
                        options: veyra.captureFrameRateOptions
                        onPicked: id => veyra.captureFrameRateId = id
                    }
                }
                VRow {
                    id: pixelFormatRow
                    label: qsTr("像素格式")
                    // Never search veyra.captureFormats here: a card can list 15000+ (logs(18)).
                    hint: veyra.captureFormatCostHint
                        ? qsTr("该格式需额外解码转换（延迟更高）；建议优先选 NV12、YUY2 或 P010（HDR）")
                        : ""
                    hintColor: Theme.warn
                    VSelect {
                        objectName: "capture-format"
                        enabled: !veyra.captureQueryBusy && veyra.captureResolutionId.length > 0 && veyra.captureFrameRateId.length > 0
                        opacity: enabled ? 1 : 0.5
                        implicitWidth: 260
                        value: captureDialog.labelOf(veyra.capturePixelOptions, veyra.capturePixelId, veyra.captureResolutionId.length ? qsTr("请选择像素格式") : qsTr("请先选择分辨率"))
                        options: veyra.capturePixelOptions
                        onPicked: id => veyra.capturePixelId = id
                    }
                }
            }
            VLoading {
                anchors.centerIn: parent
                visible: captureDialog.queryLoading
                size: "md"
                text: qsTr("正在读取设备支持的格式…")
            }
        }
    }
    DialogSection { text: qsTr("音频与色彩") }
    DialogGroup {
        VRow {
            label: qsTr("音频输入")
            hint: captureDialog.pcmOnlyInput ? qsTr("请在主机上选择线性 PCM 7.1，重新连接后生效") : ""
            VSelect {
                objectName: "capture-audio"
                implicitWidth: 260
                value: captureDialog.labelOf(veyra.captureAudioInputs, veyra.captureAudioChoice, qsTr("不采集音频"))
                options: veyra.captureAudioInputs
                onPicked: id => veyra.captureAudioChoice = Number(id)
            }
        }
        VRow {
            label: qsTr("本机音频监听")
            VSwitch {
                objectName: "capture-audio-monitor"
                checked: veyra.preferences.captureAudioMonitor !== false
                onToggled: v => veyra.setPreference("captureAudioMonitor", v)
            }
        }
        VRow {
            id: inputColorRow
            visible: veyra.captureMjpegSelected !== true
            label: qsTr("输入色彩（SDR / HDR）")
            VSeg {
                objectName: "capture-color-space"
                options: [{ id: "0", label: qsTr("自动") }, { id: "1", label: "HDR · PQ" }, { id: "2", label: "HDR · HLG" }, { id: "3", label: "SDR · 709" }]
                current: String(veyra.captureColorSpace)
                onPicked: id => veyra.captureColorSpace = Number(id)
            }
        }
        DialogNote {
            id: mjpegColorNote
            visible: veyra.captureMjpegSelected === true
            text: qsTr("MJPEG 采集的输入色彩跟随码流，可在下方高级选项中调整色彩范围。")
        }
    }
    VCollapsibleSection {
        id: advancedSection
        objectName: "capture-advanced-section"
        Layout.topMargin: 4
        title: qsTr("高级选项")
        subtitle: qsTr("自定义尺寸、范围、缓冲与驱动属性")
        open: captureDialog.advancedOpen
        onOpenChanged: captureDialog.advancedOpen = open
        onToggled: isOpen => {
            if (isOpen) advancedScrollTimer.restart()
        }
        Timer {
            id: advancedScrollTimer
            interval: 120
            repeat: false
            onTriggered: {
                if (!captureDialog.advancedOpen) return
                const target = Math.min(Math.max(0, bodyViewport.contentHeight - bodyViewport.height), advancedSection.y - 12)
                if (target > bodyViewport.contentY) {
                    advancedScrollAnim.from = bodyViewport.contentY
                    advancedScrollAnim.to = target
                    advancedScrollAnim.restart()
                }
            }
        }
        NumberAnimation {
            id: advancedScrollAnim
            target: bodyViewport
            property: "contentY"
            duration: Theme.d(260)
            easing.type: Easing.OutCubic
        }
        VRow {
            label: qsTr("自定义分辨率")
            hint: qsTr("仅接受驱动尺寸范围与步进支持的值；连接时核对实际格式")
            RowLayout {
                spacing: 6
                enabled: !veyra.captureQueryBusy && veyra.captureDeviceId.length > 0
                DialogTextField { id: customCaptureResolution; objectName: "capture-custom-resolution"; implicitWidth: 140; text: "1920x1080" }
                VButton { text: qsTr("检查并选择"); onClicked: veyra.captureResolutionId = customCaptureResolution.text }
            }
        }
        VRow {
            objectName: "capture-all-rates-row"
            visible: veyra.captureHiddenFrameRates > 0
            label: qsTr("显示全部可用帧率")
            hint: qsTr("这张卡另外上报了 %1 个非常用帧率").arg(veyra.captureHiddenFrameRates)
            VSwitch {
                objectName: "capture-all-rates"
                enabled: !veyra.captureQueryBusy
                opacity: enabled ? 1 : 0.35
                checked: veyra.preferences.captureShowAllFrameRates === true
                onToggled: checked => veyra.setPreference("captureShowAllFrameRates", checked)
            }
        }
        VRow {
            label: qsTr("设备帧率 FPS")
            hint: qsTr("0 = 沿用所选格式")
            DialogTextField {
                objectName: "capture-fps"
                implicitWidth: 100
                text: String(veyra.captureRequestedFps)
                onEdited: text => veyra.captureRequestedFps = Number(text)
                onTyped: text => {
                    const n = Number(text.trim())
                    if (text.trim().length > 0 && String(n) === text.trim() && (n === 0 || (n >= 1 && n <= 1000)))
                        veyra.captureRequestedFps = n
                }
            }
        }
        VRow {
            objectName: "capture-legacy-entry"
            label: qsTr("旧版格式选择")
            hint: qsTr("查看完整原始格式列表")
            VButton {
                objectName: "capture-legacy-open"
                text: qsTr("打开旧版格式列表")
                enabled: !veyra.captureQueryBusy && veyra.captureDeviceId.length > 0
                onClicked: legacyPicker.open()
            }
        }
        VRow {
            objectName: "capture-driver-settings-row"
            visible: veyra.captureDeviceId.length > 0
            label: qsTr("驱动设置")
            hint: captureDialog.live ? qsTr("先断开采集，再配置驱动") : qsTr("打开系统驱动属性页")
            VButton {
                objectName: "capture-driver-properties"
                text: qsTr("设备属性"); ghost: true
                enabled: !veyra.captureQueryBusy && !captureDialog.live && !veyra.liveOpeningText.length
                onClicked: veyra.openCaptureDriverSettings(false)
            }
        }
        VRow {
            label: qsTr("输入范围")
            hint: qsTr("发灰选有限，过曝或死黑选完全")
            VSeg {
                objectName: "capture-color-range"
                options: [{ id: "0", label: qsTr("自动") }, { id: "1", label: qsTr("有限") }, { id: "2", label: qsTr("完全") }]
                current: String(veyra.captureColorRange)
                onPicked: id => veyra.captureColorRange = Number(id)
            }
        }
        VRow {
            label: qsTr("设备缓冲")
            hint: qsTr("自动为 2–3 帧；最小延迟最低但可能丢帧")
            VSeg {
                objectName: "capture-buffer-mode"
                options: [{ id: "0", label: qsTr("自动") }, { id: "1", label: qsTr("最小") }, { id: "2", label: qsTr("驱动默认") }]
                current: String(veyra.captureBufferMode)
                onPicked: id => veyra.captureBufferMode = Number(id)
            }
        }
        VRow {
            label: qsTr("转为 SDR 显示")
            hint: qsTr("收到 HDR 也按 SDR 预览，立即生效")
            VSwitch {
                objectName: "capture-force-sdr"
                checked: veyra.captureForceSdr
                onToggled: checked => veyra.captureForceSdr = checked
            }
        }
        VRow {
            label: qsTr("画面上下翻转")
            hint: qsTr("采集画面倒置时开启，立即生效")
            VSwitch {
                objectName: "capture-flip-vertical"
                checked: veyra.captureFlipVertical
                onToggled: checked => veyra.captureFlipVertical = checked
            }
        }
        VRow {
            visible: veyra.captureAudioLayouts.length > 0
            label: qsTr("PCM 输入声道")
            hint: qsTr("选择与主机一致的声道布局，重连后生效")
            VSeg {
                objectName: "capture-audio-pcm-layout"
                options: veyra.captureAudioLayouts
                current: String(veyra.captureAudioChannels)
                onPicked: id => veyra.captureAudioChannels = Number(id)
            }
        }
        VRow {
            label: qsTr("Veyra 虚拟扬声器")
            hint: veyra.captureVirtualAudioBusy ? qsTr("正在处理 VB-CABLE 安装器…")
                : veyra.captureVirtualAudioInstalled ? qsTr("已检测到 VB-CABLE · 用于转接 Windows 侦听")
                : qsTr("可选 · 采集卡直采无声时使用")
            RowLayout {
                spacing: 6
                VButton {
                    objectName: "capture-virtual-audio-setup"
                    text: veyra.captureVirtualAudioInstalled ? qsTr("已安装") : qsTr("安装…")
                    ghost: true
                    enabled: !veyra.captureVirtualAudioBusy && !veyra.captureVirtualAudioInstalled
                    onClicked: virtualAudioGuide.showFor(1)
                }
                VButton {
                    objectName: "capture-virtual-audio-instructions"
                    text: qsTr("使用说明")
                    ghost: true
                    enabled: !veyra.captureVirtualAudioBusy
                    onClicked: virtualAudioGuide.showFor(0)
                }
                VButton {
                    objectName: "capture-virtual-audio-remove"
                    visible: veyra.captureVirtualAudioInstalled
                    text: qsTr("卸载…")
                    ghost: true
                    enabled: !veyra.captureVirtualAudioBusy
                    onClicked: virtualAudioGuide.showFor(2)
                }
            }
        }
        VRow {
            visible: !captureDialog.pcmOnlyInput && veyra.captureAudioChannels === 0
            label: qsTr("Dolby / DTS 位流")
            VSeg {
                objectName: "capture-audio-ingress"
                options: [{ id: "0", label: qsTr("自动") }, { id: "1", label: qsTr("强制 PCM") }, { id: "2", label: qsTr("位流优先") }]
                current: String(veyra.captureAudioIngress)
                onPicked: id => veyra.captureAudioIngress = Number(id)
            }
        }
    }
    VConfirm {
        id: virtualAudioGuide
        parent: captureDialog.dialogHost
        objectName: "capture-virtual-audio-confirm"
        cardWidth: 510
        property int operation: 0
        property bool disconnectRequested: false
        readonly property bool removalBlocked: shown && operation === 2 && veyra.captureVirtualAudioRemovalBlocked
        function showFor(value) {
            operation = value
            disconnectRequested = false
            open()
        }
        title: operation === 2 ? qsTr("卸载 Veyra 虚拟扬声器")
            : operation === 1 ? qsTr("安装 Veyra 虚拟扬声器") : qsTr("Veyra 虚拟扬声器使用说明")
        text: operation === 2
            ? qsTr("先在 Windows 中关闭采集卡的“侦听此设备”，或把目标改回原设备。确认后打开 VB-Audio 安装器，选择 Remove Driver 并按提示重启。其他使用 VB-CABLE 的软件也会失去这条音频通路。")
            : qsTr("此功能使用 VB-Audio 的 VB-CABLE（捐赠软件），可从内置安装包离线安装。首次安装需管理员确认，完成后按提示重启。\n\n1. 在 Windows“录制”里打开采集卡音频的属性，勾选“侦听此设备”，播放目标选 CABLE Input。如果已改名，请选择改后的名称。")
        acceptText: operation === 2 ? qsTr("确认卸载") : operation === 1 ? qsTr("确认安装") : qsTr("完成")
        acceptEnabled: !veyra.captureVirtualAudioBusy && !removalBlocked
        onAccepted: { if (operation !== 0) veyra.setupCaptureVirtualAudio(operation === 2) }
        Connections {
            target: captureDialog.dialogHost
            function onDialogChanged() { if (!captureDialog.shown) virtualAudioGuide.close() }
        }
        RowLayout {
            Layout.fillWidth: true
            VButton {
                objectName: "capture-virtual-audio-windows-listen"
                text: qsTr("打开 Windows 录制设置")
                ghost: true
                onClicked: veyra.openCaptureWindowsListen()
            }
            VButton {
                text: qsTr("VB-Audio 官网")
                ghost: true
                onClicked: veyra.openCaptureVirtualAudioVendor()
            }
        }
        RowLayout {
            visible: virtualAudioGuide.removalBlocked
            Layout.fillWidth: true
            Text { renderType: Theme.textRender;
                Layout.fillWidth: true
                text: qsTr("请先断开采集并等待连接结束")
                color: Theme.t2
                font.family: Theme.fontUi
                font.pixelSize: Theme.fsBody
                wrapMode: Text.WordWrap
            }
            VButton {
                objectName: "capture-virtual-audio-disconnect"
                visible: captureDialog.live
                text: qsTr("断开采集")
                ghost: true
                enabled: !virtualAudioGuide.disconnectRequested
                onClicked: {
                    virtualAudioGuide.disconnectRequested = true
                    veyra.stopPlayback()
                }
            }
        }
        Text { renderType: Theme.textRender;
            objectName: "capture-virtual-audio-follow-up"
            visible: virtualAudioGuide.operation !== 2
            Layout.fillWidth: true
            text: qsTr("2. 回到 Veyra，在“音频输入”选“Veyra 虚拟扬声器”，再连接采集。音频输出选真实耳机或音箱，即可使用音画同步。\n\n可选改名：在 Windows 声音的“播放”页打开 CABLE Input 的属性，在“常规”里改成“Veyra 采集音频”。")
            color: Theme.t2
            font.family: Theme.fontUi
            font.pixelSize: Theme.fsBody
            wrapMode: Text.WordWrap
            lineHeight: 1.3
        }
    }
    DialogNote {
        visible: !veyra.captureQueryBusy && veyra.captureStatus.length > 0 && !veyra.captureQueryTimedOut
                 && veyra.captureStatus.indexOf("先选择分辨率") < 0
        text: veyra.captureStatus
    }
}
