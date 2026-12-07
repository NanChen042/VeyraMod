// Reusable collapsible drawer for secondary / advanced settings across dialogs and pages.
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: section
    property string title: qsTr("高级选项")
    property string subtitle: ""
    property bool open: false
    signal toggled(bool isOpen)
    default property alias content: bodyColumn.data

    Layout.fillWidth: true
    Layout.topMargin: 12
    implicitHeight: layout.implicitHeight + 8
    radius: 0
    color: "transparent"
    border.width: 0

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 1
        color: Theme.stroke
    }

    ColumnLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 10
        spacing: section.open ? 6 : 0

        Item {
            id: header
            Layout.fillWidth: true
            implicitHeight: Math.max(34, headerRow.implicitHeight + 8)
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.bottomMargin: 1
                radius: Theme.rCtl
                color: headerTap.pressed ? Theme.tint(0.08) : Theme.tint(0.045)
                opacity: (headerHover.hovered || headerTap.pressed) ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.d(140); easing.type: Easing.OutCubic } }
            }
            RowLayout {
                id: headerRow
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                spacing: 12
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 2
                    Text {
                        Layout.fillWidth: true
                        text: section.title
                        color: Theme.t1
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsBody
                        font.weight: Font.Medium
                        renderType: Theme.textRender
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: section.subtitle.length > 0 && !section.open
                        text: section.subtitle
                        color: Theme.t3
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsSmall
                        renderType: Theme.textRender
                        elide: Text.ElideRight
                    }
                }
                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 4
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: section.open ? qsTr("收起") : qsTr("展开")
                        color: headerHover.hovered ? Theme.accent : Theme.t3
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsSmall
                        font.weight: Font.Medium
                        renderType: Theme.textRender
                    }
                    VIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "right"
                        size: 13
                        color: headerHover.hovered ? Theme.accent : Theme.t3
                        rotation: section.open ? 90 : 0
                        Behavior on rotation { NumberAnimation { duration: Theme.d(180); easing.type: Easing.OutCubic } }
                    }
                }
            }
            HoverHandler { id: headerHover; cursorShape: Qt.PointingHandCursor }
            TapHandler {
                id: headerTap
                onTapped: {
                    section.open = !section.open
                    section.toggled(section.open)
                }
            }
        }

        Item {
            id: drawerClip
            Layout.fillWidth: true
            clip: true
            implicitHeight: section.open ? bodyColumn.implicitHeight : 0
            Layout.preferredHeight: implicitHeight
            visible: implicitHeight > 0.5 || section.open
            opacity: section.open ? 1 : 0
            Behavior on implicitHeight {
                NumberAnimation { duration: Theme.d(260); easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
                NumberAnimation { duration: Theme.d(200); easing.type: Easing.OutCubic }
            }

            ColumnLayout {
                id: bodyColumn
                anchors.left: parent.left
                anchors.right: parent.right
                y: section.open ? 0 : -6
                spacing: 2
                Behavior on y {
                    NumberAnimation { duration: Theme.d(260); easing.type: Easing.OutCubic }
                }
            }
        }
    }
}
