import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Item {
    id: row
    // Marker for Keyboard.js rowLabel(): controls take their accessible name
    // from the row they sit in.
    readonly property bool isRow: true
    property string label: ""
    property string hint: ""
    property color hintColor: Theme.t3
    property string value: ""
    // Narrow panels with a wide control (导出 输出设置): the hint runs under the
    // whole row instead of being squeezed beside the control.
    property bool hintBelow: false
    // In narrow inspector panels (e.g. ProPage 348px drawer), long instructional
    // paragraphs squeeze into 3-4 cramped lines beside controls. Collapse non-warning
    // hints into a clean hover info icon beside the label while keeping warnings inline.
    readonly property bool isWarningHint: hintColor === Theme.warn || hintColor === Theme.err
    readonly property bool tooltipHint: width > 0 && width < 360 && hint.length > 0 && !isWarningHint
    readonly property bool showInlineHint: hint.length > 0 && !tooltipHint
    // Width left for the label and hint beside the control.
    readonly property real textRoom: width - slot.visibleControlWidth - (value.length ? 52 : 0) - 12
    readonly property bool stacked: width > 0 && textRoom < Math.min(140, labelMetrics.advanceWidth(label) + (tooltipHint ? 18 : 0))
    // Longer translations widen the control; a long hint left beside it would be
    // squeezed into a narrow column, so it also runs under the row then.
    readonly property bool hintUnder: showInlineHint && (hintBelow
        || (width > 0 && !stacked && textRoom < 160 && hintMetrics.advanceWidth(hint) > textRoom * 2))
    FontMetrics { id: labelMetrics; font.family: Theme.fontUi; font.pixelSize: Theme.fsBody }
    FontMetrics { id: hintMetrics; font.family: Theme.fontUi; font.pixelSize: Theme.fsSmall }
    default property alias control: slot.data
    // The row's slider, when its control is one (typed values beside the number).
    readonly property Item valueSlider: {
        for (let i = 0; i < slot.children.length; ++i) {
            const c = slot.children[i]
            if (c && c.commitValue !== undefined && c.inputDecimals !== undefined) return c
        }
        return null
    }

    // The layout reads Layout.preferredHeight. `height` is deliberately NOT set: a
    // layout-managed item that sets its own height is undefined behaviour, and this
    // row is only ever placed inside a layout.
    // A hint that wraps (narrow panels) grows the row instead of running into
    // the next one.
    implicitHeight: Math.max(Theme.rowMinHeight, mainRow.implicitHeight + 10)
        + (hintUnder ? belowHint.implicitHeight + 8 : 0)
    Layout.preferredHeight: implicitHeight
    Layout.fillWidth: true
    Layout.minimumWidth: 0
    GridLayout {
        id: mainRow
        anchors.left: parent.left
        anchors.right: parent.right
        y: row.hintUnder ? 5 : Math.round((row.height - height) / 2)
        columns: row.stacked ? 2 : 3
        columnSpacing: 12
        rowSpacing: 6
        ColumnLayout {
            id: textColumn
            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.columnSpan: row.stacked ? 2 : 1
            spacing: 2
            // fillWidth here too: without a hint the label is the column's only child,
            // and a layout with no filling child cannot grow, which left the control
            // beside the label instead of at the row's right edge.
            // Grow the row for long labels instead of hiding translated text.
            RowLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 5
                Text {
                    Layout.fillWidth: !row.tooltipHint
                    Layout.maximumWidth: row.tooltipHint ? Math.max(40, textColumn.width - 20) : 9999
                    Layout.minimumWidth: 0
                    text: row.label
                    color: Theme.t1
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.fsBody
                    font.weight: Font.Medium
                    renderType: Theme.textRender
                    wrapMode: Text.Wrap
                }
                Item {
                    visible: row.tooltipHint
                    implicitWidth: 15
                    implicitHeight: 15
                    VIcon {
                        anchors.centerIn: parent
                        name: "info"
                        size: 13
                        color: hintIconHover.hovered ? Theme.accent : Theme.t3
                        opacity: hintIconHover.hovered ? 1.0 : 0.72
                    }
                    HoverHandler { id: hintIconHover; cursorShape: Qt.WhatsThisCursor }
                    ToolTip.visible: hintIconHover.hovered
                    ToolTip.delay: 120
                    ToolTip.text: row.hint
                }
                Item { visible: row.tooltipHint; Layout.fillWidth: true }
            }
            Text {
                visible: row.showInlineHint && !row.hintUnder
                text: row.hint
                color: row.hintColor
                font.family: Theme.fontUi
                font.pixelSize: Theme.fsSmall
                renderType: Theme.textRender
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
        }
        Item {
            id: slot
            // Ignore alternative hidden controls and layout-assigned x positions.
            readonly property real visibleControlWidth: {
                let w = 0
                for (let i = 0; i < children.length; ++i) {
                    const c = children[i]
                    if (c && c.visible) w = Math.max(w, c.implicitWidth > 0 ? c.implicitWidth : c.width)
                }
                return w
            }
            implicitHeight: childrenRect.height
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: visibleControlWidth
            Layout.preferredHeight: childrenRect.height
        }
        // A row whose control is a slider: its number can be clicked and typed.
        VSliderValue {
            Layout.alignment: Qt.AlignVCenter
            visible: row.value.length > 0
            text: row.value
            slider: row.valueSlider
            Layout.minimumWidth: 40
        }
    }
    Text {
        id: belowHint
        visible: row.hintUnder
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: mainRow.bottom
        anchors.topMargin: 6
        text: row.hint
        color: row.hintColor
        font.family: Theme.fontUi
        font.pixelSize: Theme.fsSmall
        renderType: Theme.textRender
        wrapMode: Text.WordWrap
    }
}
