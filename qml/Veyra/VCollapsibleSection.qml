// Reusable collapsible drawer for secondary / advanced settings across dialogs and pages.
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: section
    property string title: qsTr("高级选项")
    property string subtitle: ""
    property bool open: false
    default property alias content: bodyColumn.data

    Layout.fillWidth: true
    Layout.topMargin: 12
    implicitHeight: layout.implicitHeight + 12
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
        spacing: section.open ? 8 : 0

        Item {
            id: header
            Layout.fillWidth: true
            implicitHeight: Math.max(30, headerRow.implicitHeight)
            RowLayout {
                id: headerRow
                anchors.fill: parent
                spacing: 8
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: section.title
                        color: Theme.t1
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsBody
                        font.weight: Font.Medium
                        renderType: Theme.textRender
                    }
                    Text {
                        visible: section.subtitle.length > 0 && !section.open
                        text: section.subtitle
                        color: Theme.t3
                        font.family: Theme.fontUi
                        font.pixelSize: Theme.fsSmall
                        renderType: Theme.textRender
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
                Text {
                    text: section.open ? qsTr("收起") : qsTr("展开")
                    color: headerHover.hovered ? Theme.accent : Theme.t3
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.fsSmall
                    font.weight: Font.Medium
                    renderType: Theme.textRender
                }
                VIcon {
                    name: "right"
                    size: 13
                    color: headerHover.hovered ? Theme.accent : Theme.t3
                    rotation: section.open ? 90 : 0
                    Behavior on rotation { NumberAnimation { duration: Theme.d(180); easing.type: Easing.OutCubic } }
                }
            }
            HoverHandler { id: headerHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: section.open = !section.open }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.stroke
            visible: section.open
        }

        ColumnLayout {
            id: bodyColumn
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            visible: section.open
            spacing: 0
        }
    }
}
