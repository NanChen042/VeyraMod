// The top dock, rebuilt from the design (index.html .dock-zone/.dock/.dock-handle
// and app.css's .dock* rules).
//
// Design facts this follows:
//   * a 12px hit zone plus a 44x4 grab handle at the very top;
//   * the dock itself is a black pill, 40px tall buttons with SVG icons and a
//     tooltip; a separate indicator slides behind the selected button;
//   * it drops in from above and retracts 450ms after the pointer leaves;
//   * `dockPinned` keeps it open (the design uses that state for the 16:9 frame).
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes

Item {
    id: dockRoot
    z: 40
    anchors.top: parent ? parent.top : undefined
    width: parent ? parent.width : 0
    height: 12 + 46 + 20

    required property string currentPage
    signal requestPage(string page)
    // Frameless window controls live in the capsule (user decision 2026-09-28).
    property bool maximized: false
    signal requestMinimize()
    signal requestMaximize()
    signal requestClose()
    signal requestMove()
    // The cinema pill's eye: shown on 极简 and in fullscreen, toggles the pill.
    property bool pillToggleVisible: false
    property bool pillHidden: false
    signal requestTogglePill()
    property bool controllerPanelAvailable: false
    property bool controllerPanelOpen: false
    signal requestControllerPanel()

    property bool opened: false
    // Mirrors st.dockPinned in the design: pinned stays open regardless of hover.
    property bool pinned: false
    // Review: holds one button's tooltip shown (--tip).
    property string forcedTip: ""
    // The pill's top edge, read by the motion probe (G0.5).
    readonly property real barY: bar.y

    // Analytical GPU curve-rendered pill: eliminates Qt Quick Rectangle's coarse
    // corner polygon tessellation and non-MSAA stair-stepping on high-contrast pills.
    component PillShape: Shape {
        id: pill
        property color fillColor: "transparent"
        readonly property int devGen: (typeof veyra !== "undefined" && veyra) ? (veyra.uiDeviceGeneration || 0) : 0
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: pill.fillColor
            strokeColor: "transparent"
            strokeWidth: 0
            Behavior on fillColor { ColorAnimation { duration: Theme.d(200) } }
            PathSvg {
                path: {
                    const w = Math.max(1, pill.width)
                    const h = Math.max(1, pill.height)
                    const r = Math.min(w, h) / 2
                    return "M " + r + " 0 H " + (w - r)
                        + " A " + r + " " + r + " 0 0 1 " + w + " " + r
                        + " V " + (h - r)
                        + " A " + r + " " + r + " 0 0 1 " + (w - r) + " " + h
                        + " H " + r
                        + " A " + r + " " + r + " 0 0 1 0 " + (h - r)
                        + " V " + r
                        + " A " + r + " " + r + " 0 0 1 " + r + " 0 Z"
                        + (pill.devGen % 2 ? " " : "")
                }
            }
        }
    }

    // --- page definitions (order and tooltips from core.js) ---------------
    readonly property var items: [
        { id: "min",   icon: "tv", tip: qsTr("极简") },
        { id: "pro",   icon: "sliders", tip: qsTr("专业模式") },
        { id: "set",   icon: "settings", tip: qsTr("设置") }
    ]

    // .dock-zone { height:12px } and .dock-handle { 44x4, top:5 }
    Item {
        id: zone
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 12
        // Leaving the zone for anywhere but the dock retracts it (closeDock).
        HoverHandler { onHoveredChanged: if (hovered) dockRoot.open(); else if (!barHover.hovered) retract.restart() }
        // The top strip is the title bar: drag moves, double click maximizes.
        DragHandler { target: null; onActiveChanged: if (active) dockRoot.requestMove() }
        TapHandler { onDoubleTapped: dockRoot.requestMaximize() }
    }
    Rectangle {
        id: handle
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 5
        width: dockRoot.opened ? 18 : 44
        height: 4
        radius: 4
        color: Theme.tint(0.28)
        opacity: dockRoot.opened ? 0 : 1
        Behavior on width { NumberAnimation { duration: Theme.d(400); easing.bezierCurve: Theme.spring } }
        Behavior on opacity { NumberAnimation { duration: Theme.d(200) } }
        HoverHandler { onHoveredChanged: if (hovered) dockRoot.open() }
    }

    function open() { retract.stop(); if (!locked) opened = true }
    // Fullscreen lock (Ctrl+L): the pointer no longer brings the dock down.
    property bool locked: false
    // Retract 450ms after the pointer leaves, exactly like closeDock().
    Timer {
        id: retract
        interval: 450
        onTriggered: if (!dockRoot.pinned) dockRoot.opened = false
    }

    // Soft feathered ambient elevation shadow under the floating Liquid Glass capsule.
    Rectangle {
        anchors.horizontalCenter: bar.horizontalCenter
        y: bar.y + 5
        width: bar.width + 6
        height: bar.height + 2
        radius: height / 2
        antialiasing: true
        color: Qt.rgba(0, 0, 0, Theme.light ? 0.032 : 0.18)
        opacity: bar.y > -20 ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.d(200) } }
    }
    Rectangle {
        anchors.horizontalCenter: bar.horizontalCenter
        y: bar.y + 2
        width: bar.width
        height: bar.height
        radius: height / 2
        antialiasing: true
        color: Qt.rgba(0, 0, 0, Theme.light ? 0.042 : 0.24)
        opacity: bar.y > -20 ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.d(200) } }
    }

    // Authentic Apple iOS 26 Liquid Glass capsule:
    // sheer translucent crystal substrate + cursor-reactive directional 1px specular rim
    // (no opaque plastic dome, no bottom color stripe).
    Rectangle {
        id: bar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: dockRoot.opened ? 8 : -56
        implicitWidth: content.implicitWidth + 16
        height: 40
        radius: height / 2
        antialiasing: true
        color: Theme.light ? Qt.rgba(1.0, 1.0, 1.0, 0.58)
             : Theme.dusk  ? Qt.rgba(0.14, 0.12, 0.27, 0.44)
                           : Qt.rgba(0.14, 0.14, 0.18, 0.48)
        border.width: 1
        border.color: Theme.light ? Qt.rgba(0.059, 0.090, 0.165, 0.075) : Qt.rgba(1, 1, 1, 0.10)
        // Over the picture on the cinema page: cut out of the video window.
        objectName: "videoCover"
        property real coverRadius: height / 2
        property real glintShift: barHover.hovered
            ? Math.max(-0.35, Math.min(0.35, (barHover.point.position.x / Math.max(1, width)) - 0.5))
            : -0.18
        Behavior on glintShift { NumberAnimation { duration: Theme.d(220); easing.type: Easing.OutCubic } }
        // .dock { transform: translate(-50%,-120%); transition: transform .55s spring }
        Behavior on anchors.topMargin {
            NumberAnimation { duration: Theme.d(550); easing.bezierCurve: Theme.spring }
        }

        // Directional 1.25px specular glass rim (hollow EvenOdd ring filled with a
        // diagonal LinearGradient that subtly shifts as the pointer glides across the capsule).
        Shape {
            anchors.fill: parent
            antialiasing: true
            preferredRendererType: (typeof vySoftwareUi !== "undefined" && vySoftwareUi)
                ? Shape.GeometryRenderer : Shape.CurveRenderer
            ShapePath {
                strokeWidth: 0
                strokeColor: "transparent"
                fillRule: ShapePath.OddEvenFill
                fillGradient: LinearGradient {
                    x1: bar.width * (0.12 + bar.glintShift * 0.5); y1: 0
                    x2: bar.width * (0.88 + bar.glintShift * 0.5); y2: bar.height
                    GradientStop { position: 0.0;  color: Theme.light ? Qt.rgba(1, 1, 1, 0.96) : Qt.rgba(1, 1, 1, 0.38) }
                    GradientStop { position: 0.35; color: Theme.light ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(1, 1, 1, 0.07) }
                    GradientStop { position: 0.68; color: Theme.light ? Qt.rgba(0.06, 0.09, 0.16, 0.06) : Qt.rgba(1, 1, 1, 0.05) }
                    GradientStop { position: 1.0;  color: Theme.light ? Qt.rgba(1, 1, 1, 0.78) : Qt.rgba(1, 1, 1, 0.24) }
                }
                PathSvg {
                    path: {
                        const pillPath = (x, y, w, h) => {
                            const r = Math.min(w, h) / 2
                            return "M " + (x + r) + " " + y + " H " + (x + w - r)
                                + " A " + r + " " + r + " 0 0 1 " + (x + w) + " " + (y + r)
                                + " V " + (y + h - r)
                                + " A " + r + " " + r + " 0 0 1 " + (x + w - r) + " " + (y + h)
                                + " H " + (x + r)
                                + " A " + r + " " + r + " 0 0 1 " + x + " " + (y + h - r)
                                + " V " + (y + r)
                                + " A " + r + " " + r + " 0 0 1 " + (x + r) + " " + y + " Z"
                        }
                        const w = Math.max(6, bar.width)
                        const h = Math.max(6, bar.height)
                        return pillPath(0.5, 0.5, w - 1, h - 1) + " " + pillPath(1.8, 1.8, w - 3.6, h - 3.6)
                    }
                }
            }
        }

        // Shield underlying controls (e.g. ProPage list/node toggle when the window
        // is narrow) from receiving clicks or wheel events that hit the dock capsule.
        MouseArea {
            id: barBlocker
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            hoverEnabled: true
            onPressed: mouse => mouse.accepted = true
            onWheel: wheel => wheel.accepted = true
            onDoubleClicked: dockRoot.requestMaximize()
        }
        HoverHandler {
            id: barHover
            onHoveredChanged: if (hovered) dockRoot.open(); else retract.restart()
        }
        // Dragging the capsule moves the window, as a title bar would.
        DragHandler {
            objectName: "dock-move"
            target: null
            grabPermissions: PointerHandler.CanTakeOverFromAnything
            onActiveChanged: if (active) dockRoot.requestMove()
        }

        RowLayout {
            id: content
            anchors.centerIn: parent
            spacing: 2

            // .dock .logo: 38x30, returns to Home; active state uses clear Liquid Glass droplet.
            Item {
                implicitWidth: 38
                implicitHeight: 30
                scale: logoTap.pressed ? 0.9 : 1
                Behavior on scale { NumberAnimation { duration: Theme.d(400); easing.bezierCurve: Theme.spring } }
                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: 1
                    anchors.bottomMargin: -1
                    radius: height / 2
                    visible: dockRoot.currentPage === "home"
                    color: Qt.rgba(0, 0, 0, Theme.light ? 0.055 : 0.22)
                }
                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    antialiasing: true
                    color: dockRoot.currentPage === "home"
                           ? (Theme.light ? Qt.rgba(1, 1, 1, 0.88) : Qt.rgba(1, 1, 1, 0.15))
                           : (logoHover.hovered ? Theme.tint(Theme.light ? 0.05 : 0.08) : "transparent")
                    border.width: dockRoot.currentPage === "home" ? 1 : 0
                    border.color: Theme.light ? Qt.rgba(1, 1, 1, 0.92) : Qt.rgba(1, 1, 1, 0.26)
                    Behavior on color { ColorAnimation { duration: Theme.d(180) } }
                }
                VIcon {
                    anchors.centerIn: parent
                    name: "gamepad"
                    size: 16
                    strokeWidth: 1.7
                    scale: dockRoot.currentPage === "home" ? 1.06 : 1.0
                    Behavior on scale { NumberAnimation { duration: Theme.d(220); easing.type: Easing.OutCubic } }
                    color: dockRoot.currentPage === "home" ? Theme.accent : Theme.dockFg
                    opacity: dockRoot.currentPage === "home" ? 1.0 : (logoHover.hovered ? 0.92 : 0.56)
                    Behavior on opacity { NumberAnimation { duration: Theme.d(180) } }
                }
                HoverHandler { id: logoHover; cursorShape: Qt.PointingHandCursor }
                TapHandler {
                    id: logoTap
                    gesturePolicy: TapHandler.WithinBounds
                    onTapped: dockRoot.requestPage("home")
                }
            }

            // .dock-sep
            Rectangle { implicitWidth: 1; implicitHeight: 14; color: Theme.tint(Theme.light ? 0.10 : 0.14) }

            // .dock-items with the sliding translucent Liquid Glass droplet behind the active button.
            Item {
                implicitWidth: itemsRow.implicitWidth
                implicitHeight: 30
                Item {
                    id: indicator
                    width: 34
                    height: 30
                    x: {
                        let idx = 0
                        for (let i = 0; i < dockRoot.items.length; ++i)
                            if (dockRoot.items[i].id === dockRoot.currentPage) idx = i
                        return idx * 36
                    }
                    visible: dockRoot.currentPage !== "home"
                    Behavior on x { NumberAnimation { duration: Theme.d(480); easing.bezierCurve: Theme.spring } }

                    // Subtle contact depth shadow
                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 1
                        anchors.bottomMargin: -1
                        radius: height / 2
                        color: Qt.rgba(0, 0, 0, Theme.light ? 0.055 : 0.24)
                    }
                    // Clear frosted Liquid Glass lens droplet
                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        antialiasing: true
                        color: Theme.light ? Qt.rgba(1, 1, 1, 0.88) : Qt.rgba(1, 1, 1, 0.15)
                        border.width: 1
                        border.color: Theme.light ? Qt.rgba(0.059, 0.090, 0.165, 0.07) : Qt.rgba(1, 1, 1, 0.24)
                    }
                    // Delicate diagonal specular edge on the droplet itself (EvenOdd hollow ring)
                    Shape {
                        anchors.fill: parent
                        antialiasing: true
                        preferredRendererType: (typeof vySoftwareUi !== "undefined" && vySoftwareUi)
                            ? Shape.GeometryRenderer : Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: 0
                            strokeColor: "transparent"
                            fillRule: ShapePath.OddEvenFill
                            fillGradient: LinearGradient {
                                x1: 0; y1: 0; x2: indicator.width; y2: indicator.height
                                GradientStop { position: 0.0; color: Theme.light ? Qt.rgba(1, 1, 1, 0.98) : Qt.rgba(1, 1, 1, 0.44) }
                                GradientStop { position: 0.5; color: "transparent" }
                                GradientStop { position: 1.0; color: Theme.light ? Qt.rgba(1, 1, 1, 0.65) : Qt.rgba(1, 1, 1, 0.18) }
                            }
                            PathSvg {
                                path: {
                                    const pillPath = (x, y, w, h) => {
                                        const r = Math.min(w, h) / 2
                                        return "M " + (x + r) + " " + y + " H " + (x + w - r)
                                            + " A " + r + " " + r + " 0 0 1 " + (x + w) + " " + (y + r)
                                            + " V " + (y + h - r)
                                            + " A " + r + " " + r + " 0 0 1 " + (x + w - r) + " " + (y + h)
                                            + " H " + (x + r)
                                            + " A " + r + " " + r + " 0 0 1 " + x + " " + (y + h - r)
                                            + " V " + (y + r)
                                            + " A " + r + " " + r + " 0 0 1 " + (x + r) + " " + y + " Z"
                                    }
                                    return pillPath(0.5, 0.5, indicator.width - 1, indicator.height - 1)
                                        + " " + pillPath(1.7, 1.7, indicator.width - 3.4, indicator.height - 3.4)
                                }
                            }
                        }
                    }
                }
                Row {
                    id: itemsRow
                    spacing: 2
                    Repeater {
                        model: dockRoot.items
                        delegate: Item {
                            id: btn
                            required property var modelData
                            readonly property bool isCurrent: dockRoot.currentPage === btn.modelData.id
                            width: 34
                            height: 30
                            // M4: .dock-btn:active scale .86 over .45s --spring.
                            scale: btnTap.pressed ? 0.88 : 1
                            Behavior on scale { NumberAnimation { duration: Theme.d(420); easing.bezierCurve: Theme.spring } }
                            Rectangle {
                                anchors.fill: parent
                                radius: height / 2
                                color: btnHover.hovered && !btn.isCurrent ? Theme.tint(Theme.light ? 0.045 : 0.07) : "transparent"
                                Behavior on color { ColorAnimation { duration: Theme.d(140) } }
                            }
                            VIcon {
                                anchors.centerIn: parent
                                name: btn.modelData.icon
                                size: 15
                                strokeWidth: 1.7
                                scale: btn.isCurrent ? 1.06 : 1.0
                                Behavior on scale { NumberAnimation { duration: Theme.d(220); easing.type: Easing.OutCubic } }
                                color: btn.isCurrent ? Theme.accent : Theme.dockFg
                                opacity: btn.isCurrent ? 1.0 : (tip.on ? 0.92 : 0.56)
                                Behavior on opacity { NumberAnimation { duration: Theme.d(200) } }
                            }
                            // M5: .tip 38px below, opacity .15s, scale .85 -> 1 over .3s
                            // --spring from its top centre.
                            Rectangle {
                                id: tip
                                readonly property bool on: btnHover.hovered || dockRoot.forcedTip === btn.modelData.id
                                // Below the dock it sits over the video: cut out of it.
                                objectName: "videoCover"
                                property real coverRadius: 7
                                x: (btn.width - width) / 2
                                y: 38
                                width: tipText.implicitWidth + 16 + 2
                                height: tipText.implicitHeight + 8 + 2
                                radius: 7
                                color: Theme.popover
                                border.width: 1
                                border.color: Theme.light ? Theme.dockBorder : Theme.stroke2
                                opacity: on ? 1 : 0
                                visible: opacity > 0
                                scale: on ? 1 : 0.85
                                transformOrigin: Item.Top
                                Behavior on opacity { NumberAnimation { duration: Theme.d(150) } }
                                Behavior on scale { NumberAnimation { duration: Theme.d(300); easing.bezierCurve: Theme.spring } }
                                Text { renderType: Theme.textRender;
                                    id: tipText
                                    anchors.centerIn: parent
                                    text: btn.modelData.tip
                                    color: Theme.t1
                                    font.family: Theme.fontUi
                                    font.pixelSize: 11   // 11.5px; pixelSize is an int (fractional sizes: G3)
                                }
                            }
                            // Export badge: a running export marks the export button
                            // with the design's pulsing .dot.warn; engine state only.
                            VDot {
                                visible: btn.modelData.id === "exp" && veyra.exportRunning
                                warn: true
                                x: btn.width - width - 3
                                y: 3
                                width: 6; height: 6; radius: 3
                            }
                            HoverHandler { id: btnHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { id: btnTap; gesturePolicy: TapHandler.WithinBounds; onTapped: dockRoot.requestPage(btn.modelData.id) }
                        }
                    }
                }
            }

            Rectangle { implicitWidth: 1; implicitHeight: 16; color: Theme.tint(0.14) }

            // Show / hide the cinema pill (field request 2026-10-01). Only where the pill lives.
            Item {
                objectName: "dock-pill-toggle"
                visible: dockRoot.pillToggleVisible
                implicitWidth: visible ? 32 : 0
                implicitHeight: 30
                scale: pillTap.pressed ? 0.86 : 1
                Behavior on scale { NumberAnimation { duration: Theme.d(450); easing.bezierCurve: Theme.spring } }
                VIcon {
                    anchors.centerIn: parent
                    name: dockRoot.pillHidden ? "eye" : "eyeoff"
                    color: Theme.dockFg
                    opacity: pillHover.hovered ? 1.0 : (Theme.light ? 0.72 : 0.45)
                }
                Rectangle {
                    objectName: "videoCover"
                    property real coverRadius: 7
                    readonly property bool on: pillHover.hovered
                    x: (parent.width - width) / 2
                    y: 38
                    width: pillTipText.implicitWidth + 18
                    height: pillTipText.implicitHeight + 10
                    radius: 7
                    color: Theme.popover
                    border.width: 1
                    border.color: Theme.light ? Theme.dockBorder : Theme.stroke2
                    opacity: on ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: Theme.d(150) } }
                    Text { renderType: Theme.textRender;
                        id: pillTipText
                        anchors.centerIn: parent
                        text: dockRoot.pillHidden ? qsTr("显示播放条") : qsTr("隐藏播放条")
                        color: Theme.t1
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                    }
                }
                HoverHandler { id: pillHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: pillTap; gesturePolicy: TapHandler.WithinBounds; onTapped: dockRoot.requestTogglePill() }
            }

            ControllerPanelButton {
                objectName: "controller-panel-dock"
                visible: dockRoot.controllerPanelAvailable
                icon: true
                iconName: "gamepad"
                ghost: !dockRoot.controllerPanelOpen
                tip: qsTr("手柄映射")
                onClicked: dockRoot.requestControllerPanel()
            }

            // .dock-live: the engine-running lamp. Shown only while actively running or recovering,
            // avoiding an unexplained grey dot trapped between dividers when idle.
            Item {
                id: liveLamp
                visible: veyra.running || veyra.captureRecovering
                implicitWidth: visible ? 19 : 0
                implicitHeight: 30
                VDot { anchors.centerIn: parent; off: !veyra.running; warn: veyra.captureRecovering }
                HoverHandler { id: liveLampHover }
                ToolTip.visible: liveLampHover.hovered
                ToolTip.delay: 300
                ToolTip.text: veyra.captureRecovering ? qsTr("采集信号重连中") : qsTr("画质引擎运行中")
            }

            Rectangle {
                visible: dockRoot.pillToggleVisible || dockRoot.controllerPanelAvailable || liveLamp.visible
                implicitWidth: 1
                implicitHeight: 16
                color: Theme.tint(0.14)
            }

            // Window controls: minimize, maximize/restore, close.
            Repeater {
                model: [
                    { id: "min", icon: "minus", tip: qsTr("最小化") },
                    { id: "max", icon: "max", tip: dockRoot.maximized ? qsTr("还原") : qsTr("最大化") },
                    { id: "close", icon: "x", tip: qsTr("关闭") }
                ]
                delegate: Item {
                    id: wbtn
                    required property var modelData
                    objectName: "window-" + modelData.id
                    implicitWidth: 30
                    implicitHeight: 30
                    scale: wtap.pressed ? 0.86 : 1
                    Behavior on scale { NumberAnimation { duration: Theme.d(450); easing.bezierCurve: Theme.spring } }
                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: whover.hovered ? (wbtn.modelData.id === "close" ? Qt.rgba(0.92, 0.25, 0.25, Theme.light ? 0.16 : 0.22) : Theme.dockHover) : "transparent"
                        Behavior on color { ColorAnimation { duration: Theme.d(200) } }
                    }
                    VIcon {
                        anchors.centerIn: parent
                        name: wbtn.modelData.icon
                        size: 13
                        strokeWidth: Theme.light ? 1.8 : 1.7
                        color: whover.hovered && wbtn.modelData.id === "close" ? Theme.err : Theme.dockFg
                        opacity: whover.hovered ? 1.0 : (Theme.light ? 0.72 : 0.45)
                        Behavior on opacity { NumberAnimation { duration: Theme.d(200) } }
                    }
                    Rectangle {
                        objectName: "videoCover"
                        property real coverRadius: 7
                        readonly property bool on: whover.hovered
                        x: (wbtn.width - width) / 2
                        y: 38
                        width: wtipText.implicitWidth + 18
                        height: wtipText.implicitHeight + 10
                        radius: 7
                        color: Theme.popover
                        border.width: 1
                        border.color: Theme.light ? Theme.dockBorder : Theme.stroke2
                        opacity: on ? 1 : 0
                        visible: opacity > 0
                        scale: on ? 1 : 0.85
                        transformOrigin: Item.Top
                        Behavior on opacity { NumberAnimation { duration: Theme.d(150) } }
                        Behavior on scale { NumberAnimation { duration: Theme.d(300); easing.bezierCurve: Theme.spring } }
                        Text { renderType: Theme.textRender;
                            id: wtipText
                            anchors.centerIn: parent
                            text: wbtn.modelData.tip
                            color: Theme.t1
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                        }
                    }
                    HoverHandler { id: whover; cursorShape: Qt.PointingHandCursor }
                    TapHandler {
                        id: wtap
                        gesturePolicy: TapHandler.WithinBounds
                        onTapped: {
                            if (wbtn.modelData.id === "min") dockRoot.requestMinimize()
                            else if (wbtn.modelData.id === "max") dockRoot.requestMaximize()
                            else dockRoot.requestClose()
                        }
                    }
                }
            }
        }
    }
}
