// Professional-view reusable presentation component: clean borderless add-layer row.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: addLayer
    property string label: ""
    property string note: ""
    property bool full: false
    signal add()
    Layout.fillWidth: true
    Layout.topMargin: 4
    implicitHeight: 34
    radius: 6
    opacity: full ? 0.42 : 1
    color: addHover.hovered && !full ? Theme.accentSoft : Theme.tint(Theme.light ? 0.035 : 0.04)
    border.width: 0
    Behavior on color { ColorAnimation { duration: Theme.d(140) } }

    Row {
        anchors.centerIn: parent
        spacing: 6
        Text {
            renderType: Theme.textRender
            text: addLayer.label
            color: addHover.hovered && !addLayer.full ? Theme.accent : Theme.t2
            font.family: Theme.fontUi
            font.pixelSize: Theme.fsSmall
            font.weight: Font.Medium
        }
        Text {
            renderType: Theme.textRender
            anchors.baseline: parent.children[0].baseline
            text: addLayer.note
            color: Theme.t3
            font.family: Theme.fontUi
            font.pixelSize: 11
        }
    }
    HoverHandler { id: addHover; cursorShape: addLayer.full ? Qt.ArrowCursor : Qt.PointingHandCursor }
    TapHandler {
        enabled: !addLayer.full
        onTapped: addLayer.add()
    }
}
