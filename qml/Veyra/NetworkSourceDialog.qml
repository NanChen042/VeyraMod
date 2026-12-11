// network dialog: source/settings logic is owned by this component.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

DialogLayer {
    id: networkDialog
    objectName: "network-dialog"
    key: "network"
    glyph: "cast"
    title: qsTr("播放地址")
    sub: qsTr("直接打开 HTTP、HTTPS、RTSP、RTP 或 UDP 视频流")
    dialogWidth: 640
    enterTriggersPrimary: true
    onOpened: Qt.callLater(() => {
        if (networkDialog.shown) networkAddress.focusEditor()
    })
    actions: [{label:qsTr("取消")},{label:qsTr("打开"),primary:true,icon:"play"}]
    onActionTriggered: label => {
        if(label!==qsTr("打开")){dialogHost.close();return}
        if(veyra.openNetworkAddress(networkAddress.text))dialogHost.close()
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8
        DialogTextField {
            id: networkAddress
            objectName: "network-address"
            Layout.fillWidth: true
            implicitHeight: 36
            placeholder: "https://… / rtsp://… / rtp://… / udp://…"
        }
        Text {
            renderType: Theme.textRender
            Layout.fillWidth: true
            text: qsTr("支持直接视频直链（MP4/MKV/M3U8）与 IPTV 直播流；RTP / UDP 的 MPEG-TS 地址需包含端口。")
            wrapMode: Text.Wrap
            color: Theme.t3
            font.family: Theme.fontUi
            font.pixelSize: Theme.fsSmall
        }
    }
    DialogGroup {
        Layout.topMargin: 16
        VRow {
            label: qsTr("直播时移")
            hint: qsTr("缓存最近直播画面以支持暂停回看（最多占 256 MiB 内存，高码率时回看时长缩短）")
            VSeg {
                objectName: "network-timeshift"
                options: [{id:"0",label:qsTr("关闭","off")},{id:"60",label:qsTr("1 分钟")},
                          {id:"120",label:qsTr("2 分钟")},{id:"300",label:qsTr("5 分钟")}]
                current: String(veyra.preferences.networkTimeshift || 0)
                onPicked: id => veyra.setPreference("networkTimeshift", Number(id))
            }
        }
    }
}
