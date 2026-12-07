import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import QtQuick.Layouts

Popup {
    id: picker
    objectName: "capture-legacy-picker"
    property var formats: []
    property string selectedKey: ""
    property var filtered: []
    signal selected(string key)
    parent: Overlay.overlay
    modal: true
    focus: true
    width: Math.min(720, Math.max(1, parent ? parent.width - 32 : 640))
    height: Math.min(560, Math.max(1, parent ? parent.height - 32 : 480))
    x: parent ? Math.round((parent.width - width) / 2) : 0
    y: parent ? Math.round((parent.height - height) / 2) : 0
    padding: 0
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    background: Rectangle { readonly property bool videoCover: picker.visible; readonly property real coverRadius: 10; color: Theme.dialog; radius: 10; border.width: 1; border.color: Theme.stroke2 }

    function applySearch() {
        const words = search.text.toLowerCase().trim().split(/\s+/).filter(w => w.length)
        const snapshot = formats
        filtered = words.length ? snapshot.filter(f => {
            const label = f.label.toLowerCase()
            return words.every(w => label.indexOf(w) >= 0)
        }) : snapshot
    }
    onFormatsChanged: if (visible) applySearch()
    onOpened: { search.text = ""; applySearch(); search.forceActiveFocus() }
    onClosed: filtered = []
    Timer { id: searchDelay; interval: 150; onTriggered: picker.applySearch() }

    contentItem: ColumnLayout {
        spacing: 0
        Item {
            Layout.fillWidth: true
            implicitHeight: pickerHdr.implicitHeight + 30
            RowLayout {
                id: pickerHdr
                anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 24; anchors.rightMargin: 20
                spacing: 10
                Rectangle {
                    implicitWidth: 34; implicitHeight: 34; radius: 8
                    color: Theme.accentSoft
                    border.width: 1; border.color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, Theme.light ? 0.18 : 0.24)
                    VIcon { anchors.centerIn: parent; name: "list_fill"; size: 18; color: Theme.accent }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text { Layout.fillWidth: true; text: qsTr("旧版格式列表"); color: Theme.t1; font.family: Theme.fontUi; font.pixelSize: Theme.fsH2; font.weight: Font.DemiBold; renderType: Theme.textRender }
                    Text { Layout.fillWidth: true; text: qsTr("包含非常用帧率，共 %1 / %2 个格式").arg(picker.filtered.length).arg(picker.formats.length); color: Theme.t3; font.family: Theme.fontUi; font.pixelSize: Theme.fsSmall; renderType: Theme.textRender }
                }
                VButton { icon: true; iconName: "x"; ghost: true; tip: qsTr("关闭"); onClicked: picker.close() }
            }
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.stroke }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.topMargin: 14
            Layout.bottomMargin: 16
            spacing: 10
            Basic.TextField {
                id: search
                objectName: "capture-legacy-search"
                Layout.fillWidth: true
                implicitHeight: 34
                placeholderText: qsTr("搜索，例如：1920 60 NV12")
                color: Theme.t1; placeholderTextColor: Theme.t3
                font.family: Theme.fontUi; font.pixelSize: Theme.fsBody
                renderType: Theme.textRender
                background: Rectangle { color: Theme.light ? "#F3F4F6" : Theme.tint(0.06); radius: Theme.rCtl; border.width: search.activeFocus ? 1 : 0; border.color: Theme.accent }
                onTextEdited: searchDelay.restart()
            }
            ListView {
                id: list
                objectName: "capture-legacy-list"
                Layout.fillWidth: true; Layout.fillHeight: true
                clip: true
                model: picker.filtered
                reuseItems: true
                ScrollBar.vertical: VScrollBar {}
                delegate: Basic.ItemDelegate {
                    required property var modelData
                    width: list.width
                    height: 36
                    enabled: modelData.disabled !== true
                    highlighted: modelData.id === picker.selectedKey
                    contentItem: Text {
                        text: modelData.label
                        color: modelData.disabled ? Theme.t3 : modelData.danger ? Theme.err : modelData.costHint ? Theme.warn : Theme.t1
                        font.family: Theme.fontMono; font.pixelSize: Theme.fsSmall
                        renderType: Theme.textRender
                        elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle { radius: Theme.rCtl; color: parent.highlighted ? Theme.accentSoft : parent.hovered ? Theme.tint(0.05) : "transparent" }
                    ToolTip.visible: hovered
                    ToolTip.text: modelData.label
                    onClicked: { picker.selected(modelData.id); picker.close() }
                }
                Text { anchors.centerIn: parent; visible: list.count === 0; text: qsTr("没有匹配的格式"); color: Theme.t3; font.family: Theme.fontUi; font.pixelSize: Theme.fsBody; renderType: Theme.textRender }
            }
        }
    }
}
