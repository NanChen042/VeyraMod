import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import QtQuick.Layouts

Popup {
    id: dialog
    parent: Overlay.overlay
    // The cinema controls live in a non-activating, masked tool window. An
    // independent popup accepts keyboard focus and cannot be cut off by its mask.
    popupType: Popup.Window
    width: Math.min(380, parent ? parent.width-32 : 380)
    height: body.implicitHeight+44
    x: parent ? (parent.width-width)/2 : 0
    y: parent ? (parent.height-height)/2 : 0
    padding: 22
    modal: true
    dim: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    property string errorText: ""
    function applyRate() {
        if (!input.acceptableInput) { errorText=qsTr("请输入 0.25～4.00 之间的倍速"); return }
        const rate=Number(input.text)
        veyra.playbackRate=rate
        if (Math.abs(veyra.playbackRate-rate)>0.000001) { errorText=qsTr("当前播放状态无法修改倍速"); return }
        close()
    }
    onOpened: {
        errorText=""
        input.text=Number(veyra.playbackRate).toFixed(2)
        input.forceActiveFocus(); input.selectAll()
    }
    background: Rectangle {
        objectName: "videoCover"
        property real coverRadius: 10
        radius: 10; color: Theme.dialog
        border.width: 1; border.color: Theme.stroke2
    }
    contentItem: ColumnLayout {
        id: body
        spacing: 14
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Rectangle {
                implicitWidth: 34; implicitHeight: 34; radius: 8
                color: Theme.accentSoft
                border.width: 1; border.color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, Theme.light ? 0.18 : 0.24)
                VIcon { anchors.centerIn: parent; name: "gauge_fill"; size: 18; color: Theme.accent }
            }
            Text { Layout.fillWidth: true; text: qsTr("自定义播放速度"); color: Theme.t1; font.family: Theme.fontUi; font.pixelSize: Theme.fsH2; font.weight: Font.DemiBold; renderType: Theme.textRender }
            VButton { icon: true; iconName: "x"; ghost: true; tip: qsTr("关闭"); onClicked: dialog.close() }
        }
        Text { text: qsTr("范围 0.25～4.00 倍，保持原有音调"); color: Theme.t2; font.family: Theme.fontUi; font.pixelSize: Theme.fsSmall; renderType: Theme.textRender }
        Basic.TextField {
            id: input
            objectName: dialog.objectName+"-input"
            Accessible.name: qsTr("播放倍速")
            Layout.fillWidth: true
            implicitHeight: 38
            color: Theme.t1; font.family: Theme.fontMono; font.pixelSize: 16
            renderType: Theme.textRender
            selectByMouse: true
            validator: DoubleValidator { bottom: veyra.minimumPlaybackRate; top: veyra.maximumPlaybackRate; decimals: 2; notation: DoubleValidator.StandardNotation; locale: "C" }
            background: Rectangle { radius: Theme.rCtl; color: Theme.light ? "#F3F4F6" : Theme.tint(0.06); border.width: input.activeFocus ? 1 : 0; border.color: Theme.accent }
            onAccepted: dialog.applyRate()
        }
        Text { Layout.fillWidth: true; visible: dialog.errorText.length>0; text: dialog.errorText; color: Theme.err; font.family: Theme.fontUi; font.pixelSize: Theme.fsSmall; renderType: Theme.textRender; wrapMode: Text.WordWrap }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Item { Layout.fillWidth: true }
            VButton { objectName: dialog.objectName+"-cancel"; text: qsTr("取消"); onClicked: dialog.close() }
            VButton { objectName: dialog.objectName+"-apply"; text: qsTr("应用"); primary: true; onClicked: dialog.applyRate() }
        }
    }
}
