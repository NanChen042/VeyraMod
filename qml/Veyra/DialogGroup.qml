// Borderless form section container inside dialogs (avoids box-inside-box clutter).
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    Layout.fillWidth: true
    Layout.minimumWidth: 0
    spacing: 2
}
