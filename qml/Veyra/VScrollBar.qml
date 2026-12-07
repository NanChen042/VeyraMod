// The one scrollbar style: a thin rounded thumb, no track or arrows (the
// prototype's thin CSS scrollbar). The platform style drew a white Windows bar.
import QtQuick
import QtQuick.Controls.Basic as Basic

Basic.ScrollBar {
    id: bar
    property bool wide: false
    implicitWidth: wide ? 7 : 5
    implicitHeight: wide ? 7 : 5
    padding: 1
    minimumSize: 0.08
    contentItem: Rectangle {
        implicitWidth: 4
        implicitHeight: 4
        radius: 2
        visible: bar.size < 1
        color: bar.pressed ? Theme.t2 : bar.hovered ? Theme.tint(0.32) : Theme.tint(0.16)
        Behavior on color { ColorAnimation { duration: Theme.d(150) } }
    }
    background: Item {}
}
