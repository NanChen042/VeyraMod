// .sub — the nested collapsible panel inside an accordion body.
//
// From pages.css .editor .sub: a slim rounded strip whose summary row shows the
// group name, an item count on the right, and a chevron that flips when open.
// The design uses one for each advanced group (模型参数 6 项, 增强变化量 5 项,
// 实验 2 项).
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Keyboard.js" as K

Rectangle {
    id: sub
    property string label: ""
    property int count: 0
    property bool expanded: false
    property bool instantExpansion: false
    default property alias content: inner.data

    implicitHeight: header.implicitHeight + (expanded ? inner.implicitHeight + 6 : 0) + 1
    radius: 0
    color: "transparent"
    clip: true
    Behavior on implicitHeight {
        enabled: !sub.instantExpansion
        NumberAnimation { duration: Theme.d(360); easing.bezierCurve: Theme.springSoft }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 1
        color: Theme.stroke
    }

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 1
        spacing: 0

        Item {
            id: header
            Layout.fillWidth: true
            implicitHeight: Math.max(32, groupLabel.implicitHeight + 10)
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 2
                anchors.rightMargin: 2
                spacing: 8
                Text {
                    Layout.fillWidth: true
                    id: groupLabel
                    Layout.minimumWidth: 0
                    wrapMode: Text.Wrap
                    text: sub.label
                    color: subHover.hovered ? Theme.t1 : Theme.t2
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.fsSmall
                    font.weight: Font.Medium
                    renderType: Theme.textRender
                }
                Text {
                    visible: sub.count > 0
                    text: sub.count + qsTr(" 项")
                    color: Theme.t3
                    font.family: Theme.fontUi
                    font.pixelSize: 11
                    renderType: Theme.textRender
                }
                VIcon {
                    name: "down"
                    size: 13
                    color: subHover.hovered ? Theme.accent : Theme.t3
                    rotation: sub.expanded ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: Theme.d(260); easing.bezierCurve: Theme.spring } }
                }
            }
            HoverHandler { id: subHover; cursorShape: Qt.PointingHandCursor }
            function toggle() { sub.expanded = !sub.expanded }
            TapHandler { gesturePolicy: TapHandler.WithinBounds; longPressThreshold: 0; onTapped: header.toggle() }
            // Keyboard and screen readers, as VAccordion's header.
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: sub.label
            Accessible.description: sub.expanded ? qsTr("已展开") : qsTr("已收起")
            Accessible.onPressAction: header.toggle()
            Keys.onShortcutOverride: event => event.accepted = K.isActivateKey(event)
            Keys.onPressed: event => K.activate(event, () => header.toggle())
            VFocusRing { anchors.margins: 1; radius: 8 }
        }

        ColumnLayout {
            id: inner
            Layout.fillWidth: true
            Layout.leftMargin: 2
            Layout.rightMargin: 2
            Layout.bottomMargin: 6
            spacing: 2
            visible: sub.expanded
        }
    }
}
