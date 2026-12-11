import QtQuick
import QtQuick.Controls

Rectangle {
    id: banner
    // The native video host subtracts visible videoCover items from its region.
    objectName: "videoCover"
    property real coverRadius: 10
    property string version: ""
    property bool canAutoUpdate: false
    property bool shown: false
    property real maxWidth: 520
    signal openRequested()
    signal updateNowRequested()
    TextMetrics {
        id: messageMetrics
        font: message.font
        text: message.text
    }
    width: Math.min(Math.max(280, Math.ceil(messageMetrics.advanceWidth) + (canAutoUpdate ? 168 : 84)), Math.max(280, maxWidth))
    height: Math.max(40, message.implicitHeight + 18)
    radius: 10
    color: Theme.light ? "#FFFFFF" : Theme.popover
    border.width: 1
    border.color: Theme.light ? Theme.stroke2 : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.35)
    opacity: shown ? 1 : 0
    visible: opacity > 0.01
    transform: Translate {
        y: banner.shown ? 0 : -8
        Behavior on y { NumberAnimation { duration: Theme.d(240); easing.type: Easing.OutCubic } }
    }
    Behavior on opacity { NumberAnimation { duration: Theme.d(180); easing.type: Easing.OutCubic } }
    function show(value) { version = value; shown = true; dismissTimer.restart() }
    function dismiss() { shown = false; dismissTimer.stop() }
    // One-shot only: idle UI and playback render rates are unchanged.
    Timer { id: dismissTimer; interval: 10000; onTriggered: banner.shown = false }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: { banner.openRequested(); banner.dismiss() }
    }
    VIcon {
        id: badgeIcon
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        name: "info"
        size: 15
        color: Theme.accent
    }
    Text {
        id: message
        anchors.left: badgeIcon.right
        anchors.leftMargin: 8
        anchors.right: actionRow.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: banner.canAutoUpdate
            ? qsTr("发现新版本 %1，支持一键自动更新").arg(banner.version)
            : qsTr("发现新版本 %1，点击查看更新").arg(banner.version)
        color: Theme.t1
        font.family: Theme.fontUi
        font.pixelSize: Theme.fsBody
        font.weight: Font.Medium
        renderType: Theme.textRender
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
    }
    Row {
        id: actionRow
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        VButton {
            objectName: "update-install-now"
            visible: banner.canAutoUpdate
            primary: true
            implicitHeight: 26
            text: qsTr("立即更新")
            onClicked: { banner.updateNowRequested(); banner.dismiss() }
        }
        VButton {
            id: closeButton
            objectName: "update-dismiss"
            implicitWidth: 26
            implicitHeight: 26
            icon: true
            iconName: "x"
            ghost: true
            tip: qsTr("关闭")
            onClicked: banner.dismiss()
        }
    }
}
