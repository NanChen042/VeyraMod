// Standardized loading indicator component (inline row or centered overlay/block).
// Usage:
//   VLoading { text: qsTr("正在加载…") }
//   VLoading { size: "lg"; centered: true; text: qsTr("正在初始化…") }
import QtQuick
import QtQuick.Layouts

Item {
    id: loadingRoot
    property string text: ""
    // "sm" (14px), "md" (18px), "lg" (24px)
    property string size: "sm"
    property color color: Theme.accent
    property bool centered: false

    readonly property int spinnerPx: size === "lg" ? 24 : size === "md" ? 18 : 14
    implicitWidth: centered ? Math.max(contentRow.implicitWidth, 120) : contentRow.implicitWidth
    implicitHeight: centered ? Math.max(contentRow.implicitHeight + 24, 48) : contentRow.implicitHeight

    RowLayout {
        id: contentRow
        anchors.centerIn: loadingRoot.centered ? parent : undefined
        anchors.verticalCenter: loadingRoot.centered ? undefined : parent.verticalCenter
        spacing: loadingRoot.size === "lg" ? 10 : 7

        VSpinner {
            size: loadingRoot.spinnerPx
            color: loadingRoot.color
        }

        Text {
            visible: loadingRoot.text.length > 0
            text: loadingRoot.text
            color: Theme.t2
            font.family: Theme.fontUi
            font.pixelSize: loadingRoot.size === "lg" ? Theme.fsBody : Theme.fsSmall
            renderType: Theme.textRender
        }
    }
}
