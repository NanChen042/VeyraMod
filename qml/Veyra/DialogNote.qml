// Shared dialog inline note; subtle neutral elevation without heavy tint.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    property string text: ""
    Layout.fillWidth: true
    Layout.topMargin: 8
    implicitHeight: noteText.implicitHeight + 16
    radius: Theme.rCtl
    color: Theme.tint(0.05)
    border.width: 0
    Text {
        id: noteText
        anchors.fill: parent
        anchors.margins: 9
        text: parent.text
        color: Theme.t2
        font.family: Theme.fontUi
        font.pixelSize: Theme.fsSmall
        renderType: Theme.textRender
        wrapMode: Text.WordWrap
    }
}
