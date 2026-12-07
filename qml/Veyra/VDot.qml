// Crisp vector status indicator (hollow ring on standby, glowing solid core when active).
import QtQuick
import QtQuick.Shapes

Item {
    id: dot
    property bool warn: false
    property bool err: false
    property bool off: false
    // Kept for callers that set radius alongside width/height.
    property real radius: width / 2
    readonly property bool activeState: err || warn || !off

    implicitWidth: 10
    implicitHeight: 10
    width: implicitWidth
    height: implicitHeight

    Shape {
        width: 16
        height: 16
        anchors.centerIn: parent
        scale: Math.min(dot.width, dot.height) / 10
        antialiasing: true
        preferredRendererType: (typeof vySoftwareUi !== "undefined" && vySoftwareUi)
            ? Shape.GeometryRenderer : Shape.CurveRenderer

        // Soft ambient glow halo when active/warning/error
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: !dot.activeState ? "transparent"
                     : dot.err ? Theme.errGlow
                     : dot.warn ? Theme.warnGlow
                     : Theme.okGlow
            PathSvg {
                path: "M 8 1.5 A 6.5 6.5 0 1 1 7.99 1.5 Z"
            }
        }

        // Core dot: clean hollow ring in standby, smooth solid circle when active
        ShapePath {
            strokeWidth: dot.activeState ? 0 : 1.5
            strokeColor: dot.activeState ? "transparent"
                       : (Theme.light ? "#9CA3AF" : Theme.t3)
            fillColor: !dot.activeState ? "transparent"
                     : dot.err ? Theme.err
                     : dot.warn ? Theme.warn
                     : Theme.ok
            PathSvg {
                path: dot.activeState
                    ? "M 8 4.6 A 3.4 3.4 0 1 1 7.99 4.6 Z"
                    : "M 8 4.9 A 3.1 3.1 0 1 1 7.99 4.9 Z"
            }
        }
    }

    // .dot.warn { animation: pulse 1.2s infinite }
    SequentialAnimation on opacity {
        running: dot.warn && dot.visible && !Theme.reduced
        onRunningChanged: if (!running) dot.opacity = 1
        loops: Animation.Infinite
        NumberAnimation { to: 0.35; duration: Theme.d(600); easing.bezierCurve: [0.42, 0, 0.58, 1, 1, 1] }
        NumberAnimation { to: 1.0; duration: Theme.d(600); easing.bezierCurve: [0.42, 0, 0.58, 1, 1, 1] }
    }
}
