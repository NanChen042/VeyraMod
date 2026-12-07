import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: editor
    required property string namePrefix
    required property var params
    signal edited(string channel, real amount)
    spacing: 4

    component StrengthRow: VRow {
        id: row
        required property string channel
        required property real fallback
        readonly property real strength: editor.params[channel] ?? fallback
        value: Math.round(strength * 100) + "%"
        VSlider {
            objectName: editor.namePrefix + "-" + row.channel
            implicitWidth: 110
            from: 0
            to: 1
            stepSize: 0.01
            inputScale: 100
            value: row.strength
            valueFromModel: true
            resettable: true
            defaultValue: row.fallback
            onMoved: amount => editor.edited(row.channel, Math.round(amount * 100) / 100)
        }
    }

    StrengthRow { channel: "luma"; label: qsTr("亮度降噪"); hint: qsTr("减少画面亮度颗粒噪点"); fallback: 0.20 }
    StrengthRow { channel: "chroma"; label: qsTr("彩噪抑制"); hint: qsTr("抑制暗部与纯色区域的彩色杂讯"); fallback: 0.60 }
}
