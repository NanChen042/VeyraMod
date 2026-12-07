import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Keyboard.js" as K
Rectangle {
    id: seg
    property var options: []      // [{ id, label }]
    property string current: ""
    signal picked(string id)

    implicitWidth: segRow.implicitWidth + 6
    implicitHeight: 32
    radius: Theme.rCtl
    color: Theme.light ? "#F1F3F6" : Theme.tint(0.06)
    border.width: 0

    readonly property int currentIndex: {
        for (var i = 0; i < options.length; ++i)
            if (options[i].id === current) return i
        return -1
    }
    // itemAt() is not a notifying call; reading count re-runs this once the Repeater
    // has built its buttons (otherwise it stays null from the first evaluation).
    readonly property Item currentItem: (segRepeater.count > 0 && currentIndex >= 0) ? segRepeater.itemAt(currentIndex) : null

    // Read by the motion probe (G0.5): where the indicator is, and where it is going.
    readonly property real indicatorX: indicator.x
    readonly property real targetX: currentItem ? segRow.x + currentItem.x : 3

    // .seg-ind: one indicator slides under the chosen button (transform and width,
    // .5s --spring), instead of each button lighting its own background.
    Rectangle {
        id: indicator
        visible: seg.currentItem !== null && seg.currentItem.width > 0
        x: seg.currentItem ? segRow.x + seg.currentItem.x : 3
        y: 3
        width: seg.currentItem ? seg.currentItem.width : 0
        height: 26
        radius: 4
        color: Theme.light ? "#FFFFFF" : Theme.card3
        Behavior on x { NumberAnimation { duration: Theme.d(160); easing.type: Easing.OutCubic } }
        Behavior on width { NumberAnimation { duration: Theme.d(160); easing.type: Easing.OutCubic } }
        border.width: 1
        border.color: Theme.light ? Theme.stroke2 : Theme.stroke2
    }

    RowLayout {
        id: segRow
        anchors.centerIn: parent
        spacing: 0
        Repeater {
            id: segRepeater
            model: seg.options
            delegate: Item {
                required property var modelData
                enabled: modelData.disabled !== true
                opacity: enabled ? 1 : 0.4
                implicitWidth: segContent.implicitWidth + 20
                implicitHeight: 24
                // { id, label, icon? }: the design's 列表 / 节点 toggle carries icons.
                Row {
                    id: segContent
                    anchors.centerIn: parent
                    spacing: 6
                    VIcon {
                        visible: (modelData.icon || "").length > 0
                        anchors.verticalCenter: parent.verticalCenter
                        name: modelData.icon || ""
                        size: 13
                        color: segLabel.color
                    }
                    Text {
                        id: segLabel
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label
                        color: seg.current === modelData.id ? Theme.t1 : Theme.t2
                        Behavior on color { ColorAnimation { duration: Theme.d(200) } }
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsBody
                        font.weight: Font.Medium
                        renderType: Theme.textRender
                    }
                }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { enabled: parent.enabled; gesturePolicy: TapHandler.WithinBounds; grabPermissions: PointerHandler.TakeOverForbidden; longPressThreshold: 0; onTapped: seg.picked(modelData.id) }
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.label
                Accessible.checkable: true
                Accessible.checked: seg.current === modelData.id
                Accessible.onPressAction: if (enabled) seg.picked(modelData.id)
            }
        }
    }

    // Keyboard: Tab reaches the group, Left/Right pick the neighbouring enabled
    // option (the window's seek shortcuts wait while it has focus).
    function step(direction) {
        const n = options.length
        if (n === 0) return
        let i = currentIndex < 0 ? (direction > 0 ? -1 : n) : currentIndex
        for (let k = 0; k < n; ++k) {
            i += direction
            if (i < 0 || i >= n) return
            if (options[i].disabled !== true) { picked(options[i].id); return }
        }
    }
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Grouping
    Accessible.name: K.rowLabel(seg)
    Keys.onShortcutOverride: event => {
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) event.accepted = true
    }
    Keys.onLeftPressed: seg.step(-1)
    Keys.onRightPressed: seg.step(1)
    VFocusRing {}
}
