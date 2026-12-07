// Unified enterprise tooltip component (Linear / Apple dark pill styling).
import QtQuick
import QtQuick.Controls

ToolTip {
    id: tip
    leftPadding: 10
    rightPadding: 10
    topPadding: 6
    bottomPadding: 6
    margins: 8

    background: Rectangle {
        radius: 7
        color: Theme.light ? "#18181B" : Theme.dusk ? "#24213A" : "#222228"
        border.width: 1
        border.color: Theme.light ? Qt.rgba(1, 1, 1, 0.08) : Theme.stroke2
    }

    contentItem: Item {
        implicitWidth: Math.min(320, Math.ceil(tipMeasure.implicitWidth))
        implicitHeight: Math.ceil(tipLabel.implicitHeight)
        Text {
            id: tipMeasure
            visible: false
            text: tip.text
            font: tipLabel.font
        }
        Text {
            id: tipLabel
            width: parent.width
            text: tip.text
            color: Theme.light ? "#F9FAFB" : Theme.t1
            font.family: Theme.fontUi
            font.pixelSize: Theme.fsSmall
            font.weight: Font.Normal
            renderType: Theme.textRender
            wrapMode: Text.Wrap
        }
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: Theme.d(110); easing.type: Easing.OutCubic }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: Theme.d(80); easing.type: Easing.OutCubic }
    }
}
