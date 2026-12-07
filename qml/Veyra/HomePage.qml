// 首页, rebuilt from the design (pages-a.js PAGES.home + pages.css .home).
//
// The design is: a large logo, a two-line greeting, a 4-up grid of source cards
// (164x124 each), a "continue last capture" row, and a row of recent chips.
// The logo in the dock returns here; there is no other home affordance.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Window
import QtQuick.Shapes

VPage {
    id: root
    property real topChromeInset: 0
    signal requestPage(string page)
    signal requestOnboarding()
    signal requestGuide()
    readonly property Item onboardingEntry: guideEntry
    readonly property alias sourceViewport: homeScroll
    readonly property bool compact: height < 500
    function captureCard() {
        return captureHeroCard
    }
    // The coffee line under the title: Main opens 设置 → 赞助作者.
    signal requestSponsor()
    // Main.qml keeps the home logo / wordmark hidden while the startup intro flies a
    // copy of it in, and aims that copy at these items.
    property bool introHold: false
    readonly property Item wordmarkItem: wordmark
    readonly property Item classicLogoItem: logoImg
    readonly property Item classicTitleItem: classicTitle

    Flickable {
        id: homeScroll
        objectName: "source-card-scroll"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: root.topChromeInset + (root.compact ? 8 : 16)
        anchors.bottom: guideRow.top
        anchors.bottomMargin: 8
        contentWidth: width
        contentHeight: Math.max(height, homeContent.implicitHeight + 24)
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        ScrollBar.vertical: VScrollBar { }
    }

    ColumnLayout {
        id: homeContent
        parent: homeScroll.contentItem
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(root.compact ? 8 : 16, Math.round((homeScroll.height - height) / 2))
        spacing: root.compact ? 8 : 20

        // .home .mark: 128px wide, drop-shadow(0 0 20px rgba(255,255,255,.35)) and the
        // 4.5s "breathe" loop: at 50% the glow is 30px at .55 and the mark scales 1.02.
        // MultiEffect blur is 0..1 of blurMax (32px): 20px = .625, 30px = .94.
        // The layer is padded 40px on every side so the glow has room (a layer on the
        // bare image clips the shadow to the image's own bounds). Negative margins
        // keep the layout the same as a plain 128px image.
        Item {
            id: mark
            visible: !Theme.dusk
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: root.compact ? 6 : 16
            Layout.bottomMargin: root.compact ? 2 : 6
            implicitWidth: logoImg.width
            implicitHeight: logoImg.height
            property real breath: 0
            scale: 1 + 0.02 * breath
            SequentialAnimation on breath {
                running: !Theme.reduced && mark.visible && !root.introHold && !(typeof vySoftwareUi !== "undefined" && vySoftwareUi)
                loops: Animation.Infinite
                NumberAnimation { to: 1; duration: Theme.d(2250); easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: Theme.d(2250); easing.type: Easing.InOutSine }
            }
            Image {
                id: logoImg
                objectName: "home-logo"
                anchors.centerIn: parent
                width: root.compact ? 48 : 96
                height: width * 0.68
                source: Theme.logoImage
                sourceSize.width: Math.ceil(width * Math.max(2, Screen.devicePixelRatio || 1))
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
                opacity: root.introHold ? 0 : 1
            }
            // A sibling MultiEffect, not layer.effect: Qt recreates a layer's effect item on
            // a screen DPI change while it walks the parent's children, and the walk then touched
            // the deleted item (crash moving the window to a 200 % monitor, field 2026-10-01).
            MultiEffect {
                source: logoImg
                anchors.fill: logoImg
                visible: !root.introHold && !Theme.light
                shadowEnabled: true
                shadowColor: Theme.dusk ? "#F396CE" : "#FFFFFF"
                shadowHorizontalOffset: 0
                shadowVerticalOffset: 0
                blurMax: 64
                shadowBlur: 0.625 + 0.3125 * mark.breath
                shadowOpacity: (Theme.dusk ? 0.22 : 0.35) + 0.2 * mark.breath
            }
        }

        // 日落: the user's wordmark (tools/qt_probe/make-wordmark-dusk.py) in place of the gamepad
        // and the title, a baked glow breathing behind it (the software scene graph draws no
        // MultiEffect). 0.24 of the page height, 130..210 px, so short windows keep the cards.
        Item {
            id: duskMark
            visible: Theme.dusk
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: root.compact ? 4 : 8
            implicitWidth: wordmark.width
            implicitHeight: wordmark.height
            property real breath: 0
            // Only while it shows on GPU UI; keep software UI idle at 0 presents/s.
            SequentialAnimation on breath {
                running: !Theme.reduced && duskMark.visible && !root.introHold && !(typeof vySoftwareUi !== "undefined" && vySoftwareUi)
                loops: Animation.Infinite
                NumberAnimation { to: 1; duration: Theme.d(2250); easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: Theme.d(2250); easing.type: Easing.InOutSine }
            }
            Image {
                // wordmark-dusk-glow.png is the wordmark's box grown by 186/1164 of its width.
                readonly property real pad: wordmark.width * 186 / 1164
                x: -pad
                y: -pad
                width: wordmark.width + 2 * pad
                height: wordmark.height + 2 * pad
                source: "wordmark-dusk-glow.png"
                opacity: root.introHold ? 0 : 0.16 + 0.14 * duskMark.breath
            }
            Image {
                id: wordmark
                objectName: "home-wordmark"
                height: Math.round(root.compact ? Math.min(88, root.height * 0.15)
                                               : Math.max(124, Math.min(186, root.height * 0.25)))
                width: Math.round(height * 1164 / 969)
                source: "wordmark-dusk.png"
                sourceSize: Qt.size(Math.ceil(width * Math.max(2, Screen.devicePixelRatio || 1)),
                                    Math.ceil(height * Math.max(2, Screen.devicePixelRatio || 1)))
                smooth: true
                mipmap: true
                opacity: root.introHold ? 0 : 1
            }
        }

        // .hello: .h1 plus a muted line. The line asks for a coffee; the whole of it
        // opens the sponsor section of 设置.
        ColumnLayout {
            id: hello
            Layout.alignment: Qt.AlignHCenter
            spacing: 6
            Text {
                id: classicTitle
                objectName: "home-title"
                Layout.alignment: Qt.AlignHCenter
                visible: !Theme.dusk
                opacity: root.introHold ? 0 : 1
                text: "VeyraMod"
                color: Theme.t1
                font.family: Theme.fontUi
                font.pixelSize: Theme.fsH1
                font.weight: Font.DemiBold; font.variableAxes: Theme.axesDemiBold
                renderType: Theme.textRender
            }
            Item {
                id: sponsorLine
                objectName: "home-sponsor"
                Layout.alignment: Qt.AlignHCenter
                opacity: root.introHold ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: Theme.d(260) } }
                implicitWidth: sponsorRow.implicitWidth
                implicitHeight: sponsorRow.implicitHeight
                Row {
                    id: sponsorRow
                    spacing: 5
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("基于 Veyra (GPL-3.0) 修改的自定义衍生版 ·")
                        color: sponsorHover.hovered ? Theme.t1 : Theme.t2
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsBody
                        renderType: Theme.textRender
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("关于与开源许可")
                        color: Theme.accent
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsBody
                        font.weight: Font.Medium
                        font.underline: sponsorHover.hovered
                        renderType: Theme.textRender
                    }
                }
                HoverHandler { id: sponsorHover; cursorShape: Qt.PointingHandCursor }
                TapHandler {
                    onTapped: {
                        veyra.logUi("ui-sponsor", "home link")
                        root.requestSponsor()
                    }
                }
            }
        }

        // Plan B launcher deck: Capture Card hero banner + 3 compact horizontal source cards.
        ColumnLayout {
            id: launcherDeck
            Layout.alignment: Qt.AlignHCenter
            readonly property int deckWidth: Math.max(320, Math.min(588, root.width - 48))
            Layout.preferredWidth: deckWidth
            spacing: 10

            // Primary Hero Card: Capture Card (most-used entry point)
            Rectangle {
                id: captureHeroCard
                objectName: "home-source-capture"
                Layout.fillWidth: true
                implicitHeight: root.compact ? 66 : 80
                radius: 12
                color: heroHover.hovered ? (Theme.light ? "#FFFFFF" : Theme.card3) : Theme.card2
                border.width: (activeFocus || heroHover.hovered || !Theme.light) ? 1 : 0
                border.color: (activeFocus || heroHover.hovered)
                    ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, Theme.light ? 0.55 : 0.60)
                    : Theme.stroke
                Behavior on color { ColorAnimation { duration: Theme.d(160) } }
                Behavior on border.color { ColorAnimation { duration: Theme.d(160) } }
                scale: heroTap.pressed ? 0.99 : 1.0
                Behavior on scale { NumberAnimation { duration: Theme.d(300); easing.bezierCurve: Theme.spring } }
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("采集卡")
                Keys.onReturnPressed: veyra.openCaptureDialog()
                Keys.onEnterPressed: veyra.openCaptureDialog()
                Keys.onSpacePressed: veyra.openCaptureDialog()

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 14

                    // Layered glass-tinted studio icon squircle with hardware signal indicator
                    Item {
                        implicitWidth: root.compact ? 40 : 46
                        implicitHeight: root.compact ? 40 : 46
                        Rectangle {
                            anchors.fill: parent
                            radius: 12
                            gradient: Gradient {
                                GradientStop {
                                    position: 0.0
                                    color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b,
                                                   Theme.light ? 0.16 : 0.24)
                                }
                                GradientStop {
                                    position: 1.0
                                    color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b,
                                                   Theme.light ? 0.06 : 0.08)
                                }
                            }
                            border.width: 1
                            border.color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b,
                                                  heroHover.hovered ? (Theme.light ? 0.36 : 0.48)
                                                                    : (Theme.light ? 0.18 : 0.26))
                            Behavior on border.color { ColorAnimation { duration: Theme.d(180) } }
                            // Subtle top inner sheen for dimensional studio finish
                            Rectangle {
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.topMargin: 1
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                height: 1
                                color: Qt.rgba(1, 1, 1, Theme.light ? 0.65 : 0.18)
                            }
                            VIcon {
                                anchors.centerIn: parent
                                name: "video_fill"
                                size: root.compact ? 20 : 22
                                color: Theme.accent
                            }
                        }
                        // Live / ready hardware signal dot tucked at top-right corner
                        Rectangle {
                            width: 10
                            height: 10
                            radius: 5
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.topMargin: -2
                            anchors.rightMargin: -2
                            color: veyra.hasCaptureSession ? Theme.ok : Theme.accent
                            border.width: 2
                            border.color: captureHeroCard.color
                            opacity: veyra.hasCaptureSession ? 1.0 : 0.85
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 3
                        RowLayout {
                            spacing: 8
                            Text {
                                text: qsTr("采集卡")
                                color: Theme.t1
                                font.family: Theme.fontUi
                                font.pixelSize: Theme.fsH3
                                font.weight: Font.DemiBold
                                renderType: Theme.textRender
                            }
                            VTag {
                                visible: veyra.hasCaptureSession
                                text: qsTr("已就绪")
                                kind: "ok"
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: veyra.hasCaptureSession
                                  ? veyra.captureSessionSummary
                                  : qsTr("HDMI 采集设备 · 低延迟画面增强与实时游戏字幕")
                            color: Theme.t2
                            font.family: Theme.fontUi
                            font.pixelSize: Theme.fsSmall
                            renderType: Theme.textRender
                        }
                    }

                    VButton {
                        primary: true
                        iconName: "playfill"
                        text: veyra.hasCaptureSession ? qsTr("配置采集卡") : qsTr("连接采集卡")
                        onClicked: veyra.openCaptureDialog()
                    }
                }

                HoverHandler { id: heroHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: heroTap; onTapped: veyra.openCaptureDialog() }
            }

            // Secondary 3 compact horizontal cards: Local Video, Screen Capture, Network URL
            RowLayout {
                id: srcGrid
                Layout.fillWidth: true
                spacing: 10
                Repeater {
                    id: sourceCards
                    model: [
                        { glyph: "folder_fill", title: qsTr("打开视频"), sub: qsTr("MP4 · MKV · 图片"), act: "file" },
                        { glyph: "monitor_fill", title: qsTr("屏幕捕获"), sub: qsTr("窗口或显示器"), act: "screen" },
                        { glyph: "cast_fill", title: qsTr("播放地址"), sub: qsTr("网络流 / URL"), act: "network" }
                    ]
                    delegate: Rectangle {
                        id: srcCard
                        required property var modelData
                        required property int index
                        objectName: "home-source-" + modelData.act
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        implicitHeight: root.compact ? 56 : 64
                        radius: 12
                        color: cardHover.hovered ? (Theme.light ? "#FFFFFF" : Theme.card3) : Theme.card2
                        border.width: (activeFocus || cardHover.hovered || !Theme.light) ? 1 : 0
                        border.color: (activeFocus || cardHover.hovered)
                            ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, Theme.light ? 0.50 : 0.55)
                            : Theme.stroke
                        Behavior on color { ColorAnimation { duration: Theme.d(160) } }
                        Behavior on border.color { ColorAnimation { duration: Theme.d(160) } }
                        scale: cardTap.pressed ? 0.98 : 1.0
                        Behavior on scale { NumberAnimation { duration: Theme.d(300); easing.bezierCurve: Theme.spring } }
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData.title
                        function activate() {
                            veyra.logUi("ui-source", "home card act=" + modelData.act)
                            if (modelData.act === "file") veyra.openFileDialog()
                            else if (modelData.act === "screen") veyra.openScreenCaptureDialog()
                            else if (modelData.act === "network") veyra.openNetworkDialog()
                        }
                        Keys.onReturnPressed: activate()
                        Keys.onEnterPressed: activate()
                        Keys.onSpacePressed: activate()

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10
                            Rectangle {
                                implicitWidth: 34
                                implicitHeight: 34
                                radius: 9
                                color: cardHover.hovered ? Theme.accentSoft : Theme.tint(Theme.light ? 0.05 : 0.07)
                                Behavior on color { ColorAnimation { duration: Theme.d(160) } }
                                VIcon {
                                    anchors.centerIn: parent
                                    name: srcCard.modelData.glyph
                                    size: 16
                                    color: cardHover.hovered ? Theme.accent : Theme.t2
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 2
                                Text {
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    text: srcCard.modelData.title
                                    color: Theme.t1
                                    font.family: Theme.fontUi
                                    font.pixelSize: Theme.fsBody
                                    font.weight: Font.Medium
                                    renderType: Theme.textRender
                                }
                                Text {
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    text: srcCard.modelData.sub
                                    color: Theme.t3
                                    font.family: Theme.fontUi
                                    font.pixelSize: Theme.fsSmall
                                    renderType: Theme.textRender
                                }
                            }
                            VIcon {
                                name: "right"
                                size: 12
                                color: cardHover.hovered ? Theme.accent : Theme.t3
                                opacity: cardHover.hovered ? 0.95 : 0.35
                            }
                        }
                        HoverHandler { id: cardHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { id: cardTap; onTapped: srcCard.activate() }
                    }
                }
            }

            // Single balanced utility strip: Playlist + Accent Theme quick picker
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 10

                VButton {
                    objectName: "home-playlist"
                    ghost: true
                    iconName: "list"
                    text: qsTr("播放列表 · 导入文件夹")
                    onClicked: veyra.showPlaylist()
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    implicitWidth: themeBarRow.implicitWidth + 20
                    implicitHeight: 30
                    radius: Theme.rCtl
                    color: Theme.card2
                    border.width: Theme.light ? 1 : 0
                    border.color: Theme.stroke
                    Row {
                        id: themeBarRow
                        anchors.centerIn: parent
                        spacing: 8
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("主题色")
                            color: Theme.t3
                            font.family: Theme.fontUi
                            font.pixelSize: Theme.fsSmall
                            renderType: Theme.textRender
                        }
                        Repeater {
                            model: Theme.accentSwatches
                            delegate: Item {
                                id: homeSwatch
                                required property var modelData
                                readonly property bool active: Theme.accentName === modelData.id
                                readonly property color dotColor: Theme.light ? modelData.lightHex : Theme.dusk ? modelData.duskHex : modelData.darkHex
                                anchors.verticalCenter: parent.verticalCenter
                                width: 18; height: 18
                                Shape {
                                    anchors.fill: parent
                                    visible: homeSwatch.active
                                    preferredRendererType: Shape.CurveRenderer
                                    opacity: 0.65
                                    ShapePath {
                                        fillColor: "transparent"
                                        strokeColor: homeSwatch.dotColor
                                        strokeWidth: 1.4
                                        PathAngleArc { centerX: 9; centerY: 9; radiusX: 8; radiusY: 8; startAngle: 0; sweepAngle: 360 }
                                    }
                                }
                                Shape {
                                    anchors.centerIn: parent
                                    width: 12; height: 12
                                    preferredRendererType: Shape.CurveRenderer
                                    scale: homeSwatch.active ? 1.05 : hsHover.hovered ? 1.15 : 1.0
                                    Behavior on scale { NumberAnimation { duration: Theme.d(200); easing.bezierCurve: Theme.spring } }
                                    ShapePath {
                                        fillColor: homeSwatch.dotColor
                                        strokeColor: "transparent"
                                        strokeWidth: 0
                                        PathAngleArc { centerX: 6; centerY: 6; radiusX: 5.5; radiusY: 5.5; startAngle: 0; sweepAngle: 360 }
                                    }
                                }
                                HoverHandler { id: hsHover; cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: Theme.setAccent(modelData.id) }
                                ToolTip.visible: hsHover.hovered
                                ToolTip.text: modelData.label
                            }
                        }
                    }
                }
            }
        }

        // .resume: 692 wide, an accent-tinted gradient plate, shown only when a
        // capture session was actually used before. Nothing invented: the text is
        // the recorded session, and the row is absent when there is none.
        Rectangle {
            id: resume
            objectName: "home-resume"
            Layout.alignment: Qt.AlignHCenter
            // The last source actually used: capture card, PS5 or screen capture.
            readonly property var last: veyra.lastSource
            visible: last.kind !== undefined
            implicitWidth: launcherDeck.deckWidth
            implicitHeight: 54
            radius: 14
            border.width: 1
            border.color: Theme.stroke
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.accentSoft }
                GradientStop { position: 1.0; color: Theme.tint(0.03) }
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 10
                spacing: 14
                Rectangle {
                    implicitWidth: 34; implicitHeight: 34; radius: 10
                    color: Theme.accentSoft
                    VIcon {
                        anchors.centerIn: parent
                        name: resume.last.kind === "screen" ? "monitor" : resume.last.kind === "capture" ? "video" : "gamepad"
                        color: Theme.accent
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text { renderType: Theme.textRender;
                        text: qsTr("继续上次")
                        color: Theme.t1
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsBody
                        font.weight: Font.DemiBold; font.variableAxes: Theme.axesDemiBold
                    }
                    Text { renderType: Theme.textRender;
                        Layout.fillWidth: true
                        text: resume.last.summary || ""
                        color: Theme.t2
                        font.family: Theme.fontUi
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                }
                VButton {
                    text: qsTr("开始")
                    iconName: "play"
                    primary: true
                    onClicked: veyra.resumeLastSource()
                }
            }
        }

        // .recent: 692 wide, left-aligned, wrapping; "最近" in --v-t3 then 28px chips
        // with a film/image icon. Present only when there are recent files; a chip
        // whose file is gone is dimmed and does nothing (clicking it cannot open it).
        // Custom: a "清空" action sits at the right edge of this block, so it lines up
        // with 继续上次's "开始" button above it, and it wears the same primary button.
        // Anchored Item rather than a layout: the chips' own width is what a layout
        // would use for its implicit size, and the long file names then widened the
        // whole column and pushed the button out of line.
        // It confirms first, because the list is a convenience the user may still want.
        Item {
            id: recentBlock
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: srcGrid.width
            implicitHeight: recent.height
            Layout.preferredHeight: implicitHeight
            visible: veyra.recentFiles.length > 0
            Flow {
                id: recent
                anchors.left: parent.left
                anchors.right: clearRecent.left
                anchors.rightMargin: 12
                anchors.top: parent.top
                spacing: 8
                Text { renderType: Theme.textRender;
                    height: 28
                    verticalAlignment: Text.AlignVCenter
                    text: qsTr("最近")
                    color: Theme.t3
                    font.family: Theme.fontUi
                    font.pixelSize: 12
                }
                Repeater {
                    model: veyra.recentFiles
                    delegate: Rectangle {
                        id: chip
                        required property var modelData
                        readonly property bool isImage: !modelData.network && /\.(png|jpe?g|bmp|webp|tiff?)$/i.test(modelData.path)
                    width: Math.min(recent.width, chipRow.implicitWidth + 22)
                    height: 28
                    radius: 99
                    opacity: modelData.exists ? 1 : 0.45
                    color: chipHover.hovered && modelData.exists ? Theme.tint(0.08) : Theme.tint(0.04)
                    border.width: 1
                    border.color: Theme.stroke
                    RowLayout {
                        id: chipRow
                        anchors.fill: parent
                        anchors.leftMargin: 11
                        anchors.rightMargin: 11
                        spacing: 7
                        VIcon {
                            name: chip.isImage ? "image" : "film"
                            size: 14
                            color: chipText.color
                        }
                        Text { renderType: Theme.textRender;
                            id: chipText
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            elide: Text.ElideMiddle
                            text: modelData.label
                            color: chipHover.hovered && modelData.exists ? Theme.t1 : Theme.t2
                            font.family: Theme.fontUi
                            font.pixelSize: 12
                        }
                    }
                    ToolTip.visible: chipHover.hovered && (!modelData.exists || chipText.truncated)
                    ToolTip.text: modelData.exists ? modelData.label : qsTr("文件已不存在")
                    HoverHandler { id: chipHover; cursorShape: modelData.exists ? Qt.PointingHandCursor : Qt.ArrowCursor }
                    TapHandler { onTapped: if (modelData.exists) veyra.openPath(modelData.path) }
                }
            }
            }
            VButton {
                id: clearRecent
                objectName: "home-clear-recent"
                // Same right inset as the resume card's own row (10), so this button's
                // right edge lands exactly on 开始's.
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.top: parent.top
                text: qsTr("清空")
                iconName: "trash"
                primary: true
                tip: qsTr("只清空这个列表，不会删除文件。")
                onClicked: clearRecentConfirm.open()
            }
        }
    }

    Row {
        id: guideRow
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 16
        spacing: 4
        Text { renderType: Theme.textRender;
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("第一次使用？")
            color: Theme.t2
            font.family: Theme.fontUi
            font.pixelSize: Theme.fsBody
        }
        VButton {
            id: guideEntry
            objectName: "home-onboarding"
            text: qsTr("查看新手引导")
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: text
            border.width: activeFocus ? 2 : 1
            border.color: activeFocus ? Theme.accent : Theme.stroke2
            onClicked: {
                forceActiveFocus()
                root.requestOnboarding()
            }
        }
        VButton {
            objectName: "home-guide"
            ghost: true
            text: qsTr("画质与采集速查指南")
            onClicked: root.requestGuide()
        }
    }

    // [data-in] entrance order from pages-a.js (the source cards rise from their delegate, --d 2-5).
    VRise { target: mark; d: 0 }
    VRise { target: hello; d: 1 }
    VRise { target: resume; d: 6 }
    VRise { target: recent; d: 7 }

    // Custom: clearing the home page's recent list. It only drops the history (the
    // files stay on disk), so the question says so, and the accept button repeats
    // the action word from the button that opened it.
    VConfirm {
        id: clearRecentConfirm
        objectName: "home-clear-recent-confirm"
        glyph: "film"
        title: qsTr("清空最近播放记录？")
        text: qsTr("只清空这个列表，不会删除文件。")
        acceptText: qsTr("清空")
        rejectText: qsTr("取消")
        onAccepted: veyra.clearRecentFiles()
    }
}
