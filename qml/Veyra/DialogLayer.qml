// Shared dialog presentation; extracted without changing geometry or motion.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Keyboard.js" as K

Rectangle {
    id: dlg
    required property Item dialogHost
    property string title: ""
    property string sub: ""
    property string glyph: ""
    property int dialogWidth: 640
    // Optional fixed dialog height (enterprise standard: expandable sections scroll inside
    // without ever stretching or jumping the modal frame).
    property int dialogHeight: 0
    property real minimumBodyWidth: dialogWidth - 48
    readonly property real bodyWidth: Math.max(1, width - 48)
    property var actions: []
    // dialogs.js `foot`: a quiet note at the left of the button row.
    property string foot: ""
    // The dialog's live status (pairing, connecting, an error): shown under the
    // header, outside the scrolling body, so it is always in view.
    property string status: ""
    property bool statusBusy: false
    default property alias body: bodyCol.data
    signal actionTriggered(string label)
    readonly property alias bodyViewport: bodyScroll
    readonly property Item primaryAction: {
        for (let i = 0; i < actionButtons.count; ++i) {
            const button = actionButtons.itemAt(i)
            if (button && button.primary) return button
        }
        return null
    }
    property bool instantTransition: false

    // Which dialog key shows this layer.
    property string key: ""
    readonly property bool shown: key.length > 0 && dialogHost.dialog === key
    // M17: .dlg scale .9 -> 1 and translate 0 14px -> 0 over .55s --spring inside the
    // scrim's .2s fade; closing runs the same back while the scrim fades out.
    property real motionS: 0.9
    property real motionDy: 14
    // Esc closes the dialog, and (where a dialog opts in) Enter runs its primary
    // action. The dialog takes focus when it opens, unless a field inside it
    // already has it, so these keys reach it before the window's shortcuts;
    // focus goes back to where it was when it closes.
    property bool enterTriggersPrimary: false
    property Item focusBefore: null
    property bool focusTracked: false
    function containsFocus() { return K.contains(dlg, dlg.Window.activeFocusItem) }
    // Deferred, so it may run after a confirmation opened over the dialog: leave
    // focus with whatever modal is on top.
    function takeFocus() { if (dlg.shown && !dlg.containsFocus() && K.isTopTrap(dlg)) dlg.forceActiveFocus() }
    function captureFocusOnOpen() {
        if (focusTracked) return
        focusTracked = true
        // The opener (a dock button, a focused control) gets focus back later.
        focusBefore = K.contains(dlg, dlg.Window.activeFocusItem) ? null : dlg.Window.activeFocusItem
        Qt.callLater(takeFocus)
    }
    function releaseFocusOnClose() {
        if (!focusTracked) return
        focusTracked = false
        if (containsFocus()) K.restoreFocus(focusBefore, dlg.Window.window ? dlg.Window.window.contentItem : null)
        focusBefore = null
    }
    Keys.onShortcutOverride: event => {
        if (dlg.shown && (event.key === Qt.Key_Escape
                          || (dlg.enterTriggersPrimary && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter))))
            event.accepted = true
    }
    Keys.onEscapePressed: event => { event.accepted = true; dialogHost.close() }
    // Tab and Shift+Tab wrap inside the open dialog. Focus that left it would sit
    // on a control hidden under the scrim, and Esc would no longer close it.
    // These handlers cover Tab while the dialog itself (or a field that does not
    // take Tab) has focus; the trap covers a focused button moving it out.
    TabTrap { active: dlg.shown }
    Keys.onTabPressed: event => dlg.cycleFocus(event, true)
    Keys.onBacktabPressed: event => dlg.cycleFocus(event, false)
    function cycleFocus(event, forward) {
        if (!dlg.shown) { event.accepted = false; return }
        event.accepted = true
        K.focusNextInside(dlg, dlg.Window.activeFocusItem, forward)
    }
    Keys.onReturnPressed: event => dlg.triggerPrimary(event)
    Keys.onEnterPressed: event => dlg.triggerPrimary(event)
    function triggerPrimary(event) {
        if (!dlg.enterTriggersPrimary || !dlg.primaryAction || !dlg.primaryAction.enabled) { event.accepted = false; return }
        event.accepted = true
        dlg.primaryAction.activate()
    }
    // Each time the dialog is shown, including when its Loader creates it already shown.
    // The 2.2.3 lazy dialogs are created by the open itself, so a dialogChanged /
    // shownChanged handler never saw that open: device, host and window lists were not
    // refreshed (stabilisation 2026-11-29). Open-time work hooks onOpened instead.
    signal opened()
    Component.onCompleted: {
        if (shown) {
            captureFocusOnOpen()
            Qt.callLater(dlg.opened)
            if (instantTransition) {
                motionS = 1
                motionDy = 0
                dialogHost.motionScale = 1
            } else {
                motionS = 0.9
                motionDy = 14
                enterAnim.restart()
            }
        }
    }
    Component.onDestruction: releaseFocusOnClose()
    onShownChanged: {
        if (shown) {
            captureFocusOnOpen()
            opened()
        } else {
            releaseFocusOnClose()
        }
        if (instantTransition) {
            enterAnim.stop()
            exitAnim.stop()
            motionS = 1
            motionDy = 0
            if (shown) dialogHost.motionScale = 1
        } else if (shown) {
            motionS = 0.9
            motionDy = 14
            enterAnim.restart()
        } else {
            exitAnim.restart()
        }
    }
    onMotionSChanged: if (shown) dialogHost.motionScale = motionS
    ParallelAnimation {
        id: enterAnim
        NumberAnimation { target: dlg; property: "motionS"; to: 1; duration: Theme.d(550); easing.bezierCurve: Theme.spring }
        NumberAnimation { target: dlg; property: "motionDy"; to: 0; duration: Theme.d(550); easing.bezierCurve: Theme.spring }
    }
    ParallelAnimation {
        id: exitAnim
        NumberAnimation { target: dlg; property: "motionS"; to: 0.9; duration: Theme.d(550); easing.bezierCurve: Theme.spring }
        NumberAnimation { target: dlg; property: "motionDy"; to: 14; duration: Theme.d(550); easing.bezierCurve: Theme.spring }
    }
    opacity: shown ? 1 : 0
    visible: shown || opacity > 0
    // A closed dialog leaves the scene. Its live bindings (capture preview, fps text)
    // kept changing while hidden and Qt redrew the window for each change, ~40 times
    // a second during capture; OBS game capture then held the UI instead of the video.
    // Keyed on shown/opacity, never on visible: an item without a parent always
    // reads invisible, so "visible ? host : null" never brought a dialog back.
    parent: (shown || opacity > 0) ? dialogHost : null
    Behavior on opacity {
        enabled: !dlg.instantTransition
        NumberAnimation { duration: Theme.d(200) }
    }
    transform: [
        Scale { origin.x: dlg.width / 2; origin.y: dlg.height / 2; xScale: dlg.motionS; yScale: dlg.motionS },
        Translate { y: dlg.motionDy }
    ]
    // Cut out of the native video window (main.cpp syncVideoCovers). The flag,
    // not the objectName: each dialog below names itself for tests.
    objectName: "videoCover"
    readonly property bool videoCover: true
    property real coverRadius: 10

    // Centred by position, not anchors: the parent is null while closed.
    x: Math.round((dialogHost.width - width) / 2)
    y: Math.round((dialogHost.height - height) / 2)
    width: Math.max(1, Math.min(dialogWidth, dialogHost.width - 24))
    // Fixed height when dialogHeight > 0 so expanding drawers/sections never stretches
    // or jumps the modal; otherwise tightly wrap content up to a balanced 600px cap.
    implicitHeight: dialogHeight > 0
        ? Math.min(dialogHeight, dialogHost.height - 40)
        : Math.min(600, dialogHost.height - 40,
                   headerWrap.implicitHeight + bodyScroll.contentHeight + 22 + footerWrap.implicitHeight + 2
                   + (statusRow.visible ? statusRow.implicitHeight + 12 : 0))
    height: implicitHeight
    // Swallow all pointer & wheel events on the panel so nothing leaks to the scrim.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: wheel => wheel.accepted = true; z: -1 }
    radius: 10
    color: Theme.dialog
    border.width: 1
    border.color: Theme.stroke2

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Item {
            id: headerWrap
            Layout.fillWidth: true
            implicitHeight: header.implicitHeight + 30
            RowLayout {
                id: header
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 24
                anchors.rightMargin: 20
                spacing: 10
                Rectangle {
                    visible: dlg.glyph.length > 0
                    implicitWidth: 34
                    implicitHeight: 34
                    radius: 8
                    color: Theme.accentSoft
                    border.width: 1
                    border.color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, Theme.light ? 0.18 : 0.24)
                    VIcon {
                        id: dlgHeaderIcon
                        anchors.centerIn: parent
                        readonly property string fillCandidate: dlg.glyph + "_fill"
                        name: dlgHeaderIcon.hasFill ? fillCandidate : dlg.glyph
                        readonly property bool hasFill: ["video","info","list","gauge","music","monitor","cast","trash","settings","import","activity","cc","layers","plus"].indexOf(dlg.glyph) >= 0
                        size: 18
                        color: Theme.accent
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: dlg.title
                        color: Theme.t1
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsH2
                        font.weight: Font.DemiBold; font.variableAxes: Theme.axesDemiBold
                        renderType: Theme.textRender
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: dlg.sub.length > 0
                        text: dlg.sub
                        color: Theme.t3
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsSmall
                        renderType: Theme.textRender
                        wrapMode: Text.WordWrap
                    }
                }
                VButton { icon: true; iconName: "x"; ghost: true; tip: qsTr("关闭"); onClicked: dialogHost.close() }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.stroke
            opacity: bodyScroll.contentY > 2 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.d(140) } }
        }

        Rectangle {
            id: statusRow
            objectName: dlg.objectName + "-status"
            visible: dlg.status.length > 0
            Layout.fillWidth: true
            Layout.topMargin: 12
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            implicitHeight: statusInner.implicitHeight + 14
            radius: Theme.rCtl
            color: Theme.tint(0.05)
            RowLayout {
                id: statusInner
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                anchors.topMargin: 7
                anchors.bottomMargin: 7
                spacing: 8
                VSpinner {
                    visible: dlg.statusBusy
                    size: 14
                    color: Theme.accent
                }
                Text {
                    Layout.fillWidth: true
                    text: dlg.status
                    color: Theme.t2
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.fsSmall
                    renderType: Theme.textRender
                    wrapMode: Text.WordWrap
                }
            }
        }

        Flickable {
            id: bodyScroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: 14
            Layout.bottomMargin: 8
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            readonly property bool vScrollNeeded: contentHeight > height + 1
            // Very narrow film windows still need access to fixed-width device
            // address and format controls. Keep the header and actions in view.
            contentWidth: dlg.width < 520 ? Math.max(dlg.bodyWidth, dlg.minimumBodyWidth) : dlg.bodyWidth
            contentHeight: bodyCol.implicitHeight + (contentWidth > dlg.bodyWidth ? 12 : 0)
            flickableDirection: Flickable.AutoFlickIfNeeded
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            ScrollBar.vertical: VScrollBar { }
            ScrollBar.horizontal: VScrollBar { wide: true }
            ColumnLayout {
                id: bodyCol
                // Only reserve scrollbar room when scrolling is actually needed, keeping
                // left and right margins perfectly symmetrical on single-screen modals.
                width: Math.max(1, bodyScroll.contentWidth - (bodyScroll.vScrollNeeded ? 10 : 0))
                spacing: 0
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.stroke
            opacity: bodyScroll.vScrollNeeded && (bodyScroll.contentY + bodyScroll.height < bodyScroll.contentHeight - 2) ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.d(140) } }
        }

        Item {
            id: footerWrap
            Layout.fillWidth: true
            implicitHeight: footer.implicitHeight + 28
            RowLayout {
                id: footer
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                spacing: 8
                Text {
                    objectName: "dialog-foot"
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    visible: dlg.foot.length > 0
                    text: dlg.foot
                    color: Theme.t3
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.fsSmall
                    renderType: Theme.textRender
                    elide: Text.ElideRight
                }
                Item { Layout.fillWidth: true; visible: dlg.foot.length === 0 }
                Repeater {
                    id: actionButtons
                    model: dlg.actions
                    delegate: VButton {
                        required property var modelData
                        Layout.maximumWidth: Math.max(0, (dlg.width - 48 - Math.max(0, actionButtons.count - 1) * footer.spacing)
                            / Math.max(1, actionButtons.count))
                        text: modelData.label
                        iconName: modelData.icon || ""
                        primary: modelData.primary === true
                        enabled: modelData.enabled !== false
                        onClicked: dlg.actionTriggered(modelData.label)
                    }
                }
            }
        }
    }
}
