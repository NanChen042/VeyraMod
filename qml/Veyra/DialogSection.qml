// Clean dialog section heading with generous vertical breathing room and zero extra lines.
import QtQuick
import QtQuick.Layouts

Text {
    Layout.fillWidth: true
    Layout.topMargin: 16
    Layout.bottomMargin: 6
    color: Theme.t2
    font.family: Theme.fontUi
    font.pixelSize: Theme.fsSmall
    font.weight: Font.DemiBold
    renderType: Theme.textRender
}
