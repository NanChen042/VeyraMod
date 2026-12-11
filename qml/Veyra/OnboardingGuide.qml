import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

Popup {
    id: guide
    objectName: "onboarding-guide"
    required property var targetFor
    signal stepRequested(var step)

    width: parent ? parent.width : 0
    height: parent ? parent.height : 0
    padding: 0
    modal: true
    dim: false
    focus: true
    closePolicy: Popup.NoAutoClose
    popupType: Popup.Item
    background: null

    property int stepIndex: -1
    readonly property var step: steps[stepIndex]
    property rect spotlight: Qt.rect(0, 0, 0, 0)
    property bool animateMotion: false
    readonly property var steps: [
        { target: "capture", title: qsTr("从采集卡开始"),
          detail: qsTr("在首页打开「采集卡」，进入 HDMI 画面的采集设置。") },
        { target: "device", title: qsTr("选择你接入的采集卡"),
          detail: qsTr("在「视频输入设备」里选你实际连接的采集卡。选定后会读取它支持的采集档位。") },
        { target: "resolution", title: qsTr("选择采集分辨率"),
          detail: qsTr("从这张采集卡列出的分辨率里选你要用的那一档。帧率列表会随这项选择更新。") },
        { target: "capture-rate", title: qsTr("采集帧率优先选 60 FPS"),
          detail: qsTr("如果设备提供 60 FPS，优先选它。59.94 FPS 也是常见的近 60 档。游戏本身跑 30 FPS，也可以按 60 FPS 采集。") },
        { target: "format", title: qsTr("选择采集格式"),
          detail: qsTr("「像素格式」会列出当前分辨率和帧率下可以用的选项，常见格式区别如下：") },
        { target: "input-color", title: qsTr("设置输入色彩"),
          detail: qsTr("主机正在输出 HDR10 时，选 P010、Y210 或 P210，再把这里设为「HDR · PQ」。NV12、YUY2 和 RGB24 走「SDR · 709」。修改后重新连接才生效。") },
        { target: "connect", title: qsTr("连接并开始采集"),
          detail: qsTr("选好设备和格式后，在这里连接。先确认预览有画面、采集帧率符合预期，再看专业模式里的增强选项。") },
        { tab: "quality", target: "sr", title: qsTr("超分辨率在这里"),
          detail: qsTr("需要改变输出尺寸时，在「超分辨率」里选择算法和目标尺寸。") },
        { tab: "quality", target: "nr", title: qsTr("DLSS 5 神经渲染（NR）"),
          detail: qsTr("在「NR 画面增强」里添加一层。Veyra 对已采集的画面使用实验性神经渲染，增强光照、材质和视觉细节。") },
        { tab: "quality", target: "hdr", title: qsTr("SDR 转 HDR 在这里"),
          detail: qsTr("想把 SDR 画面转换为 HDR，可以在支持的显卡和 HDR 显示器上试用 RTX Video HDR。") },
        { tab: "fg", target: "fg", title: qsTr("补帧在这里设置"),
          detail: qsTr("切到「补帧」，在这里选算法、倍率和档位。倍率决定每组原始画面之间生成多少帧。") },
        { tab: "fg", target: "dedup", title: qsTr("打开自动去重"),
          detail: qsTr("在「补帧」里打开「识别 30 帧主机游戏（去除重复帧）」，按游戏类型选「固定 60→30」「智能兼容」或「自动识别帧率」，跳过重复帧后再生成中间帧。") },
        { tab: "quality", target: "timing", title: qsTr("最后看帧率和耗时"),
          detail: qsTr("对照输入帧率、输出帧率和 GPU 耗时，看看设置能否稳定运行。全屏按 Home 可以看详细耗时。") }
    ]

    function start() {
        if (visible) return
        animateMotion = false
        spotlight = Qt.rect(0, 0, 0, 0)
        open()
        goTo(0)
    }
    function goTo(index) {
        if (index < 0) return
        if (index >= steps.length) { close(); return }
        if (index === 0 && previousButton.activeFocus) nextButton.forceActiveFocus()
        const hadSpotlight = spotlight.width > 0 && spotlight.height > 0
        animateMotion = hadSpotlight && !Theme.reduced
        stepIndex = index
        copyScroll.cancelFlick()
        copyScroll.contentY = copyScroll.originY
        stepRequested(step)
        if (!Theme.reduced) stepContentAnim.restart()
        Qt.callLater(updateSpotlight)
    }
    onOpened: {
        if (!Theme.reduced) openAnim.restart()
        else pane.opacity = 1
        nextButton.forceActiveFocus()
    }
    onClosed: {
        stepIndex = -1
        animateMotion = false
        spotlight = Qt.rect(0, 0, 0, 0)
    }

    function intersect(a, b) {
        const left = Math.max(a.x, b.x)
        const top = Math.max(a.y, b.y)
        const right = Math.min(a.x + a.width, b.x + b.width)
        const bottom = Math.min(a.y + a.height, b.y + b.height)
        return Qt.rect(left, top, Math.max(0, right - left), Math.max(0, bottom - top))
    }

    function updateSpotlight() {
        if (!visible || !step) return
        const anchor = targetFor(step.target)
        const item = anchor ? anchor.item : null
        if (!item || !item.visible || item.width <= 0 || item.height <= 0) {
            if (spotlight.width > 0) spotlight = Qt.rect(0, 0, 0, 0)
            return
        }

        const viewport = anchor.viewport
        if (viewport && viewport.height > 0) {
            const row = item.mapToItem(viewport, 0, 0, item.width, item.height)
            const margin = Math.min(12, Math.max(0, (viewport.height - row.height) / 2))
            if (row.y < margin - 0.5 || row.y + row.height > viewport.height - margin + 0.5) {
                const offset = row.y - Math.max(0, (viewport.height - row.height) / 2)
                const maxY = viewport.originY + Math.max(0, viewport.contentHeight - viewport.height)
                const desiredY = Math.max(viewport.originY, Math.min(maxY, viewport.contentY + offset))
                if (Math.abs(viewport.contentY - desiredY) > 0.5) viewport.contentY = desiredY
            }
        }

        const padX = 12
        const padY = 6
        const bounds = item.mapToItem(pane, -padX, -padY, item.width + padX * 2, item.height + padY * 2)
        let rect = intersect(bounds, Qt.rect(6, 6, Math.max(0, width - 12), Math.max(0, height - 12)))
        for (let ancestor = item.parent; ancestor && rect.width > 0 && rect.height > 0; ancestor = ancestor.parent) {
            if (ancestor.clip) {
                const a = ancestor.mapToItem(pane, -padX, -2, ancestor.width + padX * 2, ancestor.height + 4)
                rect = intersect(rect, a)
            }
        }
        if (rect.x !== spotlight.x || rect.y !== spotlight.y ||
            rect.width !== spotlight.width || rect.height !== spotlight.height) {
            const wasEmpty = spotlight.width <= 0 || spotlight.height <= 0
            spotlight = rect
            if (wasEmpty && rect.width > 0 && !Theme.reduced) {
                Qt.callLater(() => { if (guide.visible) guide.animateMotion = true })
            }
        }
    }

    // The walkthrough also follows late layouts, animated accordion bodies,
    // and rows that move as an existing capture source reports new properties.
    Timer { interval: 16; running: guide.visible; repeat: true; onTriggered: guide.updateSpotlight() }

    function tipPlacement() {
        const edge = 12
        const gap = 12
        const idealWidth = Math.min(384, Math.max(1, width - 2 * edge))
        const wholeHeight = Math.max(1, height - 2 * edge)
        const hole = spotlight
        if (hole.width <= 0 || hole.height <= 0)
            return { x: (width - idealWidth) / 2, centerY: height / 2, width: idealWidth, limit: wholeHeight }

        const roomLeft = hole.x - edge - gap
        const roomRight = width - hole.x - hole.width - edge - gap
        const sideWidth = Math.max(roomLeft, roomRight)
        if (sideWidth >= Math.min(300, idealWidth)) {
            const panelWidth = Math.min(idealWidth, sideWidth)
            const x = roomRight >= roomLeft ? hole.x + hole.width + gap : hole.x - gap - panelWidth
            return { x: x, centerY: hole.y + hole.height / 2, width: panelWidth, limit: wholeHeight }
        }

        const stackedWidth = Math.min(520, width - 2 * edge)
        const x = Math.max(edge, Math.min(width - edge - stackedWidth, hole.x + (hole.width - stackedWidth) / 2))
        const above = hole.y - edge - gap
        const below = height - hole.y - hole.height - edge - gap
        if (Math.max(above, below) < 49)
            return { x: x, centerY: height / 2, width: idealWidth, limit: wholeHeight }
        if (below >= above)
            return { x: x, top: hole.y + hole.height + gap, width: stackedWidth, limit: below }
        return { x: x, bottom: hole.y - gap, width: stackedWidth, limit: above }
    }
    readonly property var placement: tipPlacement()

    // Theme-adaptive coachmark button (frosted slate-paper in Light, obsidian glass in Dark/Dusk).
    component GuideButton: Item {
        id: gbtn
        property string text: ""
        property string iconName: ""
        property string tip: ""
        property bool icon: false
        property bool primary: false
        property bool ghost: false
        signal clicked()

        implicitWidth: icon ? 28 : Math.max(76, gbtnRow.implicitWidth + 28)
        implicitHeight: icon ? 28 : 32
        opacity: enabled ? 1 : 0.36
        activeFocusOnTab: enabled
        Accessible.role: Accessible.Button
        Accessible.name: text.length ? text : tip
        Accessible.onPressAction: if (enabled) clicked()
        Keys.onReturnPressed: if (enabled) clicked()
        Keys.onEnterPressed: if (enabled) clicked()
        Keys.onSpacePressed: if (enabled) clicked()

        readonly property color fillAccent: Theme.accent
        readonly property color fillAccentInk: Theme.accentInk

        Rectangle {
            anchors.fill: parent
            radius: gbtn.icon ? 7 : Theme.rCtl
            color: gbtn.primary
                ? (gbtnArea.pressed ? Qt.darker(gbtn.fillAccent, 1.12)
                   : gbtnArea.containsMouse ? Qt.lighter(gbtn.fillAccent, 1.07) : gbtn.fillAccent)
                : Theme.light
                ? (gbtnArea.pressed ? "#DFE5EE"
                   : gbtnArea.containsMouse ? "#E9EEF5" : (gbtn.icon ? "transparent" : "#F1F5F9"))
                : gbtn.ghost
                ? (gbtnArea.pressed ? Qt.rgba(1, 1, 1, 0.15)
                   : gbtnArea.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.04))
                : (gbtnArea.pressed ? Qt.rgba(1, 1, 1, 0.18)
                   : gbtnArea.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.09))
            border.width: gbtn.primary || gbtn.icon ? 0 : 1
            border.color: Theme.light
                ? Qt.rgba(0.059, 0.090, 0.165, gbtnArea.containsMouse ? 0.16 : 0.10)
                : Qt.rgba(1, 1, 1, gbtnArea.containsMouse ? 0.18 : 0.10)
            scale: gbtnArea.pressed ? 0.97 : 1.0
            Behavior on scale { NumberAnimation { duration: Theme.d(110); easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Theme.d(140) } }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            radius: (gbtn.icon ? 7 : Theme.rCtl) + 2
            color: "transparent"
            border.width: 1
            border.color: Theme.light ? Theme.accent : Qt.rgba(1, 1, 1, 0.65)
            visible: gbtn.activeFocus
        }
        Row {
            id: gbtnRow
            anchors.centerIn: parent
            spacing: 5
            VIcon {
                visible: gbtn.iconName.length > 0
                anchors.verticalCenter: parent.verticalCenter
                name: gbtn.iconName
                size: gbtn.icon ? 14 : 13
                color: gbtn.primary ? gbtn.fillAccentInk
                     : Theme.light ? (gbtnArea.containsMouse ? "#0F172A" : "#64748B")
                                   : (gbtnArea.containsMouse ? "#F8FAFC" : "#94A3B8")
            }
            Text {
                visible: !gbtn.icon && gbtn.text.length > 0
                anchors.verticalCenter: parent.verticalCenter
                text: gbtn.text
                color: gbtn.primary ? gbtn.fillAccentInk
                     : Theme.light ? "#1E293B" : "#E8EDF5"
                font.family: Theme.fontUi
                font.pixelSize: Theme.fsBody
                font.weight: gbtn.primary ? Font.DemiBold : Font.Medium
                renderType: Theme.textRender
            }
        }
        MouseArea {
            id: gbtnArea
            anchors.fill: parent
            enabled: gbtn.enabled
            hoverEnabled: true
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: gbtn.clicked()
        }
        ToolTip.visible: gbtn.tip.length > 0 && gbtnArea.containsMouse
        ToolTip.delay: 400
        ToolTip.text: gbtn.tip
    }

    component CopyText: Text { renderType: Theme.textRender;
        color: Theme.light ? "#475569" : "#B4BDD0"
        font.family: Theme.fontUi
        font.pixelSize: Theme.fsBody
        lineHeight: 1.32
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
    }
    component FrameRow: Row {
        id: frames
        property bool deduplicated: false
        spacing: 5
        Repeater {
            model: frames.deduplicated ? ["A", "B", "C"] : ["A", "A", "B", "B", "C", "C"]
            delegate: Rectangle {
                required property string modelData
                required property int index
                readonly property bool repeated: !frames.deduplicated && index % 2 === 1
                width: 24
                height: 24
                radius: 5
                color: Theme.light ? (repeated ? "#F1F5F9" : "#E2E8F0")
                                   : Qt.rgba(1, 1, 1, repeated ? 0.04 : 0.10)
                border.width: 1
                border.color: Theme.light ? Qt.rgba(0.059, 0.090, 0.165, repeated ? 0.06 : 0.12)
                                          : Qt.rgba(1, 1, 1, repeated ? 0.05 : 0.14)
                opacity: repeated ? 0.55 : 1
                Text { renderType: Theme.textRender;
                    anchors.centerIn: parent
                    text: modelData
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    font.strikeout: parent.repeated
                }
            }
        }
    }

    contentItem: FocusScope {
        id: pane
        readonly property bool videoCover: true
        opacity: 1
        Keys.onShortcutOverride: event => event.accepted = true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) guide.close()
            else if (event.modifiers === Qt.NoModifier && event.key === Qt.Key_Right) guide.goTo(guide.stepIndex + 1)
            else if (event.modifiers === Qt.NoModifier && event.key === Qt.Key_Left) guide.goTo(guide.stepIndex - 1)
            else return
            event.accepted = true
        }

        NumberAnimation {
            id: openAnim
            target: pane
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.d(200)
            easing.type: Easing.OutCubic
        }

        // Snap all 4 scrim seam coordinates to the exact physical pixel grid (1 / dpr)
        // with antialiasing disabled so adjacent semi-transparent rects NEVER overlap by
        // a subpixel and produce dark horizontal seam lines at 125%/150% DPI or in motion.
        readonly property color shade: Theme.light
            ? Qt.rgba(0.055, 0.075, 0.135, 0.44)
            : Qt.rgba(0.025, 0.025, 0.065, 0.68)
        readonly property real dpr: Screen.devicePixelRatio > 0 ? Screen.devicePixelRatio : 1.0
        function snapPx(v) { return Math.round(v * dpr) / dpr }
        readonly property real scrimLeft: snapPx(Math.max(0, hotspot.x))
        readonly property real scrimTop: snapPx(Math.max(0, hotspot.y))
        readonly property real scrimRight: snapPx(Math.min(pane.width, hotspot.x + hotspot.width))
        readonly property real scrimBottom: snapPx(Math.min(pane.height, hotspot.y + hotspot.height))

        Rectangle {
            antialiasing: false
            width: parent.width
            height: hotspot.visible ? pane.scrimTop : parent.height
            color: pane.shade
        }
        Rectangle {
            antialiasing: false
            y: pane.scrimBottom
            width: parent.width
            height: hotspot.visible ? Math.max(0, parent.height - pane.scrimBottom) : 0
            color: pane.shade
        }
        Rectangle {
            antialiasing: false
            y: pane.scrimTop
            width: hotspot.visible ? pane.scrimLeft : 0
            height: hotspot.visible ? Math.max(0, pane.scrimBottom - pane.scrimTop) : 0
            color: pane.shade
        }
        Rectangle {
            antialiasing: false
            x: pane.scrimRight
            y: pane.scrimTop
            width: hotspot.visible ? Math.max(0, parent.width - pane.scrimRight) : 0
            height: hotspot.visible ? Math.max(0, pane.scrimBottom - pane.scrimTop) : 0
            color: pane.shade
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            preventStealing: true
            onWheel: event => event.accepted = true
        }
        MouseArea {
            id: hotspot
            objectName: "onboarding-spotlight"
            x: guide.spotlight.x
            y: guide.spotlight.y
            width: guide.spotlight.width
            height: guide.spotlight.height
            visible: width > 0 && height > 0
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            Accessible.role: Accessible.Button
            Accessible.name: nextButton.text
            Accessible.onPressAction: guide.goTo(guide.stepIndex + 1)
            onClicked: guide.goTo(guide.stepIndex + 1)

            Behavior on x { enabled: guide.animateMotion; NumberAnimation { duration: Theme.d(280); easing.type: Easing.OutCubic } }
            Behavior on y { enabled: guide.animateMotion; NumberAnimation { duration: Theme.d(280); easing.type: Easing.OutCubic } }
            Behavior on width { enabled: guide.animateMotion; NumberAnimation { duration: Theme.d(280); easing.type: Easing.OutCubic } }
            Behavior on height { enabled: guide.animateMotion; NumberAnimation { duration: Theme.d(280); easing.type: Easing.OutCubic } }

            Rectangle {
                anchors.fill: parent
                color: "transparent"
                radius: 4
                border.width: 1.5
                border.color: Theme.accent
            }
            Rectangle {
                objectName: "onboarding-pulse"
                anchors.fill: parent
                anchors.margins: -3
                color: "transparent"
                radius: 7
                border.width: 2
                border.color: Theme.accent
                opacity: Theme.reduced ? 0.42 : 0.14
                SequentialAnimation on opacity {
                    running: guide.visible && hotspot.visible && !Theme.reduced
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.14; to: 0.52; duration: 950; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.52; to: 0.14; duration: 950; easing.type: Easing.InOutSine }
                }
            }
        }

        Rectangle {
            id: tip
            objectName: "onboarding-tip"
            readonly property real targetY: guide.placement.top !== undefined ? guide.placement.top
                : guide.placement.bottom !== undefined ? guide.placement.bottom - height
                : Math.max(12, Math.min(pane.height - height - 12, guide.placement.centerY - height / 2))

            x: guide.placement.x
            y: targetY
            width: guide.placement.width
            readonly property bool compact: guide.placement.limit < 148
            height: Math.min(guide.placement.limit,
                Math.ceil(card.implicitHeight) + card.anchors.topMargin + card.anchors.bottomMargin + 4)
            radius: 14
            // Theme-matched layered surface: cool studio slate-paper in Light (not harsh flat white),
            // midnight indigo in Dusk, deep obsidian in Classic.
            color: Theme.light ? "#F7F9FC" : Theme.dusk ? "#211D3B" : "#1C1E26"
            border.width: 1
            border.color: Theme.light ? Qt.rgba(0.059, 0.090, 0.165, 0.14)
                        : Theme.dusk  ? Qt.rgba(0.80, 0.76, 1.0, 0.16)
                                      : Qt.rgba(1, 1, 1, 0.13)

            Behavior on x { enabled: guide.animateMotion; NumberAnimation { duration: Theme.d(280); easing.type: Easing.OutCubic } }
            Behavior on y { enabled: guide.animateMotion; NumberAnimation { duration: Theme.d(280); easing.type: Easing.OutCubic } }
            Behavior on width { enabled: guide.animateMotion; NumberAnimation { duration: Theme.d(280); easing.type: Easing.OutCubic } }
            Behavior on height { enabled: guide.animateMotion; NumberAnimation { duration: Theme.d(240); easing.type: Easing.OutCubic } }

            // Slim animated progress bar along the top edge of the coachmark card.
            Item {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                height: 3
                Rectangle {
                    anchors.fill: parent
                    radius: 1.5
                    color: Theme.light ? Qt.rgba(0.059, 0.090, 0.165, 0.08) : Qt.rgba(1, 1, 1, 0.08)
                }
                Rectangle {
                    height: parent.height
                    radius: 1.5
                    width: guide.steps.length > 0
                        ? parent.width * Math.max(0, guide.stepIndex + 1) / guide.steps.length : 0
                    color: Theme.accent
                    Behavior on width { NumberAnimation { duration: Theme.d(300); easing.type: Easing.OutCubic } }
                }
            }

            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
            GridLayout {
                id: card
                columns: 4
                anchors.fill: parent
                anchors.leftMargin: tip.compact ? 14 : 18
                anchors.rightMargin: tip.compact ? 14 : 18
                anchors.topMargin: tip.compact ? 10 : 15
                anchors.bottomMargin: tip.compact ? 10 : 14
                rowSpacing: tip.compact ? 6 : 10
                columnSpacing: 8

                Rectangle {
                    Layout.row: 0
                    Layout.column: 0
                    Layout.columnSpan: tip.compact ? 1 : 3
                    Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                    implicitWidth: Math.ceil(stepBadgeText.implicitWidth) + 16
                    implicitHeight: 22
                    radius: 6
                    color: Theme.accentSoft
                    Text {
                        id: stepBadgeText
                        anchors.centerIn: parent
                        text: qsTr("第 %1 / %2 步").arg(guide.stepIndex + 1).arg(guide.steps.length)
                        color: Theme.accent
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsSmall
                        font.weight: Font.Medium
                        renderType: Theme.textRender
                    }
                }
                GuideButton {
                    id: closeButton
                    objectName: "onboarding-close"
                    Layout.row: 0
                    Layout.column: 3
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    Layout.preferredWidth: tip.compact ? 24 : implicitWidth
                    Layout.preferredHeight: tip.compact ? 22 : implicitHeight
                    icon: true
                    iconName: "x"
                    ghost: true
                    tip: qsTr("退出引导")
                    Accessible.name: closeButton.tip
                    onClicked: guide.close()
                }

                Flickable {
                    id: copyScroll
                    objectName: "onboarding-copy"
                    Layout.row: 1
                    Layout.column: 0
                    Layout.columnSpan: 4
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 0
                    Layout.preferredHeight: Math.ceil(copyColumn.implicitHeight) + 2
                    contentWidth: width
                    contentHeight: Math.ceil(copyColumn.implicitHeight)
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    interactive: contentHeight > height + 3
                    ScrollBar.vertical: VScrollBar { policy: copyScroll.interactive ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }

                    WheelHandler {
                        target: null
                        enabled: copyScroll.interactive
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: event => {
                            const delta = event.pixelDelta.y || event.angleDelta.y / 3
                            if (delta === 0) return
                            copyScroll.cancelFlick()
                            const first = copyScroll.originY
                            const last = first + copyScroll.contentHeight - copyScroll.height
                            copyScroll.contentY = Math.max(first, Math.min(last, copyScroll.contentY - delta))
                            event.accepted = true
                        }
                    }

                    property real stepSlideY: 0
                    ParallelAnimation {
                        id: stepContentAnim
                        NumberAnimation { target: copyColumn; property: "opacity"; from: 0; to: 1; duration: Theme.d(220); easing.type: Easing.OutCubic }
                        NumberAnimation { target: copyScroll; property: "stepSlideY"; from: 8; to: 0; duration: Theme.d(240); easing.type: Easing.OutCubic }
                    }

                    Column {
                        id: copyColumn
                        y: copyScroll.stepSlideY
                        width: Math.max(0, parent.width - (copyScroll.interactive ? 12 : 0))
                        spacing: 6
                        CopyText {
                            objectName: "onboarding-title"
                            width: parent.width
                            text: guide.step ? guide.step.title : ""
                            font.pixelSize: Theme.fsH2
                            font.weight: Font.DemiBold
                            font.variableAxes: Theme.axesDemiBold
                            color: Theme.light ? "#0F172A" : "#F8FAFC"
                            Accessible.role: Accessible.Heading
                        }
                        CopyText {
                            width: parent.width
                            text: guide.step ? guide.step.detail : ""
                        }
                        Rectangle {
                            visible: guide.step?.target === "format"
                            width: parent.width
                            implicitHeight: formatListCol.implicitHeight + 14
                            radius: Theme.rCard
                            color: Theme.light ? "#EDF1F7" : Qt.rgba(1, 1, 1, 0.05)
                            border.width: 1
                            border.color: Theme.light ? Qt.rgba(0.059, 0.090, 0.165, 0.07) : Qt.rgba(1, 1, 1, 0.08)
                            Column {
                                id: formatListCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 4
                                Repeater {
                                    model: [
                                        { name: "NV12", note: qsTr("8 位 4:2:0 · SDR，所需带宽较低。") },
                                        { name: "YUY2", note: qsTr("8 位 4:2:2 · SDR，保留更多纵向色彩细节。") },
                                        { name: "RGB24", note: qsTr("8 位 RGB · SDR，每像素完整 RGB 分量，带宽较高。") },
                                        { name: "P010", note: qsTr("10 位 4:2:0 · 采集原生 HDR10 必选 P010。") }
                                    ]
                                    delegate: RowLayout {
                                        required property var modelData
                                        width: parent.width
                                        spacing: 8
                                        CopyText {
                                            Layout.preferredWidth: 52
                                            Layout.alignment: Qt.AlignTop
                                            text: modelData.name
                                            color: Theme.accent
                                            font.family: Theme.fontMono
                                            font.weight: Font.DemiBold
                                            font.variableAxes: Theme.axesDemiBold
                                            lineHeight: 1.25
                                        }
                                        CopyText {
                                            Layout.fillWidth: true
                                            text: modelData.note
                                            lineHeight: 1.25
                                        }
                                    }
                                }
                            }
                        }
                        Column {
                            visible: guide.step?.target === "dedup"
                            width: parent.width
                            spacing: 5
                            CopyText { text: qsTr("30 FPS 游戏示例"); color: Theme.light ? "#64748B" : "#94A3B8" }
                            CopyText { text: qsTr("60 FPS 采集"); width: parent.width }
                            FrameRow {}
                            CopyText { text: qsTr("自动去除后"); width: parent.width }
                            FrameRow { deduplicated: true }
                        }
                    }
                }

                GuideButton {
                    id: previousButton
                    objectName: "onboarding-previous"
                    Layout.row: tip.compact ? 0 : 2
                    Layout.column: tip.compact ? 1 : 0
                    Layout.topMargin: tip.compact ? 0 : 2
                    Layout.maximumWidth: (tip.width - 56) / 2
                    Layout.preferredHeight: tip.compact ? 24 : implicitHeight
                    ghost: true
                    text: qsTr("上一步")
                    enabled: guide.stepIndex > 0
                    onClicked: guide.goTo(guide.stepIndex - 1)
                }
                GuideButton {
                    id: nextButton
                    objectName: "onboarding-next"
                    Layout.row: tip.compact ? 0 : 2
                    Layout.column: tip.compact ? 2 : 3
                    Layout.topMargin: tip.compact ? 0 : 2
                    Layout.alignment: Qt.AlignRight
                    Layout.maximumWidth: (tip.width - 56) / 2
                    Layout.preferredHeight: tip.compact ? 24 : implicitHeight
                    text: guide.stepIndex === guide.steps.length - 1 ? qsTr("完成") : qsTr("下一步")
                    primary: true
                    onClicked: guide.goTo(guide.stepIndex + 1)
                }
            }
        }
    }
}
