// Shared dialog section label; aligned with unified studio dialog spacing.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    property string text: ""
    Layout.fillWidth: true
    Layout.topMargin: 12
    Layout.bottomMargin: 5
    spacing: 8
    VEyebrow { text: parent.text }
    Item { Layout.fillWidth: true }
}
